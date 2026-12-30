extends "res://scripts/gameplay_base.gd"

# Each marker owns one battle sector with a limited active wave.
var guards: Array[Dictionary] = []
var sectors: Array[Dictionary] = []
var sector_index := 0
var arrows: Array[Dictionary] = []
var spikes: Array = []
var kills := 0
var duel := "approach"
var duel_mode := "approach"
var spear_round:=0
var crossings:=0
var clash_time:=0.0
var ally_time:=0.0
var ally_target:Dictionary={}
var ally_x:=0.0
var ally_gait:=0.0
var ally_swing:=0.0
var ally_hp:=4
var army_total:=0
var duel_cooldown := 0.0
var duel_previous_dx := 0.0
var jump_counted := false
var aul_on_foot := false
var mounted_recoil_speed := 0.0
var mounted_grip := 0.0
const AUL_DOOR_X := 8936.0

var passes := 0
var shots_fired := 0
var arslan_dir := -1.0
var duel_shot := false
var arslan_bow_facing:=1.0
var challenge_ride := false
var duel_attack_timer := 0.0
var cover_time := 0.0
var retreat := false
var horse_waiting := false
var horse_x := 0.0
var objective_strip: Label
var recent_attacks: Array[int] = []
var prebattle_seen := false
var prebattle_lines: Array = []
var prebattle_index := 0
var battle_backdrop := preload("res://scripts/battle_backdrop.gd").new()
var battle_dust: GPUParticles2D
func _ready() -> void:
	super._ready()
	if chapter_number==5:
		battle_dust=GPUParticles2D.new()
		battle_dust.name="BattleDust"
		battle_dust.amount=310
		battle_dust.z_as_relative=false
		battle_dust.z_index=2
		battle_dust.visibility_rect=Rect2(-810,-155,1620,310)
		battle_dust.preprocess=.55
		battle_dust.lifetime=1.2
		battle_dust.fixed_fps=20
		battle_dust.emitting=false
		battle_dust.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		battle_dust.modulate=Color(0.72,0.62,0.47,0.48)
		var dust_material:=ParticleProcessMaterial.new()
		dust_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		dust_material.emission_box_extents=Vector3(425,8,0)
		dust_material.direction=Vector3(.78,-1,0)
		dust_material.spread=65.0
		dust_material.initial_velocity_min=12.0
		dust_material.initial_velocity_max=34.0
		dust_material.gravity=Vector3(0,-8,0)
		dust_material.scale_min=4.0
		dust_material.scale_max=13.0
		dust_material.color=Color(0.75,0.60,0.40,0.55)
		battle_dust.process_material=dust_material
		add_child(battle_dust)
	if chapter_number>1:
		CharacterFrames.Cast.sheet("archer")
		CharacterFrames.Cast.sheet("infantry")
	objective_strip = _label(17,Color("ffdf9c"))
	objective_strip.position = Vector2(30,20)
	objective_strip.size = Vector2(850,52)
	objective_strip.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	objective_strip.add_theme_stylebox_override("normal",_style(Color("0c3436ed"),Color("ba9152")))
	objective_strip.hide()
	ui.add_child(objective_strip)

func _advance() -> void:
	if chapter_number==1:
		super._advance()
		return
	if paused:
		_toggle_pause()
	elif phase == Phase.ENCOUNTER:
		if not prebattle_lines.is_empty() and prebattle_index+1<prebattle_lines.size():
			prebattle_index+=1
			_show_panel(str(prebattle_lines[prebattle_index][0]),str(prebattle_lines[prebattle_index][1]),"Далее")
		else:
			prebattle_lines.clear()
			phase = Phase.EXPLORE
			panel.hide()
			_clear_input()
	elif phase == Phase.TITLE:
		_restart(false)
		phase = Phase.INTRO
		dialog_index = 0
		_show_dialog(stage.intro)
	elif phase in [Phase.INTRO,Phase.OUTRO]:
		var lines: Array = stage.intro if phase == Phase.INTRO else stage.outro
		dialog_index += 1
		if dialog_index < lines.size():
			_show_dialog(lines)
		elif phase == Phase.INTRO:
			phase = Phase.EXPLORE
			panel.hide()
			_clear_input()
		else:
			phase = Phase.WON
			_show_results()
	else:
		super._advance()
	_refresh_ui()

func _restart(at_checkpoint: bool) -> void:
	death_at=-1.0
	aul_on_foot=false
	mounted_recoil_speed=0.0
	mounted_grip=0.0
	if at_checkpoint:
		var resume_room:Dictionary=exploration.room.duplicate() if exploration.inside else {}
		drink_time=0.0
		elder_intro=0.0
		super_delay=0.0
		_reset_stride()
		countdown=0.0
		hp=MAX_HP
		exploration.inside=false
		exploration.bounce=0
		hero=Vector2(checkpoint_x,checkpoint_y)
		grounded=true
		stride_moving=false
		attack_buffer=0
		combo_step=0
		combo_deadline=0.0
		if chapter_number==3 and duel in ["bows","spears"]:
			hero=Vector2(ARENA_START+90,FLOOR_Y)
			boar=hero+Vector2(480,0)
			arslan_dir=-1.0
			duel_previous_dx=boar.x-hero.x
			duel_mode="approach"
			duel_cooldown=1.0
			arrows.clear()
			if duel=="spears":
				clash_time=0.0
				duel_attack_timer=0.0
			_begin_faceoff()
		phase=Phase.EXPLORE
		if chapter_number==1 and checkpoint_x>=ARENA_START:
			phase=Phase.FIGHT
			boar=stage.boss_spawn
			boar_hp=boss_max_hp
			boar_state="approach"
			boar_timer=0
			horse_fled=true
			horse_event=5
			herd_contact_at=-1.0
			_begin_faceoff()
		vertical_speed=0
		camera_x=clampf(hero.x-430.0,0.0,WORLD_END-1280.0)
		invulnerable=2
		attack_timer=0
		super_timer=0
		air_kick=false
		panel.hide()
		paused=false
		_clear_input()
		if not resume_room.is_empty():
			aul_on_foot=chapter_number==2 and resume_room.get("kind","")=="passage"
			exploration.enter(resume_room)
		return
	super._restart(false)
	boss_max_hp=stage.hp
	boar_hp=boss_max_hp
	ally_target={}
	ally_time=.65
	ally_x=hero.x-110
	ally_hp=4
	ally_swing=0.0
	spear_round=0
	crossings=0
	clash_time=0.0
	army_total=int(chapter_number in [1,3])
	if chapter_number>1:
		for door in stage.get("doors",[]):
			if door.kind=="secret":army_total+=4
	recent_attacks.clear()
	prebattle_seen=false
	prebattle_lines.clear()
	dummy_hp=3 if chapter_number==1 else 0
	kills=0
	retreat=false
	horse_waiting=false
	cover_time=0
	challenge_ride=false
	duel="approach"
	duel_mode="approach"
	duel_cooldown=0
	passes=0
	shots_fired=0
	arslan_dir=-1
	duel_shot=false
	duel_attack_timer=0
	guards.clear()
	sectors.clear()
	sector_index = 0
	arrows.clear()
	spikes=stage.spikes.duplicate()
	var specs:Array=stage.get("guard_specs",[]).duplicate()
	specs.sort_custom(func(a, b): return a.at < b.at)
	for i in range(specs.size()):
		var spec:Dictionary=specs[i]
		army_total+=int(spec.count)
		var z:=_zone(spec.at)
		sectors.append({"zone":z,"home":spec.at,"floor":_floor_at(spec.at),"left":spec.count,"sent":0,"id":i,"camp":spec.camp,"archer_first":spec.get("archer_first",false),"triggered":false,"deploy_after":0.0})

