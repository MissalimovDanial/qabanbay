extends SceneTree
const DT:=1.0/60
var p
var g
var voice
var s
var failures:=0
var tests:=0

func _initialize()->void:call_deferred("run")
func check(ok:bool,note:String)->void:
	tests+=1
	if not ok:
		failures+=1
		push_error(note)

func settle(key:String)->void:
	await process_frame
	await process_frame
	g=current_scene
	check(g.scene_file_path.ends_with("/"+key+".tscn"),key+" transition")
	if key!="campaign_map":
		check(g.find_children("*","Line2D",true,false).is_empty() and g.find_children("*","Polygon2D",true,false).is_empty(),"Vector nodes in "+key)

func go(key:String)->void:
	change_scene_to_file("res://scenes/"+key+".tscn")
	await settle(key)

func run()->void:
	if not OS.get_cmdline_user_args().has("isolated"):
		quit(1)
		return
	p=root.get_node("BatyrProgress")
	voice=root.get_node("VoiceCommands")
	s=root.get_node("GameSettings")
	s.set_language("ru")
	p.days.clear()
	p.balance=0
	p.ranks=[0,0]
	p.styles=[0,0]
	p.record=0
	p.victories.clear()
	p.mode=0
	p.trial=0
	p.visit("2024-01-01")
	p.visit("2024-01-01")
	p.visit("2024-01-14")
	check(p.days.size()==2,"Visit deduplication with skipped dates")
	p.visit()
	var today_count:int=p.days.size()
	p.visit()
	check(p.days.size()==today_count,"Same local date")
	var limits:=[1,14,15,39,40,69,70,89,90,130]
	for i in limits.size():check(p.age(limits[i])==i/2,"Age "+str(limits[i]))
	await go("main_menu")
	g.set_process(false)
	var buttons:Array=g.find_children("*","Button",true,false)
	check(buttons.size()==3 and g.moves.size()==4,"Home layout")
	var poses:Dictionary={}
	for tick in 1800:
		g._process(DT)
		poses[g.state]=true
	check(poses.size()==6,"All home interactions")
	g.debug_override_days=90
	g._refresh_age()
	check(p.days.size()==today_count and g.actor.texture.resource_path.ends_with("age4.png"),"Age debug changed actual days")
	print("Calendar, override, four stations: PASS")
	buttons[0].pressed.emit()
	await settle("modes")
	var e:=InputEventScreenTouch.new()
	e.pressed=true
	e.index=4
	e.position=Vector2(741,330)
	g._input(e)
	e.position=Vector2(473,330)
	e.pressed=false
	g._input(e)
	check(g.index==1,"Swipe did not move")
	g.step(-1)
	g.start.pressed.emit()
	await settle("campaign_map")
	check(g.unlocked_count>=1,"Chapter map")
	g._back_to_menu()
	await settle("main_menu")
	g._settings()
	await settle("settings")
	var font=g.controls_button.get_theme_font("font")
	for c in "ӘҒҚҢӨҰҮҺІәғқңөұүһі+%":check(font.has_char(c.unicode_at(0)),"Glyph "+c)
	for i in [2,1,0]:
		g.language_picker.item_selected.emit(i)
		check(s.language==s.LANGUAGES[i],"Language")
		await process_frame
	for volume in [0,100,42]:
		g.volume_slider.value=volume
		check(is_equal_approx(s.volume,volume/100.0),"Volume")
	g.controls_button.pressed.emit()
	var at:Vector2=g.preview_nodes.attack.get_global_rect().get_center()
	g._begin_drag(8,at)
	g._end_drag(at-Vector2(230,80))
	check(s.control_center("attack").x<.68,"Move action")
	g.reset_button.pressed.emit()
	check(s.control_center("attack")==s.DEFAULT_CONTROLS.attack,"Reset action")
	g.help_close.pressed.emit()
	g.voice_button.pressed.emit()
	await settle("voice_settings")
	voice.bindings.clear()
	g.enabled_button.button_pressed=false
	g.enabled_button.button_pressed=true
	g.action_picker.select(5)
	g.action_picker.item_selected.emit(5)
	g.phrase_field.text="Алға"
	g.save.pressed.emit()
	check(voice.bindings.size()==1 and voice.enabled,"Create custom command")
	g.phrase_field.text="алға!"
	g._save_command()
	check(voice.bindings.size()==1,"Duplicate command")
	g._switch_tab(true)
	check(g.list_scroll.visible and not g.editor.visible,"Command list")
	var cfg:=ConfigFile.new()
	cfg.load(voice.SAVE_PATH)
	check(cfg.get_value("voice","bindings")[0].phrase=="алға","Binding persistence")
	check(is_equal_approx(cfg.get_value("settings","volume"),.42),"Volume persistence")
	g._back()
	await settle("settings")
	g._back()
	await settle("main_menu")
	print("Modes, map, settings, control drag/reset and saved command: PASS")
	g._upgrade()
	await settle("armory")
	g.purchase(0)
	check(p.balance==0 and p.ranks[0]==0,"Insufficient funds")
	check(p.reward("chapter",1)==10,"Chapter reward")
	g.purchase(0)
	g.purchase(1)
	g.choose(0,2)
	g.choose(1,3)
	await process_frame
	check(p.balance==4 and p.ranks==[1,1] and p.styles==[2,3],"Armory")
	var restored=load("res://scripts/orda/progress.gd").new()
	root.add_child(restored)
	check(restored.balance==4 and restored.ranks==[1,1] and restored.styles==[2,3] and restored.days.size()==today_count,"Save reload")
	restored.queue_free()
	p.balance=100
	for part in 2:
		for j in range(1,5):check(p.buy(part),"Purchase "+str(j))
		var balance:int=p.balance
		check(not p.buy(part) and p.balance==balance,"Cap")
	for rank in 6:
		p.ranks[1]=rank
		var passed:=0
		for n in range(1,6):passed+=int(p.pierces(n))
		check(passed==rank,"Block penetration")
	g.back()
	await settle("main_menu")
	print("Independent equipment slots, styles, prices, cap and block counters: PASS")
	p.ranks=[0,0]
	p.balance=0
	for test in [1,2,3,0]:
		p.mode=0
		await go("modes")
		g.step(1 if test==0 else -1)
		if test:
			g.launch()
			check(g.tier,"Trials page")
			g.step(test-1-g.index)
		g.launch()
		await settle("arena")
		g.set_physics_process(false)
		g.sound.enabled=false
		check(g.trial==test,"Trial selection")
		check(voice.process_phrase("АЛҒА!"),"Level voice input")
		g._physics_process(DT)
		check(g.y<550,"Voice jump")
		g.toggle_pause()
		var time_before:float=g.clock
		g._physics_process(DT)
		check(time_before==g.clock and g.paused,"Pause")
		g.toggle_pause()
		var old:int=p.balance
		await duel(test)
		if test:
			check(g.won and g.wave==test+1 and p.balance-old==5,"Trial payout "+str(test))
			for i in 90:g._physics_process(DT)
			check(p.balance-old==5,"Repeated trial payout")
		else:
			check(p.record>=5 and p.balance-old==2*p.record,"Wave payout or record")
			var save:=ConfigFile.new()
			save.load(p.PATH)
			check(save.get_value("arena","record")==p.record,"Best wave persisted")
			g.cancel_input()
			for i in 3000:
				if g.phase==g.Phase.DONE:break
				g._physics_process(DT)
			check(g.phase==g.Phase.DONE and not g.won and p.balance-old==2*p.record,"Defeat retains completed waves")
		print("Arena ",test," completed waves=",g.wave-int(not g.won)," asyks=",p.balance-old," HP=",g.hp)
	g.back()
	await settle("modes")
	print("Checks ",tests,", failures ",failures)
	quit(int(failures!=0))

func duel(test:int)->void:
	for tick in 12000:
		if g.phase==g.Phase.DONE or (test==0 and p.record>=5):break
		var dx:=2000.0
		var nearest:Dictionary={}
		for e in g.actors:
			if absf(e.x-g.x)<absf(dx):
				dx=e.x-g.x
				nearest=e
		var moving:bool=not nearest.is_empty() and (absf(dx)>113 or g.face*dx<0)
		g.keyboard[KEY_A]=moving and dx<0
		g.keyboard[KEY_D]=moving and dx>0
		g.keyboard[KEY_J]=absf(dx)<160 and g.face*dx>=0
		if g.charge>=5 and absf(dx)<165:g._command("power")
		g._physics_process(DT)
		if tick%600==0:await process_frame

