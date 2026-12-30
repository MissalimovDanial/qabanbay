extends "res://scripts/level_two.gd"
## Chapter I alone uses the Zaisan sprite stage. The shared controller owns input,
## saves, the original narrative, checkpoints, cave traversal and combo rules.
const Stage=preload("res://scripts/zaisan/stage.gd")
const Panels=preload("res://scripts/zaisan/panels.gd")
const TOUCHDOWN:=.80
const LOCK:=2.76
const EXIT:=3.16
const SHIELD_X:=1410.0
var field:Stage
var cards:Panels
var jump_velocity:=FOOT_JUMP
var jump_queue:=0.0
var leap_origin:=0.0
var victory_focus:=0.0
var wound_time:=-10.0
var shield_time:=-10.0
var small_hits:Array[Area2D]=[]
var hero_box:Area2D
var boss_box:Area2D
var quick_tip:=""
var tip_until:=0.0
var fight_landed:=false

class ClearDay:
	extends RefCounted
	var wind_strength:=.22
	var rain_strength:=0.0
	var cloud_strength:=0.0
	var dust_strength:=0.0
	var light:=Color.WHITE
	func tick(_dt:float,_t:float,_ch:int,_x:float,_arena:float)->void:pass

func _ready()->void:
	super._ready()
	weather=ClearDay.new()
	weather_tone.color=Color.WHITE
	for retired in [terrain_layer,life_layer]:
		retired.free()
	# Preserve the named aul container for layout tools, with only the new tiles.
	for prop in aul_layer.get_children():prop.free()
	aul_layer.hearth=Vector2.ZERO
	scenic_parallax.hide()
	exploration.hide()
	$Layout.hide()
	hero_box=_sensor("Erasyl",Vector2(38,108),true)
	boss_box=_sensor("Tusks",Vector2(76,68))
	field=Stage.new()
	field.name="Zaisan"
	add_child(field)
	field.build(self)
	field.terrain.reparent(aul_layer,false)
	cards=Panels.new()
	ui.add_child(cards)
	cards.install(self)
	_sync_layers()
	_refresh_ui()

# Suppress the inherited campaign renderer. All world pixels belong to sprites and tiles.
func _draw()->void:pass

func _sensor(label:String,extent:Vector2,player:=false)->Area2D:
	var area:=Area2D.new()
	area.name=label
	area.collision_layer=2 if player else 0
	area.collision_mask=0 if player else 2
	area.monitoring=not player
	area.monitorable=player
	var shape:=CollisionShape2D.new()
	var rect:=RectangleShape2D.new()
	rect.size=extent
	shape.shape=rect
	area.add_child(shape)
	add_child(area)
	return area

func _touch(area:Area2D,at:Vector2)->bool:
	# Check both shapes in local coordinates before camera transforms are applied.
	hero_box.position=hero-Vector2(0,54)
	area.position=at
	var hit:RectangleShape2D=area.get_child(0).shape
	var body:RectangleShape2D=hero_box.get_child(0).shape
	return hit.collide(area.transform,body,hero_box.transform)

func _restart(at_checkpoint:bool)->void:
	super._restart(at_checkpoint)
	elder_intro=0.0
	lesson_open=false
	jump_queue=0
	wound_time=-10
	shield_time=-10
	if not at_checkpoint:
		for area in small_hits:area.queue_free()
		small_hits.clear()
		training_stage=1
		quick_tip=""
		tip_until=0
	else:
		training_stage=6
		dummy_hp=0
	fight_landed=false

func _control_unlocked(_action:String)->bool:
	return true

func _tutorial_step()->void:
	if phase!=Phase.EXPLORE or training_stage>=6:return
	if training_stage==1 and hero.x>470:
		training_stage=2
		_tip(["Пробел или кнопка прыжка", "Space or the jump button", "Бос орын немесе секіру түймесі"])
	if training_stage==2 and hero.x>1000:
		training_stage=3
		_tip(["Разбей щит тремя ударами", "Hit the shield three times", "Қалқанды үш соққымен сындыр"],8.0)
	if training_stage==3 and dummy_hp<=0:
		training_stage=4
	if training_stage==4 and hero.x>1530:
		training_stage=6
		_notice("Теперь найди табун по следам копыт. Сильный удар откроется после попаданий по врагу.")