func _is_mounted() -> bool:
	return chapter_number==3 or (chapter_number==2 and not aul_on_foot)

func _can_enter_aul() -> bool:
	return chapter_number==2 and phase==Phase.EXPLORE and not paused and not lesson_open and countdown<=0.0 and is_instance_valid(exploration) and not exploration.inside and grounded and absf(hero.x-AUL_DOOR_X)<=195.0 and absf(hero.y-FLOOR_Y)<70.0

func _aul_entry_rect() -> Rect2:
	return Rect2(AUL_DOOR_X-camera_x-80.0,142.0,160.0,54.0)

func _aul_touch_area() -> Rect2:
	return Rect2(AUL_DOOR_X-camera_x-160.0,208.0,320.0,300.0)

func _enter_aul() -> void:
	if not _can_enter_aul():return
	for entry in stage.get("doors",[]):
		if entry.kind!="passage" or not is_equal_approx(entry.at.x,AUL_DOOR_X):continue
		aul_on_foot=true
		_reset_stride()
		attack_timer=0.0
		super_timer=0.0
		exploration.enter(entry)
		_clear_input()
		_refresh_ui()
		queue_redraw()
		return

func _input(event: InputEvent) -> void:
	var pressed:bool=event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	if pressed and _can_enter_aul() and (_aul_entry_rect().has_point(event.position) or _aul_touch_area().has_point(event.position)):
		_enter_aul()
		get_viewport().set_input_as_handled()
		return
	super._input(event)

func _route_clear()->bool:
	return sector_index>=sectors.size()

func _zone(x:float) -> Vector2:
	var zone:=Vector2(maxf(80,x-650),minf(WORLD_END-600,x+720))
	for r in route_depths:
		if x>r.span.x and x<r.span.y and r.depth>0:
			return Vector2(r.span.x+100,r.span.y-125)
	for obstacle in route_gaps+spikes:
		if obstacle.y<x:
			zone.x=maxf(zone.x,obstacle.y+150)
		elif obstacle.x>x:
			zone.y=minf(zone.y,obstacle.x-150)
	return zone

func _active(id: int) -> Array:
	return guards.filter(func(g): return g.hp>0 and g.id==id)

func _deploy(sector:Dictionary) -> void:
	if hero.x<sector.zone.x-650 or sector.left<=0 or elapsed<sector.deploy_after:
		return
	# Never send combatants through the inhabited stretch of the road.
	if chapter_number==2 and sector.home>8936 and hero.x<9770:return
	var active:=_active(sector.id)
	var limit:=3 if chapter_number==4 else 2 if chapter_number==5 else 1
	if active.size()>=limit:return
	sector.triggered=true
	var rank:int=sector.sent
	var spawn_x:float=maxf(sector.zone.x+115,hero.x+(480 if chapter_number==5 else 660))
	if chapter_number==1:spawn_x=sector.home
	for other in active:spawn_x=maxf(spawn_x,other.x+127)
	var leader:bool=chapter_number>=4 and sector.left==1 and sector.id==sectors.size()-1
	var bow:bool=chapter_number not in [1,5] and not leader and rank%2==(0 if sector.archer_first else 1)
	var health:int=[2+sector.id%2,4 if bow else 5,5,3 if bow else 4,5][chapter_number-1]
	if leader:health=8
	var g:Dictionary={"id":sector.id,"zone":sector.zone,"x":spawn_x,"floor":_floor_at(spawn_x),"hp":health,"max_hp":health,"bow":bow,"leader":leader,"state":"arrive","timer":.32+rank*.14,"facing":-1.0,"moving":false,"down":0.0,"hit":0.0,"age":0.0,"mounted":_is_mounted(),"stride":0.0,"variant":rank%3+1}
	guards.append(g)
	sector.left-=1
	sector.sent+=1
	sector.deploy_after=elapsed+(.65 if chapter_number>=4 else .35)
	if rank>0 and sector.camp:
		audio.play("enemy")

func _boss_present() -> bool:
	return super._boss_present() or (chapter_number==3 and phase==Phase.EXPLORE and duel in ["bows","spears"] and boar_hp>0)

func _tick(delta: float) -> void:
	if chapter_number==1 and phase==Phase.FIGHT and horse_fled and not paused: horse_event+=delta
	if not paused and _counting_in(delta):
		if challenge_ride:
			boar.x=move_toward(boar.x,hero.x+510,delta*550)
			duel_previous_dx=boar.x-hero.x
			challenge_ride=boar.x>hero.x+510
		return
	if chapter_number==1 and phase==Phase.FIGHT:
		super._tick(delta)
		return
	if paused or phase != Phase.EXPLORE:
		return
	if not is_instance_valid(exploration):return
	var was_inside:bool=exploration.inside
	super._tick(delta)
	if phase!=Phase.EXPLORE:return
	if _try_prebattle():
		return
	if chapter_number==5:
		var in_line:=hero.x>ARENA_START-3650.0 or not _front_enemy().is_empty()
		cover_time=move_toward(cover_time,1.0 if in_line else 0.0,delta*1.6)
		if is_instance_valid(battle_dust):
			battle_dust.position=Vector2(hero.x-camera_x+100,524.0)
			battle_dust.emitting=in_line and phase==Phase.EXPLORE
	if chapter_number==2 and not exploration.inside and not aul_on_foot and phase==Phase.EXPLORE:
		var grip_target:float=1.0 if stride_moving and stride_sprinting else 0.0 if stride_moving else mounted_grip
		mounted_grip=move_toward(mounted_grip,grip_target,delta*3.4)
	if mounted_recoil_speed!=0.0 and phase==Phase.EXPLORE and grounded and not exploration.inside:
		hero.x=clampf(hero.x+mounted_recoil_speed*delta,50.0,WORLD_END-80.0)
		hero.y=_floor_at(hero.x)
		mounted_recoil_speed=move_toward(mounted_recoil_speed,0.0,900.0*delta)
	if was_inside:
		if chapter_number==2 and not exploration.inside:
			aul_on_foot=false
			_reset_stride()
		return
	if lesson_open or drink_time>0.0 or elder_intro>0.0: return
	if is_instance_valid(exploration) and (exploration.inside or exploration.bounce>0 or exploration.collapsing or exploration.remount_left>0):return
	if phase != Phase.EXPLORE:
		return
	if chapter_number == 3 and duel in ["bows","spears"]:
		_duel_step(delta)
	else:
		_battle_step(delta)
	if phase == Phase.EXPLORE:
		_fly_arrows(delta)
		_face_nearby_enemy()

