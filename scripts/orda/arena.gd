extends Node2D
## Independent wave battles. Trial 0 is survival. The campaign save is never opened here.
const UI=preload("res://scripts/orda/kit.gd")
const Stage=preload("res://scripts/zaisan/stage.gd")
const Gear=preload("res://scripts/orda/gear.gd")
const WORLD_END=1440.0
const GROUND=550.0
const BREAK=1.45
enum Phase { PREPARE, BATTLE, DONE }
enum State { CLOSE, WINDUP, STRIKE, REST, HURT }
var phase:=Phase.PREPARE
var ledger
var trial:int
var wave:=0
var earned:=0
var goal:=0
var won:=false
var wait:=BREAK
var paused:=false
var clock:=0.0
var actors:Array[Dictionary]=[]
var stage:=Stage.new()
var gear:Gear
var hero:Sprite2D
var x:=640.0
var y:=GROUND
var face:=1
var vy:=0.0
var attack:=0.0
var attack_hit:=false
var charge:=0
var combo:=0
var last_swing:=-1.0
var power:=false
var invul:=0.0
var hp:=7
var max_hp:=7
var blocks:=0
var keyboard:Dictionary={}
var fingers:Dictionary={}
var pad_axis:=0.0
var queued_jump:=false
var queued_strike:=false
var queued_power:=false
var controls:Control
var pad:TextureRect
var knob:TextureRect
var inputs:Dictionary={}
var count:Label
var status:Label
var cash:Label
var health:Label
var health_fill:ColorRect
var dialog:Panel
var overlay:ColorRect
var pause_button:Button
var sound=preload("res://scripts/audio.gd").new()

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	ledger=get_node("/root/BatyrProgress")
	trial=clampi(ledger.trial,0,3)
	goal=[0,2,3,4][trial]
	gear=Gear.new(ledger)
	max_hp=7+gear.vitality
	hp=max_hp
	stage.game=self
	add_child(stage)
	stage.backdrop()
	stage.land=stage.node("Arena",stage)
	stage.ground()
	for horse in stage.distant:horse.visible=false
	stage.meadow.modulate=[Color("ffebbc"),Color.WHITE,Color("ffc890"),Color("c1b7ff")][trial]
	stage.sky.modulate=stage.meadow.modulate
	for i in 2:
		var banner:=stage.sprite(stage.land,preload("res://art/zaisan/rock.png"),65+1140*i,GROUND,-1)
		banner.flip_h=i==1
	hero=stage.actor(stage.land,0,x,GROUND)
	hero.z_index=2
	gear.attach(hero)
	add_child(sound)
	get_node("/root/VoiceCommands").action_requested.connect(_command)
	hud()
	update_hud()

func hud()->void:
	var top:=Control.new()
	top.z_index=8
	add_child(top)
	var panel:=UI.panel(top,25,25,314,82,1)
	health=UI.label(panel,"",22,10,270,32,2,UI.CREAM,true)
	UI.bar(panel,21,49,272,15,UI.DARK)
	health_fill=UI.bar(panel,23,51,268,11,UI.MINT)
	var badge:=UI.panel(top,367,25,449,82,0)
	count=UI.label(badge,"",10,0,430,82,3,UI.GOLD)
	status=UI.label(top,"",142,170,996,64,3,UI.GOLD)
	cash=UI.badge(top,0,"",853,37,282)
	pause_button=UI.button(top,"",1163,32,78,68,toggle_pause)
	UI.icon(pause_button,10,17,12)
	controls=Control.new()
	top.add_child(controls)
	for action in ["stick","jump","attack","power"]:
		var s:=172 if action=="stick" else 136
		var at:Vector2=get_node("/root/GameSettings").control_center(action)*Vector2(1280,720)
		var name_tex:String="joystick" if action=="stick" else action
		var icon:=UI.image(controls,load("res://art/ui/control_"+name_tex+".png"),at.x-s/2,at.y-s/2,s,s)
		inputs[action]=icon
	pad=inputs.stick
	knob=UI.icon(pad,1,64,64)
	overlay=UI.bar(top,0,0,1280,720,Color("140d21c5"))
	dialog=UI.panel(top,308,161,664,398,0)
	overlay.hide()
	dialog.hide()

func update_hud()->void:
	health.text=tr("Здоровье")+"  %d / %d"%[hp,max_hp]
	health_fill.size.x=roundf(268.0*hp/max_hp)
	cash.text=tr("Асыки")+": "+str(ledger.balance)
	count.text=tr("Волна")+" "+str(wave+int(phase==Phase.PREPARE))+(" / "+str(goal) if trial else "   "+tr("Рекорд")+" "+str(ledger.record))
	status.visible=phase==Phase.PREPARE and not paused
	if status.visible:
		status.text=tr("Подкрепление")+"   "+str(ceili(wait)) if wave else tr("В бой")+"   "+str(ceili(wait))
	inputs.power.modulate=Color.WHITE if charge>=5 else Color("897581")
	knob.position.x=64+roundf(pad_axis*49)

