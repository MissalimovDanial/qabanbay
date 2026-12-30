extends Node2D
const UI=preload("res://scripts/orda/kit.gd")
@export_range(0,3650) var debug_override_days:=0
enum Motion { WALK, PAUSE, CABINET, TEA, FIRE, WEAPONS }
var state:=Motion.WALK
var step:=0
var time:=0.0
var elapsed:=0.0
var x:=640.0
var travel:=0.0
var actor:Sprite2D
var shadow:TextureRect
var door:TextureRect
var cabinet:Panel
var flame:TextureRect
var days:Label
var menu_root:Control
var moves:Array[Marker2D]
var day_count:=0
var ledger

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	ledger=get_node("/root/BatyrProgress")
	ledger.visit()
	moves=[$Cabinet,$Dastarkhan,$Fire,$Weapons]
	var wall:=UI.art(self,"yurt",0,0,1280,720)
	cabinet=UI.panel(self,42,292,166,224)
	for i in 3:
		UI.bar(cabinet,12,61+i*63,142,6,Color("b97336"))
		for j in 3:UI.icon(cabinet,11,15+j*45,20+i*63)
	door=UI.image(self,UI.crop(wall.texture,Rect2(21,146,83,112)),42,292,166,224)
	flame=UI.image(self,UI.crop(wall.texture,Rect2(440,221,22,36)),880,442,44,72)
	shadow=UI.image(self,UI.crop(preload("res://art/zaisan/details.png"),Rect2(192,64,64,64)),0,455,134,128)
	shadow.modulate=Color("21112691")
	actor=Sprite2D.new()
	add_child(actor)
	actor.scale=Vector2.ONE*2
	actor.offset=Vector2(0,-64)
	menu_root=Control.new()
	menu_root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(menu_root)
	UI.art(menu_root,"crest",320,-2,640,196)
	UI.label(menu_root,"КАБАНБАЙ",404,71,472,52,5,UI.GOLD)
	UI.label(menu_root,"Путь батыра",404,121,472,27,2)
	days=UI.badge(menu_root,1,"",24,30,286)
	UI.badge(menu_root,0,tr("Асыки")+": "+str(ledger.balance),1010,30,246)
	for i in 3:
		var b:=UI.button(menu_root,["ИГРАТЬ","ПРОКАЧКА","НАСТРОЙКИ"][i],94+370*i,602,352,86,[_play,_upgrade,_settings][i],2 if i==0 else 0,3)
		UI.icon(b,i+2,24,21)
		UI.icon(b,11,289,21)
	if ledger.write_error:UI.label(menu_root,"Ошибка сохранения",435,185,410,46,2)
	_refresh_age()
	_process(0)

func _refresh_age()->void:
	day_count=debug_override_days if debug_override_days>0 else ledger.days.size()
	days.text=tr("Дней в игре")+": "+str(day_count)
	actor.texture=load(UI.ART+"age"+str(ledger.age(day_count))+".png")
	actor.hframes=12
	actor.vframes=6

func _process(dt:float)->void:
	time+=dt
	elapsed+=dt
	if time>=30:
		time-=30
		ledger.visit()
		_refresh_age()
	var target:=moves[step].position
	var open:=0.0
	var row:=0
	var frame:=floori(time*6)%12
	if state==Motion.WALK:
		actor.flip_h=target.x<x
		var old:=x
		x=move_toward(x,target.x,dt*122)
		travel+=absf(x-old)
		row=1
		frame=floori(travel/10.0)%12
		if x==target.x:
			elapsed=0
			state=Motion.PAUSE
	elif state==Motion.PAUSE:
		if elapsed>.36:
			state=Motion.CABINET+step
			elapsed=0
	else:
		actor.flip_h=step in [0,1]
		var t:float=clampf(elapsed/[2.8,3.0,3.6,2.6][step],0,1)
		row=2+step
		frame=mini(11,floori(t*12))
		if state==Motion.CABINET:open=smoothstep(.2,.42,t)-smoothstep(.65,.84,t)
		if t>=1:
			state=Motion.WALK
			elapsed=0
			step=(step+1)%4
	cabinet.visible=open>0
	door.visible=open>0
	door.size.x=roundf(166-145*open)
	flame.size.y=72+roundf(3*sin(time*12)+4*sin(time*19))
	flame.position.y=514-flame.size.y
	actor.frame=row*12+frame
	actor.position=Vector2(roundf(x),target.y)
	shadow.position=actor.position-Vector2(67,126)

func _play()->void:
	ledger.mode=0
	get_tree().change_scene_to_file("res://scenes/modes.tscn")

func _upgrade()->void:
	get_tree().change_scene_to_file("res://scenes/armory.tscn")

func _settings()->void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_accept"):_play()