func _try_prebattle() -> bool:
	if prebattle_seen or exploration.inside or phase!=Phase.EXPLORE:
		return false
	if chapter_number==2 and hero.x>1080.0:
		prebattle_lines=[["Кабанбай","Уступите дорогу. Нам не нужна новая схватка."],["Джунгарский разведчик","Путь закрыт. Мы не отступим."]]
	elif chapter_number==3 and duel=="approach" and hero.x>ARENA_START-120 and sector_index>=sectors.size():
		prebattle_lines=[["Кабанбай","Арслан, поверни коня. Ещё можно разойтись миром."],["Арслан","Пусть наши луки решат, кто отступит!"]]
	elif chapter_number==4 and hero.x>1080:
		prebattle_lines=[["Кабанбай","Уведите дозор со склона. Я пропущу вас."],["Джунгарский воин","Попробуй сперва пройти мимо наших лучников!"]]
	elif chapter_number==5 and hero.x>ARENA_START-3500.0:
		prebattle_lines=[["Кабанбай","Отступите. Я не дам вам догнать мой отряд."],["Джунгарский воин","Один против всех? Тогда держись!"]]
	else:
		return false
	prebattle_seen=true
	prebattle_index=0
	phase=Phase.ENCOUNTER
	_show_panel(str(prebattle_lines[0][0]),str(prebattle_lines[0][1]),"Далее")
	return true

func _remember_attack() -> void:
	if empowered:
		return
	recent_attacks.append(combo_step)
	if recent_attacks.size()>5:
		recent_attacks.pop_front()

func _predicts_next() -> bool:
	if recent_attacks.size()<5:
		return false
	return recent_attacks[0]==recent_attacks[3] and recent_attacks[1]==recent_attacks[4] and recent_attacks[2]==combo_step

func _face_nearby_enemy() -> void:
	if chapter_number not in [2,4,5] or aul_on_foot or exploration.inside or stride_moving or attack_timer>0.0 or not grounded:
		return
	var nearest:float=450.0
	var target_x:float=hero.x
	for guard in guards:
		if int(guard.get("hp",0))<=0:
			continue
		var distance:float=absf(float(guard.x)-hero.x)
		if distance<nearest:
			nearest=distance
			target_x=float(guard.x)
	if nearest<450.0 and absf(target_x-hero.x)>20.0:
		facing=signf(target_x-hero.x)

func _battle_step(delta:float) -> void:
	while sector_index < sectors.size():
		var sector := sectors[sector_index]
		_deploy(sector)
		if sector.left>0 or not _active(sector.id).is_empty():
			var edge:float=sector.zone.y+30
			if hero.x>edge:
				hero.x=edge
				if grounded: hero.y=_floor_at(edge)
			break
		# After a cleared encounter, retry from the last grounded spot reached.
		if exploration.safe.x>checkpoint_x:
			checkpoint=true
			checkpoint_x=exploration.safe.x
			checkpoint_y=exploration.safe.y
		sector_index += 1
	if chapter_number==4:_ally_step(delta)
	for g in guards:
		var previous_x: float = g.x
		var previous_step:float=g.get("stride",0.0)
		_guard_step(g,delta)
		if g.hp>0:
			var separation:=176.0 if g.mounted else 80.0 if chapter_number==1 else 100.0
			var side:float=g.get("side",1.0 if g.x>=hero.x else -1.0)
			if (g.x-hero.x)*side<separation:
				g.x=hero.x+side*separation
			g.side=side
			g.floor=_floor_at(g.x)
		var stride_length := 140.0 if chapter_number==2 and g.mounted else 125.0 if g.mounted else 90.0
		g.stride = fposmod(float(g.get("stride", 0.0)) + absf(g.x-previous_x) * 6.0 / stride_length, 6.0)
		if chapter_number>=4 and g.moving and g.hp>0 and g.stride<previous_step and absf(g.x-hero.x)<790:
			_leave_ground_mark(g.x,g.floor,false)
			_hoof_dust(Vector2(g.x,g.floor),g.facing)
		if g.mounted and g.moving and g.hp>0 and g.stride<previous_step and absf(g.x-hero.x)<790:
			_hoof_dust(Vector2(g.x,g.floor),g.facing)
			_leave_ground_mark(g.x,g.floor,true)
		if phase!=Phase.EXPLORE:
			return
	if sector_index < sectors.size():
		var sector := sectors[sector_index]
		var pair:=_active(sector.id).filter(func(g):return g.state!="arrive")
		if pair.size()>=2:
			pair.sort_custom(func(a,b):return a.x<b.x)
			# Keep the leading fighter in reach even along a slope or at a gate.
			var spacing:=85.0 if chapter_number==5 else 98.0
			for i in range(1,pair.size()):
				pair[i].x=maxf(pair[i].x,pair[i-1].x+spacing)
				pair[i].floor=_floor_at(pair[i].x)
	var all_clear := sector_index >= sectors.size()
	if chapter_number==3 and duel=="approach" and all_clear and hero.x>=ARENA_START+60:
		duel="bows"
		challenge_ride=true
		boar=Vector2(maxf(hero.x+1060,camera_x+get_viewport_rect().size.x+130),FLOOR_Y)
		_begin_faceoff()
		boar_hp=boss_max_hp
		duel_previous_dx=boar.x-hero.x
		_notice("Три попадания или три прыжка через всадника")
	elif chapter_number>1 and all_clear and hero.x>=float(stage.exit_x) and (chapter_number!=3 or duel=="rally"):
		_win()

func _front_enemy()->Dictionary:
	var front:Dictionary={}
	for guard in guards:
		if guard.hp<=0 or absf(guard.x-hero.x)>720:continue
		if front.is_empty() or guard.x<front.x:front=guard
	return front

# The companion takes a second opponent, leaving the vanguard to the player.
func _ally_step(dt:float)->void:
	ally_time-=dt
	ally_swing=maxf(0,ally_swing-dt)
	var lead:=_front_enemy()
	ally_target={}
	for guard in guards:
		if guard.hp<=0 or guard==lead or guard.x>hero.x+460 or guard.state=="arrive":continue
		if ally_target.is_empty() or guard.x<ally_target.x:ally_target=guard
	var goal:float=hero.x-103 if ally_target.is_empty() else ally_target.x-105
	var old:=ally_x
	ally_x=move_toward(ally_x,goal,dt*344)
	ally_gait=fposmod(ally_gait+absf(ally_x-old)/112.0,1)
	if ally_hp<=0 and ally_time<=0:
		ally_hp=4
		ally_time=.65
		return
	if ally_target.is_empty() or absf(ally_x-goal)>24 or ally_time>0:return
	ally_swing=.32
	ally_time=1.25
	ally_target.hp-=1
	ally_target.hit=.16
	_burst(Vector2(ally_target.x-24,ally_target.floor-96),Color("ffe497"),5)
	if ally_target.hp<=0:
		kills+=1
		defeated_enemies["soldier_%d"%guards.find(ally_target)]=true

func _space_pair(a: Dictionary,b: Dictionary,z: Vector2) -> void:
	var left: Dictionary = a if a.x<=b.x else b
	var right: Dictionary = b if left==a else a
	var space := minf(145.0,z.y-z.x)
	if right.x-left.x<space:
		left.x=clampf((left.x+right.x-space)*0.5,z.x,z.y-space)
		right.x=left.x+space

