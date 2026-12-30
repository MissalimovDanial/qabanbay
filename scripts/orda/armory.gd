extends Node2D
const UI=preload("res://scripts/orda/kit.gd")
const Gear=preload("res://scripts/orda/gear.gd")
const STYLES:=["Бирюза","Красный","Чёрный","Белый","Золотой узор"]
var purse:Label
var ledger
var figure:TextureRect
var plate:TextureRect
var lance:Sprite2D
var boxes:Array[Panel]=[]
var message:Label
var pulse:=0.0

func _ready()->void:
	ledger=get_node("/root/BatyrProgress")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	UI.title(self,"ПРОКАЧКА",back)
	purse=UI.wallet(self,ledger.balance)
	var stand:=UI.panel(self,104,136,408,518,0)
	UI.panel(stand,16,16,376,486,1)
	for x in [25,339]:
		for y in [24,447]:UI.icon(stand,11,x,y)
	UI.bar(stand,64,474,280,6,UI.GOLD)
	UI.bar(stand,78,480,252,4,Color("83502b"))
	figure=UI.art(stand,"portrait",100,26,144,448)
	plate=UI.image(stand,null,128,129,104,112)
	lance=Sprite2D.new()
	lance.rotation=-PI/2
	lance.position=Vector2(276,248)
	lance.scale=Vector2(5,4)
	stand.add_child(lance)
	for i in 2:boxes.append(UI.panel(self,538,136+i*264,634,254,0))
	message=UI.label(self,"",145,656,990,40,2,UI.MINT)
	refresh()

func refresh()->void:
	var gear:=Gear.new(ledger)
	purse.text=tr("Асыки")+": "+str(ledger.balance)
	plate.texture=gear.armor
	plate.visible=gear.custom_armor
	lance.texture=gear.spear
	for i in 2:
		var b:=boxes[i]
		for child in b.get_children():child.free()
		var rank:int=ledger.ranks[i]
		var style:int=ledger.styles[i]
		UI.icon(b,3 if i==0 else 9,19,16)
		UI.label(b,["Доспехи","Копьё"][i],76,14,212,46,3,UI.GOLD,true)
		for k in 5:
			UI.bar(b,316+k*54,26,47,18,UI.DARK)
			UI.bar(b,319+k*54,29,41,12,UI.GOLD if k<rank else Color("765044"))
			if k<rank:UI.bar(b,319+k*54,29,41,3,UI.CREAM)
		var stat:=tr("Здоровье")+" "+str(7+rank) if i==0 else tr("Урон")+" "+str(1+rank)+"    "+tr("Пробитие")+" "+str(rank*20)+"%"
		UI.label(b,stat,36,60,565,32,2,UI.MINT,true)
		for j in 5:
			var pick:=UI.button(b,"",30+j*116,101,108,56,choose.bind(i,j),2 if j==style else 1)
			var icon:=UI.crop(preload("res://art/orda/armor.png"),Rect2((maxi(rank,1))*26,j*28,26,28)) if i==0 else UI.crop(preload("res://art/orda/spears.png"),Rect2(maxi(rank,1)*90,j*18,90,18))
			if i==0:UI.image(pick,icon,28,0,52,56)
			else:UI.image(pick,icon,9,19,90,18)
			if j==style:UI.bar(pick,19,51,70,4,UI.MINT)
		UI.label(b,STYLES[style],30,175,220,54,2,UI.CREAM,true)
		var caption:=tr("Максимум") if rank==5 else tr("Улучшить")+"   "+str(ledger.cost(i))
		var buy:=UI.button(b,caption,260,171,339,62,purchase.bind(i),2)
		buy.disabled=rank==5
		if rank<5:UI.icon(buy,0,16,9)

func choose(part:int,style:int)->void:
	message.text=tr("Экипировано" if ledger.equip(part,style) else "Ошибка сохранения")
	refresh.call_deferred()

func purchase(part:int)->void:
	if ledger.buy(part):
		message.text=tr("Улучшение куплено")
		refresh.call_deferred()
	else:message.text=tr("Ошибка сохранения" if ledger.write_error else "Не хватает асыков")

func _process(dt:float)->void:
	pulse+=dt*2.5
	var y:=roundf(2*sin(pulse))
	figure.position.y=26-y
	figure.size.y=448+y
	plate.position.y=129-y

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel"):back()

func back()->void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
