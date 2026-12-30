extends SceneTree

var out:= "user://gallery/"
func _initialize()->void:
	call_deferred("run")

func snap(file:String)->void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var pic:=root.get_texture().get_image()
	if pic.save_png(out+file+".png")!=OK:push_error("Missing capture "+file)

func run()->void:
	if OS.get_cmdline_user_args().size()>0:out=OS.get_cmdline_user_args()[0]+"/"
	DirAccess.make_dir_recursive_absolute(out)
	var atlas=load("res://scenes/campaign_map.tscn").instantiate()
	root.add_child(atlas)
	for locale in ["ru","kk","en"]:
		TranslationServer.set_locale(locale)
		atlas.developer_mode=false
		atlas.unlocked_count=4
		atlas.completed.assign([true,true,true,false,false])
		atlas._select(2 if locale=="ru" else 4)
		atlas._refresh_progress()
		await snap("map-"+locale)
	atlas.queue_free()
	await process_frame
	TranslationServer.set_locale("ru")
	var idx:=0
	for scene in ["main","level_two","level_three","level_four","level_five"]:
		var g=load("res://scenes/"+scene+".tscn").instantiate()
		root.add_child(g)
		g.set_physics_process(false)
		g.audio.enabled=false
		idx+=1
		await snap("cover"+str(idx))
		g.chapter_screen.start_requested.emit()
		if is_instance_valid(g.panel_tween):g.panel_tween.custom_step(.4)
		await snap("intro"+str(idx))
		while g.phase==g.Phase.INTRO:g._advance()
		g.elder_intro=0
		g.training_stage=6
		g.lesson_open=false
		g.panel.hide()
		g.npc_passed=true
		g.clock=4.05
		g.elapsed=5
		print(scene," arena ",g.ARENA_START," end ",g.WORLD_END," exit ",g.stage.get("exit_x")," terrain ",g.route_depths," waves ",g.sectors.map(func(s):return [s.home,s.left,s.zone]))
		g.hero=Vector2([1110.0,8910.0,g.ARENA_START+450.0,2230.0,15230.0][idx-1],550.0)
		g.hero.y=g._floor_at(g.hero.x)
		g.camera_x=g.hero.x-460
		if idx>=4:
			g.ally_x=g.hero.x-115
			g.sector_index=0 if idx==4 else g.sectors.size()-1
			for i in range(220):
				g.elapsed+=.016
				g._battle_step(.016)
			g.cover_time=1.0
			g.attack_timer=.148
		if idx==3:
			g.duel="spears"
			g.spear_round=1
			g.crossings=1
			g.clash_time=.17
			g.duel_mode="recoil"
			g.boar=g.hero+Vector2(205,0)
			g.attack_timer=.13
			g.duel_attack_timer=.16
		g.weather.tick(1.0,3.0,idx,g.hero.x,g.ARENA_START)
		g.weather_tone.color=g.weather.light
		g.living_world.tick(g.clock,g.hero.x,idx,g.audio)
		g._sync_layers()
		g._refresh_ui()
		g.queue_redraw()
		await snap("scene"+str(idx))
		if idx==5:
			g.hero.x=g.stage.exit_x
			g.camera_x=g.WORLD_END-1280
			g._win()
			for frame in range(305):
				g._physics_process(1.0/60)
				if frame in [132,180,300]:await snap("retreat"+str(frame))
		if idx==1:
			g.hero=Vector2(5010,550)
			g.camera_x=4600
			g._battle_step(.016)
			g._sync_layers()
			g.queue_redraw()
			await snap("hunt")
			g.hero=Vector2(g.ARENA_START+280,550)
			g.camera_x=g.hero.x-480
			g.boar=g.hero+Vector2(144,0)
			g.phase=g.Phase.FIGHT
			g.boar_state="windup"
			g.boar_timer=.8
			g._sync_layers()
			g._refresh_ui()
			g.queue_redraw()
			await snap("boss")
			g.boar_hp=0
			g._win()
			for n in range(139):
				g._physics_process(1.0/60)
				if n in [26,91,138]:await snap("end"+str(n))
		g.queue_free()
		await process_frame
	print("Gallery saved in ",out)
	quit()