func _guard_step(g: Dictionary,dt: float) -> void:
	g.age+=dt
	g.hit=maxf(0,g.hit-dt)
	if g.hp<=0:
		g.down+=dt
		return
	g.floor=_floor_at(g.x)
	g.block=maxf(0.0,float(g.get("block",0.0))-dt)
	if g.get("recoil",0.0)>0.0:
		var speed:float=g.recoil
		g.x+=signf(g.x-hero.x)*speed*dt
		g.recoil=move_toward(speed,0.0,1350*dt)
		g.moving=false
		return
	if g.state=="arrive":
		var destination:float=clampf(hero.x+(92 if chapter_number==1 else 250),g.zone.x,g.zone.y)
		var old_x:float=g.x
		var approach_speed:=clampf(absf(g.x-hero.x)*.81,160.0,370.0 if g.mounted else 290.0)
		g.x=move_toward(g.x,destination,dt*approach_speed)
		g.floor=_floor_at(g.x)
		g.moving=absf(g.x-old_x)>0.05
		if g.moving:g.facing=signf(g.x-old_x)
		if (g.x<=g.zone.y or absf(g.x-hero.x)<315) and (not sectors[g.id].camp or g.age>0.55):
			g.state="patrol"
		return
	var z: Vector2=g.zone
	var with_ally:=chapter_number==4 and g==ally_target and ally_hp>0 and absf(ally_x-g.x)<145
	var dx: float=(ally_x if with_ally else hero.x)-g.x
	var engage: bool = hero.x>=z.x-800 and hero.x<=z.y+180
	g.moving=false
	g.timer-=dt
	match g.state:
		"patrol":
			if not engage:
				return
			g.facing=1.0 if dx>=0 else -1.0
			var reach := 310.0 if g.bow else 185.0 if g.mounted else 89.0 if chapter_number==1 else 116.0
			var dest := clampf(hero.x-g.facing*reach,z.x-650,z.y+150)
			var old: float=g.x
			if absf(dx)>reach+12:
				g.x=move_toward(g.x,dest,dt*(265 if g.mounted else 217))
			g.moving=absf(g.x-old)>0.05
			if absf(dx)<(510 if g.bow else 210 if g.mounted else 160) and g.timer<=0:
				g.state="aim"
				g.timer=BOW_WINDUP if g.bow else MELEE_WINDUP
		"aim":
			var contact:=176.0 if g.mounted else 90.0
			if not g.bow and not with_ally and dx*g.facing>contact:
				var advance:=minf(absf(dx)-contact,dt*(250.0 if g.mounted else 185.0))
				g.x=clampf(g.x+g.facing*advance,z.x-650,z.y+150)
				g.moving=advance>0.05
				g.floor=_floor_at(g.x)
				dx=hero.x-g.x
			if g.timer<=0:
				g.state="strike"
				g.timer=0.24
				if with_ally:
					ally_hp-=1
					if ally_hp<=0:ally_time=1.8
					_burst(Vector2(ally_x,_floor_at(ally_x)-88),Color("e5c484"),4)
				elif g.bow:
					_arrow(Vector2(g.x,g.floor-(116 if g.mounted else 77)),g.facing,false)
				elif engage and dx*g.facing>=-12 and absf(dx)<(205 if g.mounted else 161) and hero.y>g.floor-62 and invulnerable<=0:
					_hurt(g.x)
				if not g.bow:
					audio.play("enemy" if chapter_number==1 else "spear")
		"strike":
			if g.timer<=0:
				g.state="patrol"
				g.timer=1.15 if g.bow else 0.85

func _arrow(p: Vector2,dir: float,ally: bool) -> void:
	arrows.append({"p":p,"v":dir*(650.0 if ally else 520.0),"vy":-48.0,"ally":ally,"age":0.0})
	audio.play("bow")

func _fly_arrows(dt:float) -> void:
	for i in range(arrows.size()-1,-1,-1):
		var shot:Dictionary=arrows[i]
		var prev:Vector2=shot.p
		shot.vy=float(shot.get("vy",-48.0))+105.0*dt
		shot.p+=Vector2(shot.v,shot.vy)*dt
		shot.age+=dt
		var target:Vector2=boar if shot.ally else hero
		var height:=160.0 if _is_mounted() else 113.0
		var body_rect:=Rect2(target-Vector2(26,height),Vector2(52,height-5))
		var entry_x:=clampf(prev.x,body_rect.position.x,body_rect.end.x)
		var fraction:=clampf((entry_x-prev.x)/(shot.v*maxf(dt,0.00001)),0.0,1.0)
		var intercept:=prev.lerp(shot.p,fraction)
		if body_rect.grow(1.0).has_point(intercept) and (not shot.ally or duel=="bows"):
			arrows.remove_at(i)
			if shot.ally:
				boar_hp=maxi(1,boar_hp-1)
				_register_normal_hit()
				hit_flash=0.16
				audio.play("hit")
			elif invulnerable<=0: _hurt(shot.p.x)
			if phase==Phase.LOST:return
		elif shot.age>2.8 or shot.p.y>_floor_at(shot.p.x):
			arrows.remove_at(i)

func _attack(power:bool=false)->void:
	if not (exploration.room_grounded if exploration.inside else grounded and vertical_speed>=0):return
	if attack_timer>0 or drink_time>0 or (power and super_charge_hits<SUPER_REQUIRED_HITS):return
	if chapter_number==3 and duel=="bows" and not exploration.inside:
		if power and not _held("attack"):return
		super._attack(false)
	else:
		super._attack(power)

func _duel_step(dt:float) -> void:
	var arena_end:=ARENA_START+1800
	hero.x=clampf(hero.x,ARENA_START+40,arena_end-60)
	var previous_attack:=duel_attack_timer
	duel_attack_timer=maxf(0,duel_attack_timer-dt)
	duel_cooldown-=dt
	var dx:float=hero.x-boar.x
	if duel=="bows":
		if previous_attack>0.15 and duel_attack_timer<=0.15:
			_arrow(boar+Vector2(46*arslan_bow_facing,-112),arslan_bow_facing,false)
		boar.x+=arslan_dir*285*dt
		if absf(dx)<590 and absf(dx)>210 and not duel_shot and dx*arslan_dir>0:
			duel_shot=true
			duel_attack_timer=0.30
			arslan_bow_facing=arslan_dir
		var new_dx:=boar.x-hero.x
		if grounded:
			jump_counted=false
		if new_dx*duel_previous_dx<=0 and absf(new_dx)<80:
			if hero.y<FLOOR_Y-74 and not jump_counted:
				passes+=1
				jump_counted=true
				audio.play("pickup")
			elif hero.y>FLOOR_Y-73 and invulnerable<=0:
				_hurt(boar.x)
		duel_previous_dx=new_dx
		if boar.x<ARENA_START+90 or boar.x>arena_end-90:
			boar.x=clampf(boar.x,ARENA_START+90,arena_end-90)
			arslan_dir=-arslan_dir
			duel_shot=false
		if passes>=3 or boar_hp<=boss_max_hp-3:
			duel="spears"
			arrows.clear()
			spear_round=1
			crossings=0
			duel_attack_timer=0
			duel_mode="approach"
			duel_cooldown=.65
			attack_timer=0
			swing_hits.clear()
			_notice("Раунд I · Скрести копья дважды")
	else:
		_spear_step(dt,arena_end)
	boar_facing=arslan_dir