func _tip(lines:Array,seconds:=3.0)->void:
	var locale:=TranslationServer.get_locale().left(2)
	quick_tip=lines[1 if locale=="en" else 2 if locale=="kk" else 0]
	tip_until=clock+seconds

func _resolve_attack()->void:
	var before:=dummy_hp
	super._resolve_attack()
	if dummy_hp<before:
		shield_time=clock
		if dummy_hp==0:tip_until=0

func _tick(dt:float)->void:
	# A jump pressed during recovery is buffered through the end of the strike.
	var pressed:=_held("jump")
	if pressed and not previous.get("jump",false) and grounded:
		jump_queue=.21
	if jump_queue>0 and grounded and attack_timer<=.07:
		attack_timer=0
		previous["jump"]=false
		var held_key:bool=keys.get(KEY_SPACE,false)
		keys[KEY_SPACE]=true
		jump_queue=0
		super._tick(dt)
		if not held_key:keys.erase(KEY_SPACE)
	else:
		jump_queue=maxf(0,jump_queue-dt)
		super._tick(dt)

func _move_hero(dt:float,speed:float)->void:
	if grounded and vertical_speed<0:
		jump_velocity=760.0 if phase==Phase.FIGHT else 607.0
		vertical_speed=-jump_velocity
	super._move_hero(dt,speed)

func _battle_step(dt:float)->void:
	# The old forced left/right separation cannot be applied to wildlife.
	if sector_index<sectors.size():
		var zone:=sectors[sector_index]
		_deploy(zone)
		if zone.left==0 and _active(sector_index).is_empty():
			sector_index+=1
			if exploration.safe.x>checkpoint_x:
				checkpoint=true
				checkpoint_x=exploration.safe.x
				checkpoint_y=exploration.safe.y
	for i in guards.size():
		var g:Dictionary=guards[i]
		if i>=small_hits.size():
			small_hits.append(_sensor("Snout"+str(i),Vector2(42,41)))
		if g.hp<=0:
			g.down+=dt
			continue
		var start:float=g.x
		g.age+=dt
		g.timer-=dt
		g.hit=maxf(0,g.hit-dt)
		g.floor=_floor_at(g.x)
		var dx:float=hero.x-g.x
		if dx>770 and hero.x>g.zone.y:
			g.state="left"
			if g.id==sector_index:sector_index+=1
		if g.state=="left":continue
		if g.hit>0:
			g.state="rest"
			g.timer=.20
			g.x-=g.facing*dt*42
		else:
			match g.state:
				"arrive","patrol":
					if absf(dx)>1:g.facing=signf(dx)
					if absf(dx)<182:
						g.state="aim"
						g.timer=.53
					elif absf(dx)<800:
						g.x=move_toward(g.x,hero.x-g.facing*87,dt*208)
				"aim":
					if g.timer<=0:
						g.state="strike"
						g.timer=.39
						g.connect_hit=false
						audio.play("enemy")
				"strike":
					if dx*g.facing>69:g.x+=g.facing*minf(dt*344,absf(dx)-69)
					if g.timer<=0 or dx*g.facing<=69:
						g.state="rest"
						g.timer=.76
					if not g.connect_hit and _touch(small_hits[i],Vector2(g.x+43*g.facing,g.floor-23)):
						g.connect_hit=true
						_hurt(g.x)
				"rest":
					if g.timer<=0:g.state="patrol"
		g.moving=absf(g.x-start)>.05
		g.stride=fposmod(g.stride+absf(g.x-start)/80.0,1.0)
		small_hits[i].position=Vector2(g.x+43*g.facing,g.floor-23)

