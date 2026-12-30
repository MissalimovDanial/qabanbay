extends SceneTree
## First chapter only. Run with a disposable user profile.
const DT:=1.0/60.0
var g
var checks:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func check(ok:bool,desc:String)->void:
	checks+=1
	if not ok:
		errors+=1
		if errors<12:push_error(desc)

func start()->void:
	g._restart(false)
	g.training_stage=6
	g.dummy_hp=0
	g._clear_input()
	g.previous.clear()

func approach(boss:bool,dir:float)->float:
	start()
	g.hero=Vector2(15800 if boss else 5180,g.FLOOR_Y)
	g.facing=dir
	g.camera_x=g.hero.x-440
	if boss:
		g.phase=g.Phase.FIGHT
		g.boar=g.hero+Vector2(dir*134,0)
		g.boar_state="windup"
		g.boar_timer=.27
		g.charge_direction=-dir
		g.boar_facing=-dir
	else:
		g._battle_step(DT)
		var p:Dictionary=g.guards[0]
		p.x=g.hero.x+dir*78
		p.state="aim"
		p.facing=-dir
		p.timer=.24
	return g.hero.x

func contact_checks()->void:
	for boss in [false,true]:
		for dir in [1.0,-1.0]:
			var start_x:=approach(boss,dir)
			for n in 57:
				g._physics_process(DT)
				check(is_equal_approx(start_x,g.hero.x),"Actor displaced on contact")
			check(g.hp==g.MAX_HP-1,"Expected exactly one damaging contact")
			var stop:float=g.boar.x if boss else g.guards[0].x
			check(absf(stop-start_x)>=(117 if boss else 65),"Boar did not stop at its reach")
			start_x=approach(boss,dir)
			g.keys[KEY_D if dir>0 else KEY_A]=true
			g.keys[KEY_K]=true
			var crossed:=false
			var previous_x:=start_x
			for n in 66:
				g.keys[KEY_SPACE]=n==0
				g._physics_process(DT)
				check((g.hero.x-previous_x)*dir>.5,"Jump was blocked")
				previous_x=g.hero.x
				var x:float=g.boar.x if boss else g.guards[0].x
				if (g.hero.x-x)*dir>2 and not g.grounded:crossed=true
			check(crossed and g.grounded and g.hp==g.MAX_HP,"Failed to jump over boar")
			print("Contact and jump: boss=",boss," direction=",dir," stationary gap=",absf(stop-start_x)," leap=",absf(g.hero.x-start_x)," health=",g.hp)
			g.keys.clear()
			for n in 45:
				var enemy_x:float=g.boar.x if boss else g.guards[0].x
				var diff:float=enemy_x-g.hero.x
				g.keys[KEY_A]=diff<0 and (absf(diff)>96 or g.facing>0)
				g.keys[KEY_D]=diff>0 and (absf(diff)>96 or g.facing<0)
				g.keys[KEY_J]=absf(diff)<130
				g._physics_process(DT)
			check(g.boar_hp<g.boss_max_hp if boss else g.guards[0].hp<g.guards[0].max_hp,"No counter-hit from other side")

func village_checks()->void:
	var f=g.field
	check(f.terrain is TileMapLayer and f.terrain.position.y==550,"Ground")
	check(f.hero.z_index==1 and f.yurts.size()==2,"Actor depth")
	check(g.find_children("*","Line2D",true,false).is_empty() and g.find_children("*","Polygon2D",true,false).is_empty(),"Vector nodes")
	for yurt in f.yurts:check(yurt.z_index==-1 and yurt.position.y==550,"Yurt depth")
	for step in 1081:
		var time:=step*DT
		g.weather.tick(DT,time*4,1,g.hero.x,g.ARENA_START)
		check(g.weather.rain_strength==0 and g.weather.light==Color.WHITE,"Storm in I")
		f.village(time)
		for s in f.villagers+f.horses:
			check(s.modulate.a==1 and s.position.y==550,"Faded or floating villager")
			for yurt in f.yurts:check(absf(yurt.position.x-s.position.x)>120,"Door not clear")
		for s in f.horses:
			check(s.z_index==0,"Pasture depth")
			for yurt in f.yurts:check(absf(yurt.position.x-s.position.x)>320,"Horse over yurt")
			for stone in f.stones:check(absf(s.position.x-stone.position.x)>169,"Horse over rock")
	print("Village and clear day: 1081 samples")
	for row in range(10):
		var seen:Dictionary={}
		for step in 12:
			f.frame(f.hero,row,step/12.0,1)
			seen[f.hero.frame]=true
		check(seen.size()==12,"Wrong frame count")

func run()->void:
	g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.audio.enabled=false
	await process_frame
	await process_frame
	g.chapter_screen.start_button.pressed.emit()
	for i in 3:
		check(g.phase==g.Phase.INTRO and g.dialog_index==i,"Briefing order")
		check(not g.story_portrait.visible and g.cards.figure.visible,"Framed portrait")
		g._advance()
	check(g.phase==g.Phase.EXPLORE,"Intro length")
	g.keys[KEY_D]=true
	g.keys[KEY_K]=true
	for n in 530:
		g.keys[KEY_J]=g.hero.x>1290
		g._physics_process(DT)
		check(not g.panel.visible and not g.lesson_open,"Unrequested prompt")
	check(g.dummy_hp==0 and g.training_stage==6 and g.hero.x>1540,"Shield lesson")
	village_checks()
	contact_checks()
	start()
	var touch:=InputEventScreenTouch.new()
	touch.index=2
	touch.pressed=true
	touch.position=g.action_buttons.jump.get_global_rect().get_center()
	g._input(touch)
	print("touch ",touch.position," ",g.screen_touches," enabled ",g.controls.visible)
	g._physics_process(DT)
	touch.pressed=false
	g._input(touch)
	check(g.vertical_speed<0 and not g._held("jump"),"Touch jump not released")
	start()
	g._voice_action("attack")
	g._physics_process(DT)
	check(g.attack_timer>0,"Voice action")
	for lang in ["ru","kk","en"]:
		TranslationServer.set_locale(lang)
		for pair in g.INTRO+g.OUTRO:
			g.phase=g.Phase.INTRO
			g._show_panel(pair[0],pair[1],"Далее")
			g.panel_tween.custom_step(.3)
			await process_frame
			await process_frame
			check(g.panel.get_rect().end.x<880 and g.panel.get_rect().end.y<720,"Text overlaps portrait "+lang)
			check(g.body.get_content_height()<=g.body.size.y+1,"Body clipping "+lang)
			check(not g.story_portrait.visible and g.cards.figure.visible,"Old portrait visible")
	print("Chapter I checks ",checks,", failures ",errors)
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)

