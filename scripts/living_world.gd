extends RefCounted
## Small, non-colliding background life. All positions are world positions;
## the authored terrain, camera and collision layout remain the source of truth.

const EAGLE: Texture2D = preload("res://art/animation/eagle-v2.png")
const AUL: Texture2D = preload("res://art/animation/chapter2/aul-distant.png")
const HOME_YURT: Texture2D = preload("res://art/props-baked/yurt.res")
const CELL_X := [0.0, 444.0, 887.0, 1331.0, 1774.0]
const CELL_Y := [0.0, 444.0, 887.0]
var _villagers: Texture2D
var _animals: Texture2D
var _horses: Texture2D
var _bird_flights: Dictionary = {}
var wind_strength := 0.25
var _aul_markers: Array[Dictionary] = []
var _npc_states: Dictionary = {}

var _last_sound_tick := -1
var _last_time:=0.0
var _ball:=Vector2.ZERO
const Actors=preload("res://scripts/steppe_cast.gd")

func configure_markers(root: Node, chapter: int) -> void:
	_aul_markers.clear()
	_npc_states.clear()
	if root == null or chapter > 2:
		return
	var index := 0
	for marker in root.get_children():
		if marker is not Marker2D:
			continue
		var id:=str(marker.name)
		_aul_markers.append({"id":id,"at":marker.position,"index":index})
		_npc_states[id]={"state":"idle","next":1.4+.4*index,"turn":0,"x":marker.position.x,"home":marker.position.x,"target":marker.position.x,"speed":0.0,"stride":0.0,"face":1.0}
		index+=1

func _step_npcs(time:float)->void:
	var dt:=clampf(time-_last_time,0,.08)
	_last_time=time
	for spec in _aul_markers:
		var id:String=spec.id
		var s:Dictionary=_npc_states[id]
		if id.begins_with("Child"):continue
		var mate:String={"Herder":"Visitor","Visitor":"Herder","Cook":"Keeper","Keeper":"Cook"}.get(id,"")
		if _npc_states.has(mate) and fposmod(time,13)<3.0:
			s.state="talk"
			s.face=1.0 if _npc_states[mate].x>s.x else -1.0
			s.next=time+.15
			s.speed=0.0
			continue
		if time>=s.next:
			s.turn+=1
			if s.state=="walk":
				s.state="idle"
				s.next=time+1.1+fposmod(spec.index*1.43+s.turn,2.2)
			else:
				s.state="walk"
				var radius:=36.0 if id in ["Keeper","Cook","Visitor","Herder"] else 54.0
				s.target=s.home+roundf(sin(s.turn*1.81+spec.index*1.32)*radius)
				s.next=time+3.7
		var dx:float=s.target-s.x
		var goal:float=signf(dx)*minf(42,absf(dx)*4) if s.state=="walk" else 0.0
		s.speed=move_toward(s.speed,goal,dt*144)
		s.x+=s.speed*dt
		s.stride+=absf(s.speed)*dt/64.0
		if absf(s.speed)>1:s.face=signf(s.speed)
		elif s.state=="walk" and absf(dx)<2:s.next=time
	if not _npc_states.has("ChildLeft") or not _npc_states.has("ChildRight"):return
	var toss:=floori(time/2.7)
	var u:=fposmod(time,2.7)
	var flight:=smoothstep(.76,1.98,u)
	var travel:=flight if toss%2==0 else 1.0-flight
	for i in range(2):
		var kid:Dictionary=_npc_states["ChildLeft" if i==0 else "ChildRight"]
		var old:float=kid.x
		var midway:=smoothstep(.03,.70,u)
		kid.face=1.0-i*2.0
		kid.x=kid.home+lerpf(sin((toss-1)*2.2+i),sin(toss*2.2+i),midway)*19
		kid.stride+=absf(kid.x-old)/48.0
		kid.state="run" if u<.68 else "throw" if i==toss%2 and u<1.3 else "catch" if i!=toss%2 and u>1.57 else "idle"
	var x:=lerpf(_npc_states.ChildLeft.x+17,_npc_states.ChildRight.x-17,travel)
	_ball=Vector2(x,513-4*56*flight*(1.0-flight))

