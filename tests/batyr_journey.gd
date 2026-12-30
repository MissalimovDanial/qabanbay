extends SceneTree
## Run with a temporary user profile. Play via the same key state as keyboard input.
const DT:=1.0/60.0
var errors:=0

func _initialize()->void:
	call_deferred("run")

func check(result:bool,description:String)->void:
	if not result:
		errors+=1
		push_error(description)

func run()->void:
	for scene in ["main","level_two","level_three","level_four","level_five"]:
		var g=load("res://scenes/"+scene+".tscn").instantiate()
		root.add_child(g)
		g.set_physics_process(false)
		g.audio.enabled=false
		g.chapter_screen.start_requested.emit()
		var visited:Dictionary={}
		var peak:=0
		var locked_x:float=-1.0
		var salute:=false
		var saw_tie:=false
		var reached_aul:=false
		var stalemate_hp:=0
		var rival_hp:=0
		var start_errors:=errors
		for frame in range(21000):
			if g.phase==g.Phase.WON:break
			if g.phase==g.Phase.LOST:
				if g.deaths>3:break
				g._advance()
			if g.lesson_open or g.phase in [g.Phase.INTRO,g.Phase.OUTRO,g.Phase.ENCOUNTER]:
				g._advance()
				continue
			var room:bool=g.exploration.inside
			var run_dir:=1
			var jump:=false
			var strike:=false
			if room:
				var rival:Dictionary={}
				for target in g.exploration.cave_guards:
					if target.hp>0:
						rival=target
						break
				if not rival.is_empty():
					var dx:float=rival.x-g.exploration.room_x
					run_dir=signi(roundi(dx)) if absf(dx)>94 else 0
					strike=absf(dx)<156
			elif g.chapter_number==1 and g.training_stage<6:
				jump=g.training_stage==2 and not g.tutorial.jump
				strike=g.training_stage==3 and g.hero.x>1290
			elif g.phase==g.Phase.FIGHT:
				var dx:float=g.boar.x-g.hero.x
				run_dir=signi(roundi(dx)) if absf(dx)>140 or dx*g.facing<0 else 0
				strike=absf(dx)<202
			elif g.duel=="bows":
				run_dir=1 if g.boar.x>g.hero.x else -1
				strike=true
			elif g.duel=="spears":
				run_dir=0
				strike=true
				if g.spear_round==1:
					if not saw_tie:
						saw_tie=true
						stalemate_hp=g.hp
						rival_hp=g.boar_hp
					check(g.hp==stalemate_hp and g.boar_hp==rival_hp,"A hit in the draw caused damage")
			else:
				var enemy:Dictionary=g._front_enemy()
				if not enemy.is_empty():
					var dx:float=enemy.x-g.hero.x
					var reach:=190 if g._is_mounted() else 110
					strike=absf(dx)<reach+40
					if absf(dx)<reach:run_dir=0
				if g.chapter_number==2 and not reached_aul and g._can_enter_aul():
					reached_aul=true
					g._enter_aul()
			g.keys[KEY_D]=run_dir>0
			g.keys[KEY_A]=run_dir<0
			g.keys[KEY_K]=true
			g.keys[KEY_J]=strike
			g.keys[KEY_SPACE]=jump
			g._physics_process(DT)
			if g.sector_index<g.sectors.size():peak=maxi(peak,g._active(g.sector_index).size())
			if g.duel=="spears":visited[g.spear_round]=true
			if g.chapter_number==1 and g.victory_timer>=0 and g.phase==g.Phase.CINEMATIC:
				if g.hero.y<480:salute=true
				if g.victory_timer>g.FINISH_CAMERA_STOP:
					if locked_x<0:locked_x=g.camera_x
					check(is_equal_approx(g.camera_x,locked_x),"Camera moved during exit")
			if frame%900==0:
				await process_frame
				if frame>9000:print("progress ",scene," ",g.hero," room ",g.exploration.room_x," stage ",g.training_stage," phase ",g.phase," duel ",g.duel," sector ",g.sector_index)
		check(g.phase==g.Phase.WON and g.completed,scene+" did not reach results")
		check(g.sector_index==g.sectors.size(),scene+" skipped sector")
		if g.chapter_number==1:
			check(g.kills==3 and salute and locked_x>0 and g.hero.x-g.camera_x<0,"Hunt or victory camera incomplete")
		if g.chapter_number==2:check(reached_aul,"Missed the aul")
		if g.chapter_number==3:check(saw_tie and visited.has(2) and g.duel=="rally" and g.crossings==2,"Spear rounds skipped")
		if g.chapter_number>=4:check(peak>=2 and not is_instance_valid(g.aul_layer),"Missing battle wave or unexpected settlement")
		print("PASS " if errors==start_errors else "FAIL ",scene," enemies=",g.defeated_enemies.size()," waves=",g.sector_index," peak=",peak," deaths=",g.deaths," time=",g.elapsed," position=",g.hero," phase=",g.phase)
		g.queue_free()
		await process_frame
	quit(0 if errors==0 else 1)
