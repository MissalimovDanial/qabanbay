extends RefCounted

const F=preload("res://scripts/ui/steppe_style.gd")
const CREAM:=Color("fff1c5")
const GOLD:=Color("ffcc70")
const MINT:=Color("85efce")
const DARK:=Color("1b111d")
const ART:="res://art/orda/"

static func crop(page:Texture2D,r:Rect2)->AtlasTexture:
	var a:=AtlasTexture.new()
	a.atlas=page
	a.region=r
	a.filter_clip=true
	return a

static func image(parent:Node,page:Texture2D,x:int,y:int,w:int,h:int)->TextureRect:
	var n:=TextureRect.new()
	n.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	n.texture=page
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	parent.add_child(n)
	return n

static func art(parent:Node,key:String,x:int,y:int,w:int,h:int)->TextureRect:
	return image(parent,load(ART+key+".png"),x,y,w,h)

static func icon(parent:Node,id:int,x:int,y:int,k:=2)->TextureRect:
	return image(parent,crop(preload("res://art/orda/icons.png"),Rect2(id*22,0,22,22)),x,y,k*22,k*22)

static func bar(parent:Node,x:int,y:int,w:int,h:int,c:Color)->ColorRect:
	var n:=ColorRect.new()
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	n.color=c
	parent.add_child(n)
	return n

static func frame(kind:int)->StyleBoxTexture:
	var b:=StyleBoxTexture.new()
	b.texture=load(ART+"wood"+str(kind)+".png")
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		b.set_texture_margin(side,14)
		b.set_content_margin(side,0)
	b.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	b.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return b

static func panel(parent:Node,x:int,y:int,w:int,h:int,kind:=0)->Panel:
	var n:=Panel.new()
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	n.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	n.add_theme_stylebox_override("panel",frame(kind))
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	return n

static func label(parent:Node,s:String,x:int,y:int,w:int,h:int,k:=2,c:=CREAM,left:=false)->Label:
	var n:=Label.new()
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	n.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_color_override("font_color",c)
	n.add_theme_color_override("font_shadow_color",DARK)
	n.add_theme_constant_override("shadow_offset_y",k)
	n.add_theme_constant_override("shadow_offset_x",0)
	n.text=s
	F.type(n,k)
	parent.add_child(n)
	return n

static func skin(b:Button,kind:int,k:int=2)->void:
	F.type(b,k)
	for state in ["normal","hover","pressed","disabled","hover_pressed","focus"]:
		var surface:=kind
		if state in ["hover","focus"]:surface=2 if kind!=2 else 3
		if state in ["pressed","hover_pressed"]:surface=3
		if state=="disabled":surface=0
		b.add_theme_stylebox_override(state,frame(surface))
		b.add_theme_color_override("font_"+state+"_color",GOLD if state!="disabled" else Color("c59c71"))
	b.add_theme_color_override("font_color",CREAM)
	b.add_theme_color_override("font_focus_color",GOLD)
	b.focus_mode=Control.FOCUS_CLICK if b is OptionButton else Control.FOCUS_NONE

static func button(parent:Node,s:String,x:int,y:int,w:int,h:int,fn:Callable,kind:=1,k:=2)->Button:
	var b:=Button.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.text=s
	skin(b,kind,k)
	if fn.is_valid():b.pressed.connect(fn)
	parent.add_child(b)
	return b

static func choice(parent:Node,items:Array,x:int,y:int,w:int,h:int)->OptionButton:
	var b:=OptionButton.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.fit_to_longest_item=false
	b.alignment=HORIZONTAL_ALIGNMENT_CENTER
	skin(b,1)
	b.add_theme_icon_override("arrow",crop(preload("res://art/orda/icons.png"),Rect2(176,0,22,22)))
	b.add_theme_constant_override("arrow_margin",16)
	var menu:=b.get_popup()
	menu.prefer_native_menu=false
	menu.add_theme_stylebox_override("panel",frame(0))
	menu.add_theme_stylebox_override("hover",frame(2))
	menu.add_theme_font_override("font",F.face(2))
	menu.add_theme_font_size_override("font_size",20)
	menu.add_theme_constant_override("v_separation",22)
	menu.add_theme_constant_override("item_start_padding",24)
	menu.add_theme_color_override("font_color",CREAM)
	for s in items:b.add_item(parent.tr(s))
	parent.add_child(b)
	return b

static func badge(parent:Node,id:int,caption:String,x:int,y:int,w:int)->Label:
	var n:=panel(parent,x,y,w,54,0)
	icon(n,id,12,5)
	return label(n,caption,58,0,w-72,54,2,GOLD)

static func title(parent:Node,s:String,back:Callable)->void:
	art(parent,"felt",0,0,1280,720)
	button(parent,"НАЗАД",78,40,186,60,back)
	var n:=panel(parent,280,30,720,80)
	icon(n,11,24,18)
	icon(n,11,652,18)
	label(n,s,64,0,592,80,3,GOLD)

static func wallet(parent:Node,total:int)->Label:
	return badge(parent,0,parent.tr("Асыки")+": "+str(total),1016,42,196)