func tick(time: float, hero_x: float, chapter: int, sound: Node) -> void:
	_step_npcs(time)
	var beat := floori(time / 2.7)
	if beat == _last_sound_tick or not is_instance_valid(sound):
		return
	_last_sound_tick = beat
	sound.play_spatial("wind", 420.0)
	if chapter == 1 and hero_x < 1150.0:
		if beat % 5 == 1:
			sound.play_spatial("horse", absf(hero_x - 730.0))
		elif beat % 4 == 2:
			sound.play_spatial("bird", absf(hero_x - 460.0))
		elif beat % 4 == 0:
			sound.play_spatial("fire", absf(hero_x - 390.0))
	elif beat % 4 == 0:
		sound.play_spatial("bird", 350.0 + absf(sin(float(beat) * 2.13)) * 500.0)
	elif beat % 9 == 3 and chapter <= 3:
		sound.play_spatial("horse", 630.0)
	elif beat % 7 == 2 and chapter <= 3:
		sound.play_spatial("water", 620.0)

func draw_sky(canvas: Node2D, camera: float, time: float, chapter: int, width: float) -> void:
	# The bird travels slowly across the already painted sky. Wing exposures come
	# from the project's existing eagle sheet, with one source scale for every pose.
	if chapter <= 4:
		var span := 2350.0
		var x := fposmod(time * 37.0 + 640.0 + chapter * 317.0, span) - 400.0
		var y := 145.0 + sin(time * 0.62 + chapter) * 20.0
		if x > -125.0 and x < width + 125.0:
			var frame := posmod(floori(time * 5.2 + chapter * 3.0), 8)
			var region := Rect2(float(frame % 4) * 384.0, float(floori(float(frame) / 4.0)) * 512.0, 384.0, 512.0)
			canvas.draw_texture_rect_region(EAGLE, Rect2(roundf(x), roundf(y), 57, 76), region, Color(0.75, 0.78, 0.72, 0.78))

func draw_landscape(canvas: Node2D, camera: float, time: float, chapter: int, hero_x: float, width: float) -> void:
	if chapter == 1:
		# Ripples stay on the lake in the parallax image, never on the walking surface.
		for i in range(8):
			var water_x := fposmod(float(i) * 219.0 - camera * 0.13, width + 190.0) - 95.0
			var water_y := 371.0 + float(i % 3) * 19.0
			var spread := fposmod(time * (4.0 + float(i % 3)) + float(i) * 7.0, 34.0)
			var alpha := 0.19 * (1.0 - spread / 34.0)
			canvas.draw_line(Vector2(water_x - spread, water_y), Vector2(water_x + spread, water_y), Color(0.93, 0.97, 0.91, alpha), 1.0)
	# A few soft cloud shadows, offset at their own parallax speed.
	for i in range(3):
		var shadow_x := fposmod(float(i) * 640.0 + time * 11.0 - camera * 0.14, width + 420.0) - 210.0
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(shadow_x, 510), Vector2(shadow_x + 145, 510), Vector2(shadow_x + 215, 539), Vector2(shadow_x + 42, 539)]), Color(0.13, 0.23, 0.19, 0.045))

func draw_life(canvas: Node2D, camera: float, time: float, chapter: int, hero_x: float, width: float) -> void:
	# The gust crosses successive patches instead of moving the whole field at once.
	for i in range(17):
		var grass_world := floorf(camera / 95.0) * 95.0 + float(i) * 95.0
		var grass_x := grass_world - camera
		var gust := sin(time * (1.4 + wind_strength) - grass_world * 0.007)
		var tip := Vector2(roundf(grass_x + gust * (2.0 + wind_strength * 5.0)), 511.0)
		var grass_dark := Color(0.33, 0.47, 0.27, 0.46) if chapter <= 3 else Color(0.47, 0.38, 0.24, 0.38)
		var grass_light := Color(0.51, 0.60, 0.30, 0.37) if chapter <= 3 else Color(0.68, 0.55, 0.33, 0.28)
		canvas.draw_line(Vector2(roundf(grass_x), 523.0), tip, grass_dark, 1.0)
		canvas.draw_line(Vector2(roundf(grass_x + 5.0), 523.0), tip + Vector2(6.0, 3.0), grass_light, 1.0)
	if chapter >= 4:
		# Distant wind-borne dust distinguishes the battle plain from the riverside.
		for i in range(3):
			var dust_x := fposmod(float(i) * 510.0 + time * 13.0 - camera * 0.24, width + 180.0) - 90.0
			var dust_y := 442.0 + float(i % 2) * 17.0
			canvas.draw_rect(Rect2(roundf(dust_x), dust_y, 58.0, 4.0), Color(0.76, 0.64, 0.43, 0.08))
			canvas.draw_rect(Rect2(roundf(dust_x + 13.0), dust_y - 5.0, 33.0, 3.0), Color(0.80, 0.69, 0.49, 0.06))
	if chapter == 1 and camera < 2000.0:
		_draw_home_aul(canvas, camera, time, hero_x)
	elif chapter == 2 and absf(hero_x-8936.0)<1400.0:
		_draw_road_aul(canvas,camera,time,hero_x)
	else:
		_draw_steppe(canvas, camera, time, chapter, width, hero_x)