func _spear_step(dt:float,end:float)->void:
	clash_time=maxf(0.0,clash_time-dt)
	arslan_dir=-1.0 if boar.x>=hero.x else 1.0
	facing=-arslan_dir
	var distance:=absf(hero.x-boar.x)
	if distance<174:
		hero.x=clampf(boar.x+arslan_dir*174,ARENA_START+40,end-60)
		boar.x=hero.x-arslan_dir*174
	match duel_mode:
		"approach":
			boar.x=move_toward(boar.x,hero.x-arslan_dir*202,dt*300)
			if distance<=222 and duel_cooldown<=0:
				duel_mode="windup"
				duel_cooldown=.85
		"windup":
			if duel_cooldown<=0:
				duel_mode="thrust"
				duel_cooldown=.35
				duel_attack_timer=.30
				audio.play("spear")
		"thrust":
			boar.x=move_toward(boar.x,hero.x-arslan_dir*177,dt*375)
			if duel_cooldown<=.16:
				if spear_round==2 and absf(boar.x-hero.x)<212 and grounded and invulnerable<=0:
					_hurt(boar.x)
				duel_mode="recover"
				duel_cooldown=1.55
		"recover","recoil":
			if duel_mode=="recoil":
				boar.x=clampf(boar.x-arslan_dir*dt*175,ARENA_START+60,end-60)
				hero.x=clampf(hero.x+arslan_dir*dt*84,ARENA_START+40,end-60)
			if duel_cooldown<=0:
				if spear_round==1 and crossings>=2:
					spear_round=2
					boar_hp=4
					boss_max_hp=4
					_notice("Ничья! Раунд II · Ударь после выпада")
				duel_mode="approach"

func _spear_contact()->void:
	if duel_mode=="recoil" or not _can_hit(Rect2(boar.x-48,FLOOR_Y-180,96,180),"arslan"):return
	swing_hits.arslan=true
	var impact:Vector2=(hero+boar)*.5-Vector2(0,119)
	if spear_round==1 or duel_mode!="recover":
		if spear_round==1:
			crossings+=1
			duel_mode="recoil"
			duel_cooldown=.48
		elif duel_mode=="thrust":
			duel_mode="recover"
			duel_cooldown=1.55
		duel_attack_timer=.16
		audio.play("clash")
		_burst(impact,Color("fff59a"),14)
		clash_time=.23
		hitstop_left=.08
		shake=5
		return
	boar_hp=maxi(0,boar_hp-_strike_damage())
	_register_normal_hit()
	hitstop_left=.06
	hit_flash=.16
	shake=6
	audio.play("hit")
	_burst(boar-Vector2(0,128),Color("ffde79"),9)
	if boar_hp==0:
		defeated_enemies["arslan"]=true
		duel="rally"
		defeated_at=clock
		arrows.clear()
		_notice("Арслан повержен. Путь к отряду открыт.")

func _resolve_attack() -> void:
	if chapter_number==1:
		super._resolve_attack()
	if attack_timer<=0 or phase!=Phase.EXPLORE:
		return
	if chapter_number==3 and duel=="bows" and not exploration.inside:
		if grounded and attack_timer<=0.15 and not swing_hits.has("bow"):
			swing_hits.bow=true
			shots_fired+=1
			_arrow(hero+Vector2(48*facing,-113),facing,true)
		return
	if chapter_number==3 and duel=="spears":
		_spear_contact()
		return
	for i in range(guards.size()):
		var g: Dictionary=guards[i]
		var key := "soldier_%d"%i
		if g.hp>0 and _can_hit(Rect2(g.x-35,g.floor-(170 if g.mounted else 125),70,170),key):
			swing_hits[key]=true
			var guarding:bool=chapter_number!=1 and not empowered and combo_step!=3 and g.state in ["patrol","aim"] and _predicts_next() and g.age>=float(g.get("brace_until",0.0))
			if guarding:guard_attempts+=1
			if guarding and not ledger.pierces(guard_attempts):
				g.brace_until=g.age+5.0
				g.state="patrol"
				g.timer=0.32
				g.block=.30
				g.recoil=220.0
				_burst(Vector2(g.x+g.facing*35,g.floor-(117 if g.mounted else 80)),Color("ffda85"),7)
				hitstop_left=.04
				audio.play("hit")
				continue
			g.hp=0 if empowered else maxi(0,g.hp-_strike_damage())
			if not empowered:
				_register_normal_hit()
				_remember_attack()
			g.hit=0.20
			g.recoil=185.0 if combo_step==3 else 105.0
			hitstop_left=0.07 if combo_step==3 or empowered else 0.045
			shake=maxf(shake,5.0)
			# A well-timed hit can interrupt the windup. The defender can commit
			# their next attack even if the player continuously holds the button.
			if g.hp>0 and g.state=="aim" and g.age>=float(g.get("brace_until",0)):
				g.state="patrol"
				g.timer=.16
				g.brace_until=g.age+1.15
			_burst(Vector2(g.x+g.facing*26,g.floor-(118 if g.mounted else 75)),Color("ffce71"),7)
			audio.play("hit")
			if g.hp==0:
				kills+=1
				defeated_enemies[key] = true
				sectors[g.id].deploy_after=elapsed+.45

func _hurt(source_x:float=INF) -> void:
	if invulnerable>0:
		return
	if chapter_number>1 and not exploration.inside:
		mounted_recoil_speed=180.0 if (is_finite(source_x) and hero.x>=source_x) or (not is_finite(source_x) and facing<0.0) else -180.0
	hp-=1
	invulnerable=1.55
	heal_timer=0
	damage_taken+=1
	shake=7
	audio.play("hurt")
	if hp<=0:
		deaths+=1
		_record_death()
		phase=Phase.LOST
		if exploration.inside:
			_show_panel("Пещера", "Отступай, когда соперник готовится к атаке. Затем отвечай копьём.", "К привалу")
		elif chapter_number == 1:
			_show_panel("Поднимись, Ерасыл", "Перепрыгни бросок кабана и отвечай копьём.", "К привалу")
		else:
			_show_panel("Отряд рассеян","Попробуй снова. Следи за замахом воина и тетивой лучника. Перепрыгни стрелу или отступи от замаха.","Повторить бой")

func _win() -> void:
	if chapter_number==1:
		super._win()
		return
	if victory_timer>=0:
		return
	victory_timer=0.0
	facing=-1.0 if chapter_number==5 else 1.0
	attack_timer=0.0
	super_timer=0.0
	_reset_stride()
	victory_line=["","Это была нелёгкая победа.","Я выдержал поединок. Теперь — к своим.","Путь свободен. Я иду дальше.","Я дал отряду время. Пора отступать."][chapter_number-1]
	phase=Phase.CINEMATIC
	_clear_input()
	audio.play("win")

func _tick_cinematic(dt:float) -> void:
	if chapter_number==1:
		super._tick_cinematic(dt)
		return
	if victory_timer>=0:
		victory_timer+=dt
		if chapter_number==2:
			if victory_timer>0.82:
				var old_x:=hero.x
				hero.x+=350.0*dt
				hero.y=_floor_at(hero.x)
				_step_stride(dt,hero.x-old_x,true,true)
			if hero.x-camera_x>get_viewport_rect().size.x+105.0 or victory_timer>4.2:
				_finish_level()
		elif chapter_number==5 and victory_timer<4.5:
			cover_time=move_toward(cover_time,0,dt*1.25)
			if victory_timer>=2.13:
				hero.x-=445.0*dt
				_step_stride(dt,445*dt,true,true)
				footstep_timer-=dt
				if footstep_timer<=0.0:
					_hoof_dust(hero,-1)
					audio.play("hoof")
					footstep_timer=.31
		elif victory_timer>=(7.7 if chapter_number==5 else 1.8):
			_finish_level()

