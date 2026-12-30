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
	for scene in ["main"]:
		var g=load("res://scenes/"+scene+".tscn").instantiate()
		root.add_child(g)
		g.set_physics_process(false)
		g.audio.enabled=false
		g.chapter_screen.start_requested.emit()
		var locked_x:float=-1
		var locked_y:float=0
		var salute:=false
		var turned:=false
		var gaze:=0.0
		var intro_count:=0
		var had_shield:=false
		for frame in range(21000):
			if g.phase==g.Phase.WON:break
			if g.phase==g.Phase.LOST:
				if g.deaths>3:break
				g._advance()
			check(not g.lesson_open,"Unexpected modal tutorial")
			if g.phase==g.Phase.INTRO:intro_count+=1
			if g.phase in [g.Phase.INTRO,g.Phase.OUTRO,g.Phase.ENCOUNTER]:
				g._advance()
				continue
			var room:bool=g.exploration.inside
			var run_dir:=1
			var jump:=false
			var strike:=false
			if room:
				strike=false
			elif g.training_stage<6:
				had_shield=had_shield or g.field.shield.visible
				jump=g.training_stage==2 and not g.tutorial.jump
				strike=g.training_stage==3 and g.hero.x>1290
			elif g.phase==g.Phase.FIGHT:
				var dx:float=g.boar.x-g.hero.x
				run_dir=signi(roundi(dx)) if absf(dx)>140 or dx*g.facing<0 else 0
				strike=absf(dx)<202
			else:
				var enemy:Dictionary=g._front_enemy()
				if not enemy.is_empty():
					var dx:float=enemy.x-g.hero.x
					var reach:=190 if g._is_mounted() else 110
					strike=absf(dx)<reach+40
					if absf(dx)<reach:run_dir=0
			g.keys[KEY_D]=run_dir>0
			g.keys[KEY_A]=run_dir<0
			g.keys[KEY_K]=true
			g.keys[KEY_J]=strike
			g.keys[KEY_SPACE]=jump
			g._physics_process(DT)
			if g.victory_timer>=0 and g.phase==g.Phase.CINEMATIC:
				var row:=floori(g.field.hero.frame/12.0)
				if g.hero.y<480 and row==8:salute=true
				if row==9 and g.grounded:gaze+=DT
				if row==10 and g.facing<0:turned=true
				if g.victory_timer>=g.LOCK:
					if locked_x<0:
						locked_x=g.camera_x
						locked_y=g.camera_y
					check(g.camera_x==locked_x and g.camera_y==locked_y,"Camera moved during exit")
			if frame%900==0:await process_frame
		check(g.phase==g.Phase.WON and g.completed,"Chapter I did not reach results")
		check(g.sector_index==3 and g.kills==3 and g.boar_hp==0,"Skipped a fight")
		check(had_shield and g.dummy_hp==0 and intro_count==3,"Missing shield or wrong briefing length")
		check(salute and gaze>=1.5 and gaze<=2 and turned,"Victory choreography")
		check(locked_x>0 and g.hero.x-g.camera_x< -80,"Exit incomplete")
		check(g.camera_x==locked_x and g.camera_y==locked_y,"Camera moved at the transition to results")
		print("PASS" if not errors else "FAIL"," I: intro=",intro_count," shield=",g.dummy_hp," boars=",g.kills," boss=",g.boar_hp," deaths=",g.deaths," gaze=",snappedf(gaze,.01)," locked camera=",locked_x," exit x=",g.hero.x-g.camera_x)
		g.queue_free()
		await process_frame
	quit(0 if errors==0 else 1)