func _tick_boar(dt:float)->void:
	boar_timer-=dt
	var dx:=hero.x-boar.x
	var fury:=boar_hp<=boss_max_hp/2
	match boar_state:
		"approach":
			if absf(dx)>1:boar_facing=signf(dx)
			if absf(dx)>360:boar.x=move_toward(boar.x,hero.x-boar_facing*352,245*dt)
			else:
				boar_state="windup"
				boar_timer=.72 if fury else .94
				charge_direction=boar_facing
				fight_landed=false
		"windup":
			if boar_timer<=0:
				boar_state="charge"
				boar_timer=.86
				audio.play("charge")
		"charge":
			var gap:=dx*charge_direction
			var ahead:=gap>0
			if ahead and grounded:
				boar.x+=charge_direction*minf(maxf(0,gap-121),dt*(570 if fury else 493))
			else:
				boar.x+=charge_direction*dt*(570 if fury else 493)
			boar.x=clampf(boar.x,ARENA_START+64,WORLD_END-95)
			if not fight_landed and _touch(boss_box,boar+Vector2(95*charge_direction,-48)):
				fight_landed=true
				_hurt(boar.x)
			if boar_timer<=0 or gap< -90 or (ahead and grounded and gap<=125) or boar.x<=ARENA_START+64 or boar.x>=WORLD_END-95:
				boar_state="recover"
				boar_timer=1.12 if fury else 1.35
		"recover","stagger":
			if boar_timer<=0:boar_state="approach"
	boss_box.position=boar+Vector2(95*boar_facing,-48)

func _hurt(from_x:float=INF)->void:
	var old:=hp
	super._hurt(from_x)
	if hp<old:wound_time=clock

func _win()->void:
	if victory_timer>=0:return
	super._win()
	leap_origin=hero.x
	victory_focus=clampf(boar.x-victory_face*151,ARENA_START-95,WORLD_END+40)
	camera_y=0
	hitstop_left=0
	vertical_speed=0

func _tick_cinematic(dt:float)->void:
	if victory_timer<0:
		super._tick_cinematic(dt)
		return
	victory_timer+=dt
	var t:=victory_timer
	grounded=t>=TOUCHDOWN
	if t<EXIT:
		var u:=clampf(t/TOUCHDOWN,0,1)
		hero=Vector2(lerpf(leap_origin,victory_focus,smoothstep(0,1,u)),FLOOR_Y-4*103*u*(1-u))
		facing=-1.0 if t>=LOCK+.2 else victory_face
		return
	var dx:=dt*234*smoothstep(EXIT,EXIT+.28,t)
	hero.x-=dx
	_step_stride(dt,dx,true,true)
	footstep_timer-=dt
	if footstep_timer<=0:_ground_step(true)
	if hero.x-camera_x< -99:_finish_level()

func _physics_process(dt:float)->void:
	var old_x:=camera_x
	var old_y:=camera_y
	super._physics_process(dt)
	if not is_instance_valid(field):return
	if phase in [Phase.CINEMATIC,Phase.OUTRO,Phase.WON] and victory_timer>=0:
		if victory_timer<LOCK:
			var target:=clampf(hero.x+victory_face*50-640,0,WORLD_END-1280)
			camera_x=lerpf(old_x,target,1-exp(-dt*5))
			camera_y=lerpf(old_y,(hero.y-FLOOR_Y)*.42,1-exp(-dt*7))
		else:
			camera_x=old_x
			camera_y=old_y
	# No camera scaling or fractional pixel drift during runs, hits or the close.
	scale=Vector2.ONE
	lens=1.0
	position=Vector2(0,-roundf(camera_y))
	hero_box.position=hero-Vector2(0,54)
	field.sync()

func _sync_layers()->void:
	# Only dialogue changes need a refresh outside the physics tick.
	if is_instance_valid(field) and phase in [Phase.INTRO,Phase.ENCOUNTER,Phase.OUTRO]:field.sync()

func _refresh_ui()->void:
	if is_instance_valid(cards):cards.sync()

func _show_panel(title:String,message:String,action:String)->void:
	super._show_panel(title,message,action)
	if is_instance_valid(cards):cards.dialogue()