func start_wave()->void:
	wave+=1
	phase=Phase.BATTLE
	var amount:int=[mini(2+(wave-1)/2,7),2,3,4][trial]
	var difficulty:=minf(4.0,1+(wave-1)*.22) if not trial else float(trial)
	for i in amount:
		var dir:=1 if i%2==0 else -1
		var elite:=trial==3 or (not trial and wave>=4 and i%3==0)
		var enemy:=stage.sprite(stage.land,load(UI.ART+("guard1.png" if elite else "guard0.png")),0,GROUND,1,2.26 if elite else 2.0,12,8)
		var strength:=ceili(1+difficulty)+int(elite)
		var meter:=UI.bar(self,0,0,64,9,UI.DARK)
		meter.z_index=4
		var fill:=UI.bar(meter,2,2,60,5,Color("ff7953"))
		var tell:=UI.label(meter,"!",0,-34,64,31,3,UI.GOLD)
		actors.append({"sprite":enemy,"meter":meter,"fill":fill,"tell":tell,"x":640+dir*(574+155*(i/2)),"dir":-dir,"hp":strength,"max":strength,"speed":96+32*difficulty+i*5,"windup":.85-difficulty*.132,"delay":.16*(i/2),"state":State.CLOSE,"stride":0.0,"elite":elite,"guards":elite,"age":0.0})

func clear_wave()->void:
	if phase!=Phase.BATTLE:return
	if not trial:earned+=ledger.reward("wave",wave)
	elif wave==goal:
		earned+=ledger.reward("trial",trial)
		finish(true)
		return
	hp=mini(max_hp,hp+1)
	phase=Phase.PREPARE
	wait=BREAK

func _physics_process(dt:float)->void:
	if paused or phase==Phase.DONE:return
	clock+=dt
	stage.cloud.scroll_offset.x=-roundf(clock*6)
	player_step(dt)
	if phase==Phase.PREPARE:
		wait-=dt
		if wait<=0:start_wave()
	else:
		for enemy in actors:
			enemy_step(enemy,dt)
			if hp<=0:
				finish(false)
				break
		if actors.is_empty():clear_wave()
	update_hud()

func held(code:int)->bool:
	return keyboard.get(code,false)

func player_step(dt:float)->void:
	invul=maxf(0,invul-dt)
	var axis:=clampf(pad_axis+int(held(KEY_D) or held(KEY_RIGHT))-int(held(KEY_LEFT) or held(KEY_A)),-1,1)
	if queued_jump and y==GROUND and attack<=0:
		vy=-670
		sound.play("jump")
	queued_jump=false
	if attack<=0 and absf(axis)>.1:face=signi(roundi(axis*10))
	if y==GROUND and attack<=0 and (queued_strike or held(KEY_J) or held(KEY_G) or fingers.values().has("attack") or (queued_power and charge>=5)):
		power=queued_power and charge>=5
		if power:charge=0
		combo=combo%3+1 if clock-last_swing<.82 else 1
		last_swing=clock
		attack=.36
		attack_hit=false
		sound.play("spear")
	queued_strike=false
	queued_power=false
	var speed:=350 if held(KEY_K) or absf(pad_axis)>.82 else 233
	x=clampf(x+axis*speed*dt*(.28 if attack>0 else 1.0),36,1244)
	vy+=1700*dt
	y=minf(GROUND,y+vy*dt)
	if y==GROUND:vy=0
	attack=maxf(0,attack-dt)
	if attack>0 and attack<=.20 and not attack_hit:
		attack_hit=true
		strike()
	hero.position=Vector2(x,y).round()
	if attack>0:stage.frame(hero,6 if power else 3+combo,1-attack/.36,face,false)
	elif invul>.91:stage.frame(hero,7,1-(invul-.91)/.19,face,false)
	elif y<GROUND:stage.frame(hero,3,.5+vy/1340,face,false)
	elif absf(axis)>.1:stage.frame(hero,2 if speed>250 else 1,clock*2,face)
	else:stage.frame(hero,0,clock*.65,face)
	gear.sync(hero)

func strike()->void:
	for i in range(actors.size()-1,-1,-1):
		var e:Dictionary=actors[i]
		var d:float=(e.x-x)*face
		if not power and (d< -25 or d>151):continue
		if power and absf(d)>248:continue
		if e.guards and not power and combo!=3:
			e.guards=false
			blocks+=1
			if not ledger.pierces(blocks):
				sound.play("clash")
				continue
		e.hp-=gear.damage+(6 if power else 2 if combo==3 else 1)
		if not power:charge=mini(5,charge+1)
		sound.play("hit")
		if e.hp<=0:
			e.sprite.queue_free()
			e.meter.queue_free()
			actors.remove_at(i)
		else:
			e.state=State.HURT
			e.delay=.21
			e.x+=face*14