func _draw_home_aul(canvas: Node2D, camera: float, time: float, hero_x: float) -> void:
	_village(canvas,camera,time,.76)
	_horse(canvas,Vector2(1850-camera,550),time,.79,true)
	_dog(canvas,Vector2(670-camera,550),time)
	_sheep(canvas,Vector2(1570-camera,550),time)
	_butterflies(canvas,camera,time,340,1160)

func _draw_road_aul(canvas:Node2D,camera:float,time:float,_hero_x:float)->void:
	_village(canvas,camera,time,.88)
	_horse(canvas,Vector2(8310-camera,550),time+2.3,.88,true)

func _village(canvas:Node2D,camera:float,time:float,scale:float)->void:
	for spec in _aul_markers:
		var role:String=spec.id
		var s:Dictionary=_npc_states[role]
		var x:float=roundf(s.x-camera)
		if x< -80 or x>1380:continue
		var kid:=role.begins_with("Child")
		var actor:int={"ChildLeft":8,"ChildRight":9,"Visitor":11,"Herder":10,"Keeper":6,"HorseKeeper":10,"Cook":7,"TeaGuest":11}.get(role,6)
		var action:String=s.state
		if action=="walk" and absf(s.speed)<1:action="idle"
		Actors.pose(canvas,Vector2(x,550),s.face,actor,action,s.stride,.46 if kid else scale,time,{"civilian":true})
	if _ball.y>0:
		var p:=(_ball-Vector2(camera,0)).round()
		canvas.draw_rect(Rect2(p-Vector2(6,5),Vector2(12,10)),Color("4a261e"))
		canvas.draw_rect(Rect2(p-Vector2(4,6),Vector2(8,12)),Color("eb9a4c"))
		canvas.draw_rect(Rect2(p-Vector2(2,6),Vector2(3,12)),Color("b83f2c"))
		canvas.draw_rect(Rect2(p-Vector2(3,4),Vector2(4,3)),Color("ffeda1"))

func _draw_steppe(canvas:Node2D,camera:float,time:float,chapter:int,width:float,hero_x:float)->void:
	if chapter>=4:return
	var first := maxi(0, floori(camera / 1700.0) - 1)
	var last := floori((camera + width) / 1700.0) + 1
	for sector in range(first, last + 1):
		var base := float(sector) * 1700.0
		var horse_x := base + 780.0
		_horse(canvas,Vector2(horse_x-camera,535),time+sector*2.3,.70,true)
		var hare_x := base + 360.0
		var distance := absf(hero_x - hare_x)
		if chapter <= 3 and distance < 730.0:
			_hare(canvas, Vector2(hare_x - camera, 532.0), time + sector, distance)
		if chapter <= 3 and distance < 470.0 and not _bird_flights.has(sector):
			_bird_flights[sector] = time
		if chapter <= 3 and _bird_flights.has(sector):
			var flight_age: float = time - float(_bird_flights[sector])
			if flight_age <= 3.2:
				var rise := clampf(flight_age / 3.2, 0.0, 1.0)
				for bird in range(2):
					var bird_x := hare_x - camera + 67.0 + bird * 19.0 + rise * (104.0 + bird * 26.0)
					var bird_y := 510.0 - rise * (96.0 + bird * 17.0)
					var flap := sin(time * 14.0 + bird * 1.7) * 3.0
					canvas.draw_line(Vector2(bird_x - 5.0, bird_y + flap), Vector2(bird_x, bird_y), Color("5b5748", 0.70), 1.0)
					canvas.draw_line(Vector2(bird_x, bird_y), Vector2(bird_x + 5.0, bird_y + flap), Color("5b5748", 0.70), 1.0)
		if chapter <= 3:
			_butterflies(canvas, camera, time + sector * 2.9, base + 580.0, base + 1080.0)