func _refresh_ui() -> void:
	super._refresh_ui()
	if is_instance_valid(battle_dust) and phase!=Phase.EXPLORE:battle_dust.emitting=false
	if army_total>0:loot_label.text=tr("Враги  %d / %d")%[defeated_enemies.size(),army_total]
	if is_instance_valid(objective_strip):
		objective_strip.visible=chapter_number==3 and duel in ["bows","spears"] and phase==Phase.EXPLORE and countdown<=0 and not paused
		if objective_strip.visible:
			objective_strip.position=Vector2(379,78)
			objective_strip.size=Vector2(522,58)
			objective_strip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			if duel=="spears":
				objective_strip.text=tr("I   Скрести копья   %d / 2")%crossings if spear_round==1 else tr("II   Защита открыта · Бей!") if duel_mode=="recover" else tr("II   Перепрыгни выпад и ответь ударом")
				return
			objective_strip.text=tr("ЛУК   %d / 3     ◆     ПРЫЖКИ   %d / 3") % [mini(3,boss_max_hp-boar_hp),passes]

func _draw() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if chapter_number==1:
		super._draw()
		if phase in [Phase.EXPLORE,Phase.FIGHT]:
			_draw_guard_sprites(get_viewport_rect().size.x)
			for arrow in arrows:
				art.arrow(self,arrow.p-Vector2(camera_x,0),signf(arrow.v))
		return
	if stage.is_empty():
		return
	if chapter_number==5 and phase==Phase.CINEMATIC and victory_timer>=4.5:
		chapter_screen.draw_story(self,5,victory_timer,false)
		Style.rim(self,Rect2(110,402,778,202),Color("0b3b40"))
		Style.rim(self,Rect2(909,270,262,334),Color("114949"))
		Portrait.paint(self,14,Rect2(926,287,228,300),false,roundi(sin(clock*2)*2))
		draw_string(Style.face(3),Vector2(153,464),tr("Шакшак Жанибек"),HORIZONTAL_ALIGNMENT_LEFT,700,30,Style.LIT)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(153,509),tr("«В седло, батыр! Отряд уже за склоном». Кабанбай принимает поводья и вместе с Жанибеком уходит в степь."),HORIZONTAL_ALIGNMENT_LEFT,688,22,-1,Color("fff0ca"))
		return
	if phase in [Phase.INTRO,Phase.OUTRO,Phase.ENCOUNTER]:
		var picture := [0,0,1,3,4][chapter_number-1] as int
		if phase == Phase.ENCOUNTER or (chapter_number==3 and phase==Phase.OUTRO):
			picture=2
		elif phase==Phase.OUTRO:
			picture=[0,1,2,4,5][chapter_number-1]
		chapter_screen.draw_story(self,picture,clock,false)
		return
	var size := get_viewport_rect().size
	if chapter_number>=4:_distant_troops(size.x)
	_draw_ground_marks()
	for rect in route_platforms:
		art.platform(self,rect,camera_x,chapter_number,route_depths)
	_draw_scenic_rocks()
	_draw_layout_decor()
	for s in spikes:
		art.spikes(self,s,camera_x,FLOOR_Y)
	_draw_guard_sprites(size.x)
	if chapter_number==3 and duel in ["bows","spears"]:
		var moving := duel=="bows" or duel_mode in ["approach","thrust"]
		var arslan_gait:="run" if moving else "idle"
		var arslan_clip:="attack" if duel_attack_timer>0 else "block" if duel=="spears" and duel_mode=="windup" else "hurt" if hit_flash>0 else arslan_gait
		CastArt.pose(self,boar-Vector2(camera_x,0),arslan_dir,12,arslan_clip,1-duel_attack_timer/.30,.87,clock,{"wear":boss_max_hp-boar_hp,"cross":clash_time>0,"mounted":true,"gait":arslan_gait,"bow":duel=="bows","cycle":boar_stride/6.0})
	elif chapter_number==3 and defeated_enemies.has("arslan") and clock-defeated_at<2.8:
		var down:=clampf((clock-defeated_at)*1.6,0,1)
		_draw_mount(self,boar-Vector2(camera_x+arslan_dir*65*down,0),arslan_dir,.87,true)
		CastArt.pose(self,boar-Vector2(camera_x-arslan_dir*40*down,52*(1-down)),arslan_dir,12,"down",down,.87,clock)
	if chapter_number==5 and phase==Phase.CINEMATIC:
		_draw_return_to_horses()
	elif _is_mounted() and is_instance_valid(exploration) and (exploration.collapsing or exploration.remount_left>0):
		_draw_dismounted_transition()
	elif _is_mounted():
		var foot:=hero-Vector2(camera_x,0)
		var bow:=chapter_number==3 and duel=="bows"
		var factor:=.90 if chapter_number==2 else .81
		if hp<=0:
			if death_at<0: death_at=clock
			var fall:=clampf((clock-death_at)*1.6,0,1)
			_draw_mount(self,foot-Vector2(facing*72*fall,0),facing,factor,false)
			CastArt.pose(self,foot+Vector2(facing*42*fall,-50*(1-fall)),facing,chapter_number-1,"down",fall,factor,clock)
		elif drink_time>0:
			CastArt.pose(self,foot,facing,chapter_number-1,"drink",1-drink_time/.85,factor,clock,{"mounted":true})
		else:
			var gait:="jump" if not grounded else "run" if stride_sprinting and stride_moving else "walk" if stride_moving else "idle"
			var clip:="attack" if attack_timer>0 else "hurt" if invulnerable>1.3 else gait
			var motion:=1.0-attack_timer/.30 if clip=="attack" else 1.0-(invulnerable-1.3)/.25 if clip=="hurt" else run_clock
			if grounded: _shadow(foot,68)
			if chapter_number==2 and victory_timer>=.12 and victory_timer<.82:
				var lift:=sin(PI*(victory_timer-.12)/.70)
				gait="jump" if lift>.20 else "idle"
				foot.y-=roundf(19*lift)
			CastArt.pose(self,foot,facing,chapter_number-1,clip,motion,factor,clock,{"mounted":true,"cross":clash_time>0,"bow":bow,"combo":combo_step,"wear":MAX_HP-hp,"gait":gait,"cycle":run_clock})
	else:
		_draw_hero(hero-Vector2(camera_x,0))
	if chapter_number==3 and duel=="spears" and clash_time>0:
		var center:=((hero+boar)*.5-Vector2(camera_x,122)).round()
		for j in range(9):
			var ray:=Vector2.RIGHT.rotated(j*TAU/9.0)
			var spread:=1.0-clash_time/.23
			var pt:=center+ray*(7+spread*25)
			draw_line(pt.round(),(pt+ray*(1.0-spread)*21).round(),Color("fff2ab"),3,false)
		draw_rect(Rect2(center-Vector2(4,4),Vector2(8,8)),Color("fff9dd"))
	_draw_super_strike(self, hero - Vector2(camera_x, 0), _is_mounted())
	weather.draw_precipitation(self,camera_x,clock,size.x)
	for a in arrows:
		var p: Vector2=a.p-Vector2(camera_x,0)
		var dir:=signf(a.v)
		art.arrow(self,p,dir,atan2(a.get("vy",0.0),absf(a.v))*dir)
	for particle in particles:
		draw_rect(Rect2(particle.p-Vector2(camera_x,0),Vector2(4,4)),particle.color)
	_draw_victory_line()
	_draw_aul_entry_hint()