func enemy_step(e:Dictionary,dt:float)->void:
	var delta_x:float=x-e.x
	e.delay-=dt
	e.age+=dt
	var row:=0
	var cycle:float=clock*.65
	match e.state:
		State.CLOSE:
			if e.delay<=0:
				e.dir=1 if delta_x>0 else -1
				var distance:float=minf(dt*e.speed,maxf(0,absf(delta_x)-105))
				for other in actors:
					if other==e:continue
					var ahead:float=(other.x-e.x)*e.dir
					if ahead>0 and ahead<72 and ahead<absf(delta_x):distance=0
				if distance>0:
					e.x+=distance*e.dir
					e.stride+=distance/100.0
					cycle=e.stride
					row=2
				elif absf(delta_x)<=118:
					e.state=State.WINDUP
					e.delay=e.windup
		State.WINDUP:
			row=4
			cycle=.21*(1-e.delay/e.windup)
			if e.delay<=0:
				e.state=State.STRIKE
				e.delay=.26
				if invul<=0 and y>GROUND-69 and delta_x*e.dir>=-18 and absf(delta_x)<157:
					invul=1.10
					hp-=1
					sound.play("hurt")
		State.STRIKE:
			row=4
			cycle=1-.78*e.delay/.26
			if e.delay<=0:
				e.state=State.REST
				e.delay=.67
		State.REST,State.HURT:
			if e.state==State.HURT:
				row=7
				cycle=1-e.delay/.21
			if e.delay<=0:e.state=State.CLOSE
	stage.frame(e.sprite,row,cycle,e.dir,row<3)
	e.sprite.position=Vector2(roundf(e.x),GROUND)
	e.meter.position=Vector2(roundf(e.x)-32,GROUND-(169 if e.elite else 150))
	e.fill.size.x=roundf(60.0*e.hp/e.max)
	e.tell.visible=e.state==State.WINDUP

func finish(victory:bool)->void:
	won=victory
	phase=Phase.DONE
	update_hud()
	show_dialog()

func toggle_pause()->void:
	if phase==Phase.DONE:return
	paused=not paused
	if paused:show_dialog()
	else:
		overlay.hide()
		dialog.hide()
		pause_button.show()
		controls.show()
		update_hud()

func show_dialog()->void:
	cancel_input()
	controls.hide()
	pause_button.hide()
	status.hide()
	overlay.show()
	dialog.show()
	for n in dialog.get_children():
		dialog.remove_child(n)
		n.queue_free()
	var title:="ПАУЗА" if paused else "Испытание пройдено" if won else "Бой окончен"
	UI.label(dialog,title,16,27,632,60,3,UI.GOLD)
	var done:=wave-int(phase!=Phase.PREPARE and not won)
	UI.label(dialog,tr("Волн пройдено")+"  "+str(done),32,95,600,40)
	UI.label(dialog,tr("Получено")+"  +"+str(earned)+"  "+tr("Асыки") if not ledger.write_error else tr("Ошибка сохранения"),32,144,600,45,2,UI.MINT)
	UI.button(dialog,"ПРОДОЛЖИТЬ" if paused else "Ещё раз",100,210,464,65,toggle_pause if paused else restart,2,3)
	UI.button(dialog,"К режимам",100,293,464,64,back)

func restart()->void:
	get_tree().reload_current_scene()

func back()->void:
	get_tree().change_scene_to_file("res://scenes/modes.tscn")

func _command(action:String)->void:
	if action=="pause":
		toggle_pause()
		return
	if paused or phase==Phase.DONE:return
	match action:
		"jump":queued_jump=true
		"attack":queued_strike=true
		"power":queued_power=true

func cancel_input()->void:
	keyboard.clear()
	fingers.clear()
	pad_axis=0
	queued_jump=false
	queued_power=false
	queued_strike=false

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not paused and phase!=Phase.DONE:toggle_pause()

func _input(e:InputEvent)->void:
	if e is InputEventKey and not e.echo:
		if e.keycode==KEY_ESCAPE and e.pressed:
			if phase==Phase.DONE:back()
			else:toggle_pause()
			return
		if paused or phase==Phase.DONE:return
		keyboard[e.keycode]=e.pressed
		if e.pressed:
			match e.keycode:
				KEY_SPACE:_command("jump")
				KEY_J,KEY_G:_command("attack")
				KEY_L:_command("power")
		return
	if paused or phase==Phase.DONE:return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
		var id:int=e.index if e is InputEventScreenTouch else -1
		if e.pressed:
			for action in inputs:
				if inputs[action].get_global_rect().has_point(e.position):
					fingers[id]=action
					if action=="stick":move_pad(e.position)
					else:_command(action)
					get_viewport().set_input_as_handled()
					return
		elif fingers.has(id):
			if fingers[id]=="stick":pad_axis=0
			fingers.erase(id)
			get_viewport().set_input_as_handled()
	elif (e is InputEventScreenDrag and fingers.get(e.index)=="stick") or (e is InputEventMouseMotion and fingers.get(-1)=="stick"):
		move_pad(e.position)

func move_pad(at:Vector2)->void:
	pad_axis=clampf((at.x-pad.get_global_rect().get_center().x)/53.0,-1,1)
	if absf(pad_axis)<.14:pad_axis=0