func _horse(canvas: Node2D, foot: Vector2, time: float, factor: float, roaming: bool) -> void:
	if foot.x < -340.0 or foot.x > 1480.0:
		return
	if _horses == null:
		_horses = load("res://art/animation/steppe-horse-life-v1.png")
	var period := 8.3 + factor * 3.1
	var local := fposmod(time, period)
	var walking := roaming and local > 5.6 and local < 7.6
	var cycle := floori(time / period)
	var direction := 1.0 if not roaming or cycle % 2 == 0 else -1.0
	var stride := 156.0 * factor if roaming else 0.0
	var walk_progress := smoothstep(5.6, 7.6, local) if roaming else 0.0
	var travel := stride * (walk_progress if direction > 0.0 else 1.0 - walk_progress)
	var column := 1 if walking else 2 if local < 3.4 else 0 if local > 4.2 else 2
	var row := posmod(floori(local * 3.4), 2) if walking else 1 if local > 3.4 and local <= 4.2 else 1 if local > 4.2 and fposmod(local, 2.8) < 0.5 else 0
	var width := 300.0 * factor
	var height := 170.0 * factor
	var source := Rect2(20.0 + float(column) * 724.0, 20.0 + float(row) * 362.0, 704.0, 310.0)
	canvas.draw_set_transform((foot + Vector2(travel, 0.0)).round(), 0.0, Vector2(direction, 1.0))
	canvas.draw_texture_rect_region(_horses, Rect2(-width * 0.5, -height, width, height), source, Color("ece2cc"))
	canvas.draw_set_transform(Vector2.ZERO)

func _villager(canvas: Node2D, foot: Vector2, column: int, time: float, period: float, offset: float, height: float, facing: float) -> void:
	if foot.x < -65.0 or foot.x > 1340.0:
		return
	var action := fposmod(time + offset, period) > period * 0.64
	var row := 1 if action else 0
	var source := Rect2(CELL_X[column], CELL_Y[row], CELL_X[column+1]-CELL_X[column], CELL_Y[row+1]-CELL_Y[row])
	# The atlas cells contain wide transparent side margins. Keep the body
	# proportionate to its height instead of squeezing those margins into a
	# narrow target rectangle.
	var width := height * 1.18
	canvas.draw_set_transform(foot.round(), 0.0, Vector2(facing, 1.0))
	canvas.draw_texture_rect_region(_villagers, Rect2(-width * 0.5, -height, width, height), source, Color(0.85, 0.90, 0.79, 0.92))
	canvas.draw_set_transform(Vector2.ZERO)

func _sheep(canvas: Node2D, foot: Vector2, time: float) -> void:
	var walking := fposmod(time, 7.3) > 5.5
	_animal(canvas, 0, 1 if walking else 0, foot + Vector2(sin(time * 0.41) * 4.0, 0), Vector2(43, 42))

func _dog(canvas: Node2D, foot: Vector2, time: float) -> void:
	_animal(canvas, 1, 1 if fposmod(time, 8.2) > 6.5 else 0, foot, Vector2(47, 47))

func _hare(canvas: Node2D, foot: Vector2, time: float, distance: float) -> void:
	var flee := clampf((340.0 - distance) / 340.0, 0.0, 1.0)
	var p := foot + Vector2(flee * 75.0, -absf(sin(time * 7.0)) * flee * 9.0)
	_animal(canvas, 2, 1 if flee > 0.15 else 0, p, Vector2(40, 36))

func _butterflies(canvas: Node2D, camera: float, time: float, from_x: float, to_x: float) -> void:
	for i in range(3):
		var world_x := lerpf(from_x, to_x, (float(i) + 0.5) / 3.0)
		var x := world_x - camera + sin(time * (0.8 + i * 0.13)) * 13.0
		if x < -10.0 or x > 1290.0:
			continue
		var y := 486.0 + sin(time * 1.7 + i * 2.0) * 12.0
		_animal(canvas, 3, 0 if sin(time * 9.0 + i) > 0.0 else 1, Vector2(x, y), Vector2(18, 18))

func _animal(canvas: Node2D, column: int, row: int, foot: Vector2, size: Vector2) -> void:
	if foot.x < -65.0 or foot.x > 1340.0:
		return
	if _animals == null:
		_animals = load("res://art/animation/steppe-animals-v1.png")
	var source := Rect2(CELL_X[column], CELL_Y[row], CELL_X[column+1]-CELL_X[column], CELL_Y[row+1]-CELL_Y[row])
	var target := Rect2(foot.round() - Vector2(size.x * 0.5, size.y), size)
	canvas.draw_texture_rect_region(_animals, target, source, Color(0.85, 0.90, 0.78, 0.88))