func _draw_return_to_horses()->void:
	var foot:=hero-Vector2(camera_x,0)
	var arrival:=1.0-smoothstep(0,1.44,victory_timer)
	var mount:=smoothstep(1.44,2.13,victory_timer)
	var own:=foot-Vector2(643*arrival,0)
	var companion:=own-Vector2(186,9)
	var moving:=arrival>.01 or mount>=1
	var dir:=1.0 if victory_timer<1.43 else -1.0
	var gait:="run" if moving else "idle"
	var step:=fposmod(-arrival*4.8,1) if arrival>0 else run_clock
	_shadow(companion,66)
	_shadow(own,69)
	CastArt.pose(self,companion,dir,14,gait,step,.84,clock,{"mounted":true})
	if mount<1:
		draw_set_transform(own.round(),0,Vector2(dir*.9,.9))
		CastArt.steed(self,step,gait,false)
		draw_set_transform(Vector2.ZERO)
		var lift:=Vector2(36*sin(mount*PI),-69*mount-24*sin(mount*PI))
		CastArt.pose(self,foot+lift,-1.0,3,"jump" if mount>0 else "idle",mount,1.04-.14*mount,clock,{"banner":false})
	else:
		CastArt.pose(self,foot,-1.0,3,"run",run_clock,.90,clock,{"mounted":true,"wear":MAX_HP-hp})

func _draw_aul_entry_hint() -> void:
	if not _can_enter_aul():return
	var panel_rect:=_aul_entry_rect()
	draw_rect(panel_rect,Color("102d31df"),true)
	draw_rect(panel_rect,Color("ebce86"),false,2.0)
	var door:=Rect2(panel_rect.position+Vector2(17,12),Vector2(22,31))
	draw_rect(door,Color("e4c181"),false,3.0)
	draw_circle(door.position+Vector2(17,17),2.0,Color("e4c181"))
	draw_string(ThemeDB.fallback_font,panel_rect.position+Vector2(51,35),tr("ВОЙТИ"),HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("fff0c5"))

func _draw_mount(canvas:CanvasItem,foot:Vector2,dir:float,factor:float,foe:bool)->void:
	canvas.draw_set_transform(foot.round(),0,Vector2(dir*factor,factor))
	CastArt.steed(canvas,0,"idle",foe)
	canvas.draw_set_transform(Vector2.ZERO)

func _draw_dismounted_transition()->void:
	var foot:=hero-Vector2(camera_x,0)
	if exploration.collapsing:
		var t:=clampf(exploration.collapse_time/.5,0,1)
		var horse:=Vector2(exploration.collapse_x-camera_x+facing*146*smoothstep(0,1,t),FLOOR_Y-44*sin(PI*t))
		_draw_mount(self,horse,facing,.9 if chapter_number==2 else .81,false)
		_paint_drop(self,foot-Vector2(0,62*(1-smoothstep(0,.85,t))),_breakthrough_pose())
	else:
		var t:float=1.0-exploration.remount_left/exploration.REMOUNT_TIME
		_draw_mount(self,foot,facing,.9 if chapter_number==2 else .81,false)
		var rider:=foot-Vector2(facing*44*(1-t),62*smoothstep(0,1,t))
		_paint_drop(self,rider,lerpf(4.0,2.0,t))

func _draw_guard_sprites(width:float) -> void:
	for g in guards:
		if g.hp<=0 and g.down>2.8:
			continue
		var p:=Vector2(g.x-camera_x,g.floor)
		if p.x < -260 or p.x>width+260:
			continue
		var state := "down" if g.hp<=0 else "hurt" if g.hit>0 else str(g.state)
		if chapter_number>1:
			_shadow(p,64 if g.mounted else 29)
			_paint_defender(self,g,p)
			if g.hp>0 and not g.mounted and (g.hit>0 or g.get("leader",false)):
				var bar:=p-Vector2(29,181 if g.get("leader",false) else 157)
				draw_rect(Rect2(bar,Vector2(58,7)),Color("2b1523"))
				draw_rect(Rect2(bar+Vector2(2,2),Vector2(roundf(54.0*g.hp/g.get("max_hp",6)),3)),Color("f19b52"))
			continue
		if g.mounted and g.hp<=0:
			_fallen_rider(p,g.facing,g.down)
		elif g.mounted:
			var preparation:=CharacterFrames.action_step(g.timer,BOW_WINDUP if g.bow else MELEE_WINDUP)*0.50 if state=="aim" else -1.0
			var rider_tint := Color("ffd3c2") if chapter_number==2 and g.hit>0.0 else _army_color()
			_rider(p,g.facing,false,state=="strike",g.bow,false,rider_tint,g.get("stride",0.0),false,g.moving,g.timer * 1.25,0,preparation)
		elif chapter_number == 1:
			var clip := "down" if state=="down" else "hurt" if state=="hurt" else "windup" if state in ["aim","strike"] else "run" if g.moving else "idle"
			var step := _guard_frame(g)
			_shadow(p,39)
			character_frames.pose(self,"boar",clip,step,p,g.facing,Color("efc294") if g.id%2==0 else Color("d4aa8f"),0.0,.55+.065*g.id)
		else:
			_infantry(p,g)

func _paint_defender(canvas:Node2D,g:Dictionary,p:Vector2)->void:
	var mounted:bool=g.get("mounted",false)
	var gait:="run" if g.get("moving",false) else "idle"
	var clip:=gait
	var cycle:float=float(g.get("stride",0.0))/6.0
	var t:=cycle
	if g.hp<=0:
		clip="down"
		gait="idle"
		t=clampf(g.down*1.7,0,1)
	elif g.get("block",0.0)>0:
		clip="block"
		t=1.0-g.block/.30
	elif g.hit>0:
		clip="hurt"
		t=1.0-g.hit/.20
	elif g.state in ["aim","windup"]:
		clip="aim"
		t=.32*(1.0-g.timer/(BOW_WINDUP if g.bow else MELEE_WINDUP))
	elif g.state=="strike":
		clip="strike"
		t=.32+.68*(1.0-g.timer/.24)
	var height:=.9 if mounted and chapter_number==2 else .81 if mounted else .95
	if mounted and clip=="down":
		_draw_mount(canvas,p+Vector2(-g.facing*75*t,0),g.facing,height,true)
		p+=Vector2(g.facing*45*t,-44*(1-t))
		mounted=false
	var leader:bool=g.get("leader",false)
	var wear:int=maxi(0,int(g.get("max_hp",5))-int(g.hp))
	CastArt.pose(canvas,p,g.get("facing",-1.0),13 if leader else 5 if g.bow else 4,clip,t,1.06 if leader else height,clock,{"wear":wear,"combo":g.get("variant",1),"mounted":mounted,"bow":g.bow,"cycle":cycle,"gait":gait})

func _guard_frame(g: Dictionary) -> float:
	if g.hp<=0: return minf(g.down*9.0,5.999)
	if g.state=="aim": return character_frames.action_step(g.timer,BOW_WINDUP if g.bow else MELEE_WINDUP)
	if g.state=="strike": return character_frames.action_step(g.timer,0.24)
	if g.moving: return g.get("stride",0.0)
	# Breathing is slower than a gait and each defender starts at a different pose.
	return 1.0 if fposmod(g.age+float(g.id)*0.39,2.3)<0.16 else 0.0

