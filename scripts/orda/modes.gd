extends Node2D
const UI=preload("res://scripts/orda/kit.gd")
const HEAD:=["Қабанбай","Бесконечный уровень","Испытания"]
const SUB:=["Путь батыра","Оборона","Три ступени"]
const TITLES:=["Испытание I","Испытание II","Испытание III"]
const TIERS:=["Лёгкое","Среднее","Сложное"]
const RULES:=["Две короткие волны","Три быстрых отряда","Четыре волны элиты"]
var ledger
var tier:=false
var index:=0
var carousel:Control
var start:Button
var info:Label
var drag_id:=-99
var pressed_at:Vector2
var slide:Tween
var heading:Label

func _ready()->void:
	ledger=get_node("/root/BatyrProgress")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	UI.title(self,"Режимы игры",back)
	heading=get_child(2).get_child(2)
	UI.wallet(self,ledger.balance)
	var clip:=Control.new()
	clip.position=Vector2(136,118)
	clip.size=Vector2(1008,458)
	clip.clip_contents=true
	add_child(clip)
	carousel=Control.new()
	clip.add_child(carousel)
	for i in 2:
		var b:=UI.button(self,"",66+i*1084,294,64,90,step.bind(2*i-1))
		UI.icon(b,7+i,10,23)
	start=UI.button(self,"",401,610,478,76,launch,2,3)
	info=UI.label(self,"",158,568,964,34,2,UI.GOLD)
	show_page(false)

func show_page(trials:bool)->void:
	tier=trials
	index=ledger.trial-1 if tier else ledger.mode
	if index<0:index=0
	heading.text=tr("Испытания" if trials else "Режимы игры")
	render()

func render()->void:
	for child in carousel.get_children():child.free()
	for offset in range(-2,3):
		var id:=posmod(index+offset,3)
		var main:=offset==0
		var tile:=UI.panel(carousel,344+offset*338,10,320,424,2 if main else 0)
		UI.art(tile,"banner"+str(id),14,14,292,314)
		var band:=UI.panel(tile,20,286,280,48,3 if tier else 1)
		UI.label(band,tr(TIERS[id] if tier else SUB[id]),6,0,268,48,2,UI.GOLD)
		UI.label(tile,tr(TITLES[id] if tier else HEAD[id]),12,334,296,46,2 if id==1 and not tier else 3)
		var name_key:String="За победу" if tier else ["За главу","За волну","За победу"][id]
		var count:int=ledger.TRIAL if tier else [ledger.STORY,ledger.WAVE,ledger.TRIAL][id]
		UI.icon(tile,0,31,369)
		UI.label(tile,tr(name_key)+" +"+str(count),71,370,225,40,2,UI.MINT)
		if not main:
			tile.modulate=Color("bdafaa")
			tile.scale=Vector2(.92,.92)
			tile.position+=Vector2(13,16)
	start.text=tr("В бой" if tier else ["Открыть карту","В бой","Выбрать испытание"][index])
	if tier:
		info.text=tr(RULES[index])+"   /   "+tr("Побед")+" "+str(ledger.victories.get("trial"+str(index+1),0))
	else:
		info.text=[tr("Пять глав"),tr("Рекорд")+" "+str(ledger.record),tr("Три ступени")][index]

func step(dir:int)->void:
	if slide and slide.is_running():slide.kill()
	var from:=clampf(carousel.position.x+338*dir,-338,338)
	index=posmod(index+dir,3)
	if not tier:ledger.mode=index
	render()
	carousel.position.x=from
	slide=create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slide.tween_method(func(x:float):carousel.position.x=roundf(x),from,0.0,.23)

func _input(e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT,KEY_A:step(-1)
			KEY_RIGHT,KEY_D:step(1)
			KEY_ESCAPE:back()
			KEY_ENTER,KEY_SPACE:launch()
		return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
		var id:int=e.index if e is InputEventScreenTouch else -1
		if e.pressed and drag_id==-99 and Rect2(136,118,1008,450).has_point(e.position):
			drag_id=id
			pressed_at=e.position
			get_viewport().set_input_as_handled()
		elif not e.pressed and drag_id==id:
			drag_id=-99
			get_viewport().set_input_as_handled()
			var dx:float=e.position.x-pressed_at.x
			if absf(dx)>52:step(-signi(roundi(dx)))
			elif pressed_at.distance_to(e.position)<18:
				if pressed_at.x<474:step(-1)
				elif pressed_at.x>806:step(1)
				else:launch()
			carousel.position.x=0 if absf(dx)<=52 else carousel.position.x
	elif (e is InputEventScreenDrag and e.index==drag_id) or (e is InputEventMouseMotion and drag_id==-1):
		carousel.position.x=roundf(clampf(e.position.x-pressed_at.x,-338,338))

func launch()->void:
	if not tier:
		ledger.mode=index
		if index==0:
			get_tree().change_scene_to_file("res://scenes/campaign_map.tscn")
			return
		if index==2:
			show_page(true)
			return
	ledger.trial=index+1 if tier else 0
	get_tree().change_scene_to_file("res://scenes/arena.tscn")

func back()->void:
	if tier:show_page(false)
	else:get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
