extends RefCounted
const UI=preload("res://scripts/orda/kit.gd")
var armor:AtlasTexture
var spear:AtlasTexture
var custom_armor:bool
var custom_spear:bool
var torso:Sprite2D
var weapon:Sprite2D
var damage:int
var vitality:int

func _init(p)->void:
	damage=p.ranks[1]
	vitality=p.ranks[0]
	custom_armor=vitality>0 or p.styles[0]!=0
	custom_spear=damage>0 or p.styles[1]!=0
	armor=UI.crop(preload("res://art/orda/armor.png"),Rect2(vitality*26,p.styles[0]*28,26,28))
	spear=UI.crop(preload("res://art/orda/spears.png"),Rect2(damage*90,p.styles[1]*18,90,18))

func attach(actor:Sprite2D)->void:
	torso=Sprite2D.new()
	torso.texture=armor
	actor.add_child(torso)
	weapon=Sprite2D.new()
	weapon.texture=spear
	weapon.offset=Vector2(15,0)
	actor.add_child(weapon)
	sync(actor)

func sync(actor:Sprite2D)->void:
	# Same local shoulder, elbow and thrust keys as the baked hero pages.
	var row:=actor.frame/12
	var i:=actor.frame%12
	var t:=i/11.0
	var cycle:=sin(i*TAU/12)
	var swing:=sin(PI*t)
	var dir:float=-1.0 if actor.flip_h else 1.0
	var strike:=row>=4 and row<=6
	var thrust:=-.28*smoothstep(0,.24,t)+1.28*smoothstep(.24,.52,t)-smoothstep(.68,1,t) if strike else 0.0
	var shock:=swing if row==7 else 0.0
	var lean:=roundf(thrust*6-shock*4)+(2 if row==2 else 0)
	var rise:=roundf(-absf(cycle)*(3 if row==2 else 1)) if row in [1,2] else roundf(.73*cycle) if row==0 else roundf(5*swing if row==14 else 2*shock)
	torso.visible=custom_armor and row not in [8,9,10,12]
	torso.position=Vector2(lean*dir,-37+rise)
	torso.flip_h=dir<0
	weapon.visible=custom_spear and strike
	if not weapon.visible:return
	var angle:float=[.06,lerpf(.45,-.32,smoothstep(.22,.64,t)),lerpf(-.72,.21,smoothstep(.21,.56,t))][row-4]
	weapon.position=Vector2((lean+6+thrust*15)*dir,-36+thrust*[-1,-9,4][row-4]).round()
	weapon.rotation=angle*dir
	weapon.scale=Vector2(.74*dir,.8)