func _infantry(p:Vector2,g:Dictionary) -> void:
	var row:=3 if g.state=="strike" else 2 if g.state=="aim" else 1 if g.moving else 0
	_shadow(p,26)
	CharacterFrames.Cast.guard(self,p,g.facing,g.bow,row,_guard_frame(g),g.hit,g.down,g.hp<=0,1.0 if chapter_number==2 else .94,_army_color())

func _companion(p:Vector2,dir:float) -> void:
	_rider(p,dir,true,false,false,false,Color(0.78,0.76,0.60))
	draw_string(ThemeDB.fallback_font,p-Vector2(46,181),"ЖАНИБЕК",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffdb9b"))

func _rider(p: Vector2,dir: float,ally: bool,strike: bool,bow: bool,leader: bool,tint:=Color.WHITE,frame_step:float=-1,armored:=false,moving:=true,strike_left:=0.0,pitch:=0.0,preparation:float=-1.0) -> void:
	var step:=fposmod(clock*15,6.0) if frame_step<0 else frame_step
	var factor:=1.34 if leader else 1.24
	_shadow(p,64)
	if chapter_number==2 and ally and armored:
		var teen_clip := "ride_idle"
		var teen_step := 0.0
		if drink_time>0:
			teen_clip="ride_drink"
			teen_step=CharacterFrames.action_step(drink_time,0.85)
		elif invulnerable>1.12:
			teen_clip="ride_hurt"
		elif not grounded:
			teen_clip="ride_jump"
			teen_step=clampf((vertical_speed+530.0)/1060.0*5.999,0.0,5.999)
		elif attack_timer>0:
			teen_clip="ride_move_strike" if moving else "ride_strike"
			teen_step=CharacterFrames.action_step(attack_timer,0.30)
		elif moving:
			if stride_sprinting:
				teen_clip="ride_run_calm" if mounted_grip<0.28 else "ride_accel" if mounted_grip<0.72 else "ride_run"
			else:
				teen_clip="ride_walk_tight" if mounted_grip>0.72 else "ride_release" if mounted_grip>0.28 else "ride_walk"
			teen_step=step
		else:
			teen_clip="ride_idle_tight" if mounted_grip>0.72 else "ride_idle_grip" if mounted_grip>0.28 else "ride_idle"
		ChapterTwoMotion.paint(self,teen_clip,teen_step,p,dir,tint,empowered and super_timer>0,run_clock*6.0)
		return
	if chapter_number==2 and not ally and not leader:
		var enemy_clip := "ride_run" if moving else "ride_idle"
		if strike and not bow:
			enemy_clip = "ride_move_strike" if moving else "ride_strike"
			step = CharacterFrames.action_step(strike_left,0.30)
		ChapterTwoMotion.paint_enemy(self,enemy_clip,step,p,dir,bow,strike,tint)
		return
	var actor:="duelist" if leader else "batyr-ride" if ally else "guard-ride"
	var row:=(2 if bow else 0)+int(strike)
	if moving and strike:
		step=CharacterFrames.action_step(strike_left,.30)
		if not ally and not leader and chapter_number!=2:step=3.0+step*.5
	if not moving:
		row=5 if bow else 4
		step=CharacterFrames.action_step(strike_left,.30) if strike else 0.0
		if preparation>=0:
			step=preparation
		elif strike and not ally and not leader and chapter_number!=2:
			step=3.0+step*0.5
	# Chapter II riders share one apparent height in idle, gallop and combat.
	# The enemy sheet has a taller helmet and stance, especially in its idle rows.
	if chapter_number==2 and not ally and not leader:
		factor *= [1.0,0.95,0.90,0.90,0.89,0.84][row]
	if ally and armored and empowered and super_timer>0:
		actor="mounted-saber"
		row=0 if moving else 1
		step=CharacterFrames.action_step(super_timer,SUPER_EFFECT_TIME)
	elif ally and armored and drink_time>0:
		actor="kumys-drink"
		row=3
		step=CharacterFrames.action_step(drink_time,.85)
	CharacterFrames.Cast.paint(self,actor,row,step,p,dir,factor,tint,pitch*dir)

func _distant_troops(width:float) -> void:
	if chapter_number<3:
		return
	if chapter_number==5:
		var front:=_front_enemy()
		var right:float=front.x if not front.is_empty() else hero.x+218
		battle_backdrop.draw(self,clock,hero.x-camera_x,right-camera_x,width,cover_time)
		return
	if chapter_number==4:
		var p:=Vector2(ally_x-camera_x,_floor_at(ally_x)-11)
		var moving:=absf(hero.x-ally_x)>121 or stride_moving
		var clip:="down" if ally_hp<=0 else "strike" if ally_swing>0 else "run" if moving else "idle"
		CastArt.pose(self,p,1,14,clip,1-ally_swing/.32 if ally_swing>0 else 1.0,.85,clock,{"cycle":ally_gait,"gait":"run" if moving else "idle","wear":4-ally_hp})
		battle_backdrop.skirmish(self,clock,camera_x,width)
	var count:=10
	var allies:=CharacterFrames.Cast.sheet("batyr-ride")
	var enemies:=CharacterFrames.Cast.sheet("guard-ride")
	var jumpers:=CharacterFrames.Cast.sheet("mount-weight")
	var cell:=Vector2.ONE*CharacterFrames.Cast.SIZE
	for i in range(count):
		var ally:=i%3==0
		var dir:=1.0 if ally else -1.0
		var distance:=clock*(22+i%4*4)
		var t:=distance*dir-camera_x*(0.22+i%3*0.035)
		var x:=fposmod(i*137.0+t,width+200)-100
		var travel:=fposmod(i*137.0+distance,320.0)
		var leap:=clampf((travel-120)/50.0,0.0,1.0) if chapter_number==4 else 0.0
		var y:=466.0+i%3*10-4.0*leap*(1.0-leap)*(16.0+i%3*4)
		var h:=29.0+i%3*8
		var strike := sin(clock*1.35+i*1.7)>0.55
		var row := int(strike)
		var texture:=allies if ally else enemies
		var frame:=posmod(floori(distance*12.0/(h*.92))+i,12)
		if leap>0 and leap<1:
			frame=clampi(floori(leap*12),0,11)
			if ally:
				texture=jumpers
				row=0
		draw_rect(Rect2(x-6*dir-5,y-3,10,3),Color(0.77,0.65,0.45,0.28))
		draw_set_transform(Vector2(x,y).round(),0,Vector2(dir,1))
		draw_texture_rect_region(texture,Rect2(-h*0.66,-h,h*1.35,h),Rect2(Vector2(frame,row)*cell,cell),Color(0.63,0.58,0.52,0.8))
	draw_set_transform(Vector2.ZERO)

func _army_color() -> Color:
	return [Color.WHITE,Color("b5c5d4"),Color("e6b8b5"),Color("d8c09b"),Color("a9b9b0")][chapter_number-1]

func _fallen_rider(p:Vector2,dir:float,time:float,row:int=3) -> void:
	var fade:=1.0 if row==2 else 1.0-smoothstep(1.9,2.8,time)
	_shadow(p,72)
	var tint:=Color.WHITE if row==2 else _army_color()
	CharacterFrames.Cast.paint(self,"mount-weight",row,minf(time*5.6,5.999),p,dir,1.34 if row==4 else 1.24,Color(tint,fade))
	if time<0.7:
		for i in range(6):
			draw_circle(p+Vector2((i-3)*13*(1+time),-7-sin(time*PI)*i),2+time*5,Color(0.67,0.53,0.34,(1-time/0.7)*0.45))

