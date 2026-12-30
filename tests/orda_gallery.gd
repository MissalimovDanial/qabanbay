extends SceneTree
var path:String
var g
var p
var settings
var errors:=0
var frames:=0

func _initialize()->void:call_deferred("run")

func open_scene(key:String)->void:
	change_scene_to_file("res://scenes/"+key+".tscn")
	await process_frame
	await process_frame
	g=current_scene

func shot(key:String)->void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(path+key+".png")!=OK:
		push_error("Save "+key)
		errors+=1
	frames+=1
	print("SHOT ",key)
	for n in g.find_children("*","Control",true,false):
		if not n.is_visible_in_tree() or not (n is Label or n is Button):continue
		if n is Label and n.autowrap_mode!=TextServer.AUTOWRAP_OFF:continue
		var r:Rect2=n.get_global_rect()
		if r.end.x>1281 and not g.name=="Modes" or r.end.y>721:
			print("CHECK ",n.text,"  ",r)
		if n is Label and n.get_parent() is Panel and n.position.x+n.size.x>n.get_parent().size.x+1:
			print("CHECK panel ",n.text,"  ",r)

func run()->void:
	if not OS.get_cmdline_user_args().has("isolated"):
		quit(1)
		return
	path=OS.get_cmdline_user_args()[0]+"/screens/"
	p=root.get_node("BatyrProgress")
	settings=root.get_node("GameSettings")
	settings.set_language("ru")
	p.balance=0
	p.styles=[0,0]
	p.ranks=[0,0]
	p.record=0
	p.mode=0
	p.trial=0
	await open_scene("main_menu")
	g.set_process(false)
	g.x=640
	g._process(0)
	await shot("home")
	for i in 4:
		g.debug_override_days=[16,40,73,90][i]
		g._refresh_age()
		g.step=i
		g.x=g.moves[i].position.x
		g.state=2+i
		g.elapsed=1.48
		g._process(0)
		await shot("home"+str(i+2))
	await open_scene("modes")
	await shot("modes")
	g.index=1
	g.render()
	await shot("survival")
	g.show_page(true)
	await shot("trials")
	p.balance=50
	await open_scene("armory")
	await shot("armory")
	p.styles=[1,4]
	p.ranks=[3,4]
	p.balance=11
	g.refresh()
	await shot("upgraded")
	await open_scene("settings")
	await shot("settings")
	g._show_controls()
	await shot("controls")
	await open_scene("voice_settings")
	g.phrase_field.text="Алға"
	g.action_picker.select(5)
	g._update_chapter_visibility()
	await shot("voice")
	root.get_node("VoiceCommands").bindings.clear()
	g._save_command()
	g._switch_tab(true)
	await shot("commands")
	for code in ["kk","en"]:
		settings.set_language(code)
		for key in ["main_menu","modes","settings","voice_settings","armory"]:
			await open_scene(key)
			if key=="voice_settings":
				g.action_picker.select(2)
				g._update_chapter_visibility()
			await shot(code+"_"+key)
	settings.set_language("ru")
	p.trial=3
	await open_scene("arena")
	g.set_physics_process(false)
	g.paused=false
	g.sound.enabled=false
	for i in 250:
		g.keyboard[KEY_J]=i>221
		g._physics_process(1.0/60)
	await shot("arena")
	g.toggle_pause()
	await shot("pause")
	for chapter in ["main","level_four"]:
		var unlock:=ConfigFile.new()
		unlock.load("user://steppe_sand_campaign.cfg")
		for i in range(1,5):unlock.set_value("level"+str(i),"completed",true)
		unlock.save("user://steppe_sand_campaign.cfg")
		await open_scene(chapter)
		g.set_physics_process(false)
		g.audio.enabled=false
		g._restart(false)
		g.keys[KEY_J]=true
		for i in 10:g._physics_process(1.0/60)
		await shot(chapter+"_gear")
	print("Captured ",frames," frames, failures ",errors)
	quit(int(errors>0))

