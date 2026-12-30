extends SceneTree
var out:String
var g
var seen:Dictionary={}
func _initialize()->void:call_deferred("run")
func shot(key:String)->void:
	if seen.has(key):return
	seen[key]=true
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var pic:=root.get_texture().get_image()
	if pic.save_png(out+key+".png")!=OK:push_error(key)
	print("SHOT ",key," x=",g.hero.x," clock=",g.clock)

func run()->void:
	out=OS.get_cmdline_user_args()[0]+"/screens/"
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.audio.enabled=false
	await shot("opening")
	g.chapter_screen.start_button.pressed.emit()
	for i in 3:
		if is_instance_valid(g.panel_tween):g.panel_tween.custom_step(.5)
		await shot("intro"+str(i))
		g._advance()
	g._physics_process(.016)
	await shot("village")
	for i in 9200:
		if g.phase==g.Phase.WON:break
		if g.phase==g.Phase.LOST:
			push_error("Lost at "+str(g.hero.x))
			break
		if g.phase==g.Phase.ENCOUNTER or g.phase==g.Phase.OUTRO:
			if is_instance_valid(g.panel_tween):g.panel_tween.custom_step(.5)
			await shot("encounter" if g.phase==g.Phase.ENCOUNTER else "outro")
			g._advance()
			continue
		var dir:=1
		var strike:=false
		if g.training_stage==3:strike=g.hero.x>=1290
		if g.phase==g.Phase.FIGHT:
			var diff:float=g.boar.x-g.hero.x
			dir=signi(roundi(diff)) if absf(diff)>140 or diff*g.facing<0 else 0
			strike=absf(diff)<202
		elif not g.exploration.inside:
			var enemy:Dictionary=g._front_enemy()
			if not enemy.is_empty():
				var diff:float=enemy.x-g.hero.x
				dir=1 if diff>110 else 0
				strike=absf(diff)<150
		g.keys[KEY_D]=dir>0
		g.keys[KEY_A]=dir<0
		g.keys[KEY_K]=true
		g.keys[KEY_J]=strike
		g.keys[KEY_SPACE]=g.training_stage==2 and not g.tutorial.jump
		g._physics_process(1.0/60)
		if g.hero.x>955 and g.hero.x<1050:await shot("children")
		if g.hero.x>1230 and g.hero.x<1280:await shot("shield")
		if g.hero.x>2330 and g.hero.x<2430:await shot("pasture")
		if g.hero.x>4750 and g.hero.x<4960:await shot("hunt")
		if g.hero.x>4120 and g.hero.x<5230 and g.attack_timer>.097 and g.attack_timer<.123:await shot("attack")
		if g.exploration.inside and g.exploration.room_x>1100:await shot("cave")
		if g.phase==g.Phase.FIGHT and g.boar_state=="windup":await shot("boss")
		if g.phase==g.Phase.CINEMATIC and g.victory_timer>=0:
			if g.victory_timer>=.39:await shot("salute")
			if g.victory_timer>=1.85:await shot("bow")
			if g.victory_timer>=3.17:await shot("turn")
			if g.victory_timer>=5.1:await shot("exit")
		if i%500==0:await process_frame
	await shot("result")
	print("RESULT ",g.completed," small=",g.kills," boss=",g.boar_hp," frames=",seen.size())
	g.queue_free()
	await process_frame
	quit()

