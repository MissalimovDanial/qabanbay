extends RefCounted
## Local, deterministic weather for a side-view pixel world. No project settings.

var wind_strength := 0.25
var rain_strength := 0.0
var dust_strength := 0.0
var cloud_strength := 0.0
var light := Color.WHITE
const FRONT:=preload("res://art/animation/steppe-horizons.png")
var _drift:=0.0
var _rain_drift:=0.0
var _dust_drift:=0.0
var _battle:=false
var _burst_time:=0.0
var _cycle:=0.0

func tick(delta: float, time: float, chapter: int, hero_x: float, arena_start: float) -> void:
	# Integrate travel instead of multiplying the entire scene age by changing wind.
	_cycle=fposmod(time+float(chapter-1)*1.35,38.0)
	var before_duel:=chapter==3 and hero_x>arena_start-1400
	var front:=chapter==5 and hero_x>arena_start-3500
	var dramatic:=front or before_duel
	if dramatic and not _battle: _burst_time=1.3
	_battle=dramatic
	_burst_time=maxf(0,_burst_time-delta)
	var clouds:=smoothstep(6,13,_cycle)*(1.0-smoothstep(25,35,_cycle))
	var rain:=smoothstep(12,15,_cycle)*(1.0-smoothstep(22,28,_cycle))
	var gust:=smoothstep(4,7,_cycle)*(1.0-smoothstep(19,26,_cycle))
	if chapter==1:
		rain*=.36
		clouds*=.55
	if dramatic:
		clouds=1
		gust=1
		rain=0.0 if front else .64
	var speed:=3.6 if _burst_time>0 else .72
	wind_strength=move_toward(wind_strength,clampf(.20+gust*.76+sin(time*2.4)*.07,0,1),delta*speed*1.6)
	cloud_strength=move_toward(cloud_strength,clouds,delta*speed)
	rain_strength=move_toward(rain_strength,rain,delta*speed)
	dust_strength=move_toward(dust_strength,1.0 if front else gust*(1-rain)*.36,delta*speed)
	_drift+=delta*(7+wind_strength*26)
	_rain_drift+=delta*(44+wind_strength*146)
	_dust_drift+=delta*(28+wind_strength*141)
	var tint:=Color("dac4af") if front else Color("acc9e5")
	light=Color.WHITE.lerp(tint,cloud_strength)

func draw_sky(canvas:CanvasItem,camera:float,_time:float,width:float)->void:
	var daylight:=1.0-smoothstep(.05,.80,cloud_strength)
	if daylight>.01:
		var sun:=Vector2(roundf(900-camera*.012),144)
		for r in [57,43,34,27,22]:
			var alpha:float=daylight*(.08 if r>34 else .21 if r>27 else .85)
			for y in range(-r,r,3):
				var dx:=3*floori(sqrt(float(r*r-y*y))/3.0)
				canvas.draw_rect(Rect2(sun+Vector2(-dx,y),Vector2(dx*2,3)),Color(1,.92,.62,alpha))
	if wind_strength>.53:
		for i in range(13):
			var at:=Vector2(fposmod(127*i+_drift*5-camera*.16,width+75)-60,245+i%5*47+sin(i+_time*3)*7).round()
			var wind:=Color(.94,.93,.71,.36*(wind_strength-.5))
			canvas.draw_rect(Rect2(at,Vector2(24+i%3*12,2)),wind)
			canvas.draw_rect(Rect2(at-Vector2(10,3),Vector2(13,2)),wind)
	if cloud_strength<.01:return
	var band:=float(FRONT.get_height())/3.0
	var total:=float(FRONT.get_width())
	var span:=minf(total*.79,band*1280/552)
	var x:=roundf((total-span)*(.5+.49*sin((_drift-camera*.08)*.002)))
	var y:=band*3.0-span*552.0/1280.0
	# Use the painted storm bank, with a broken lower edge above the mountains.
	var w:=maxf(width,1280.0)
	var h:=floorf(48.0+cloud_strength*38.0)
	var src_scale:=span/w
	var ink:=Color(.75,.84,.98,cloud_strength*.95)
	canvas.draw_texture_rect_region(FRONT,Rect2(0,0,w,h),Rect2(x,y,span,h*src_scale),ink)
	for j in range(44):
		var dy:=h+4*j
		var alpha:=ink.a*(1.0-smoothstep(0,44,j))
		canvas.draw_texture_rect_region(FRONT,Rect2(0,dy,w,4),Rect2(x,y+dy*src_scale,span,4*src_scale),Color(ink,alpha))

func draw_precipitation(canvas: CanvasItem, camera: float, time: float, width: float) -> void:
	if rain_strength>.42 and _cycle>=16 and _cycle<16.21:
		var x0:=roundf(872-camera*.015)
		for drop in range(22):
			var bolt_x:=x0+roundf(sin(drop*.52)*21-drop*2)
			canvas.draw_rect(Rect2(bolt_x,110+drop*7,10,8),Color(.82,.91,1,.76))
	if rain_strength > 0.02:
		for i in range(221):
			var x:=roundf(fposmod(float(i*97)+_rain_drift-camera*.12,width+20)-10)
			var floor_y:float=canvas.call("_floor_at",x+camera)
			var y:=roundf(fposmod(float(i*173)+time*(413.0+float(i%3)*34),760.0))
			if y>floor_y:continue
			var ink:=Color(.79,.91,1.0,rain_strength*(.36+.10*(i%3)))
			for j in range(3):
				canvas.draw_rect(Rect2(x+j,y+3*j,1+(i%2),3),ink)
			if y>floor_y-22:
				canvas.draw_rect(Rect2(x-3,roundf(floor_y)-1,8,2),ink)
				canvas.draw_rect(Rect2(x-5,roundf(floor_y)-4,2,2),ink)
				canvas.draw_rect(Rect2(x+6,roundf(floor_y)-5,2,2),ink)
	if dust_strength > 0.02:
		for i in range(75):
			var x := roundf(fposmod(float(i * 113 % 1280) + _dust_drift - camera * 0.12, width + 55.0) - 25.0)
			var y := 386.0 + float(i * 43 % 162)
			var alpha := (0.21 + float(i % 4) * 0.05) * dust_strength
			canvas.draw_rect(Rect2(x,y,5.0 + float(i % 3) * 5.0,2.0),Color(0.70,0.55,0.33,alpha))
