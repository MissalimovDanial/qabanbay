extends Control
## Chapter I interface, separate from the menus and global control preferences.
const Style=preload("res://scripts/ui/steppe_style.gd")
const HERO=preload("res://art/zaisan/person0.png")
const BOSS=preload("res://art/zaisan/tusker.png")
const MISC=preload("res://art/zaisan/details.png")
const GOLD:=Color("e3aa54")
const PALE:=Color("ffe3a0")
const BLUE:=Color("0e3c43")
const INK:=Color("261e29")
var g
var shade:ColorRect
var figure:Sprite2D
var shadow:Sprite2D
var pad:TextureRect
var knob:TextureRect
var tip:Label
var meters:Array=[]
var face_time:=0.0
var count:Label
var cover:Control

class Opening:
	extends Control
	signal start_requested
	var title_label:Label
	var hook_label:Label
	var start_button:Button
	var place_label:Label
	func configure(_number:int,stage:Dictionary,_completed:bool,_time:String)->void:
		title_label.text=tr(stage.title)
		hook_label.text=tr(stage.hook)
		place_label.text=tr("Глава %s")%"I"+"   /   "+tr(stage.place)

static func area(parent:Node,at:Vector2,extent:Vector2,c:Color)->ColorRect:
	var block:=ColorRect.new()
	block.color=c
	block.position=at
	block.size=extent
	block.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(block)
	return block

static func word(parent:Node,at:Vector2,extent:Vector2,content:String,k:int,c:Color)->Label:
	var text:=Label.new()
	text.text=content
	text.position=at
	text.size=extent
	text.add_theme_color_override("font_color",c)
	text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	Style.type(text,k)
	parent.add_child(text)
	return text

static func image(parent:Node,tex:Texture2D,at:Vector2,extent:Vector2)->TextureRect:
	var s:=TextureRect.new()
	s.texture=tex
	s.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	s.mouse_filter=Control.MOUSE_FILTER_IGNORE
	s.position=at
	s.size=extent
	parent.add_child(s)
	return s

static func crop(tex:Texture2D,r:Rect2)->AtlasTexture:
	var region:=AtlasTexture.new()
	region.atlas=tex
	region.region=r
	region.filter_clip=true
	return region

func _face(foe:bool)->void:
	var base:=Control.new()
	base.position=Vector2(778 if foe else 24,19)
	base.size=Vector2(386,65)
	base.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(base)
	var x:=328 if foe else 0
	area(base,Vector2(x,0),Vector2(58,60),INK)
	area(base,Vector2(x+2,2),Vector2(54,56),GOLD)
	area(base,Vector2(x+4,4),Vector2(50,52),BLUE)
	var icon:=crop(BOSS,Rect2(102,41,46,46)) if foe else crop(HERO,Rect2(62,20,24,25))
	var head:=image(base,icon,Vector2(x+5,6),Vector2(48,50))
	head.flip_h=foe
	var left:=0 if foe else 60
	area(base,Vector2(left+216 if foe else left,27),Vector2(110,28),INK)
	area(base,Vector2(left+216 if foe else left,54),Vector2(110,2),GOLD)
	area(base,Vector2(left,2),Vector2(326,26),INK)
	area(base,Vector2(left+2,4),Vector2(322,22),GOLD)
	area(base,Vector2(left+4,6),Vector2(318,18),Color("41242b"))
	var bar:=area(base,Vector2(left+6,8),Vector2(314,14),Color("d44331") if foe else Color("23b8a4"))
	var top:=area(bar,Vector2.ZERO,Vector2(314,4),Color("fc9b5e") if foe else Color("99e799"))
	var text:=word(base,Vector2(left+5,29),Vector2(314,31),tr("КАБАН" if foe else "ЕРАСЫЛ"),2,PALE)
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT if foe else HORIZONTAL_ALIGNMENT_LEFT
	text.add_theme_constant_override("outline_size",0)
	text.add_theme_color_override("font_outline_color",INK)
	meters.append([base,bar,top])

func install(game)->void:
	g=game
	name="TrialHUD"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	g.ui.move_child(self,0)
	for n in [g.player_hud,g.rival_hud,g.chapter_banner,g.loot_label,g.hud,g.objective,g.hint,g.boss_label,g.npc_bubble,g.lesson_hint,g.stick]:
		n.hide()
	g.lesson_arrow.free()
	g.chapter_screen.free()
	cover=Opening.new()
	g.chapter_screen=cover
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	cover.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_face(false)
	_face(true)
	tip=word(self,Vector2(320,112),Vector2(640,52),"",2,PALE)
	tip.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_stylebox_override("normal",Style.button(BLUE,GOLD))
	pad=image(self,preload("res://art/ui/control_joystick.png"),Vector2.ZERO,g.stick.size)
	knob=image(pad,crop(MISC,Rect2(8*64+28,64+55,9,9)),Vector2.ZERO,Vector2(42,42))
	for action in g.action_buttons:
		var b:Button=g.action_buttons[action]
		b.set_script(null)
		b.material=null
		image(b,load("res://art/ui/control_"+action+".png"),Vector2.ZERO,b.size)
	g.pause_button.set_script(null)
	area(g.pause_button,Vector2(5,6),Vector2(62,56),INK)
	area(g.pause_button,Vector2(7,8),Vector2(58,52),GOLD)
	area(g.pause_button,Vector2(10,11),Vector2(52,46),BLUE)
	for x in [24,40]:area(g.pause_button,Vector2(x,21),Vector2(8,26),PALE)
	Style.type(g.banner,2)
	Style.type(g.fight_call,5)
	shade=area(self,Vector2.ZERO,Vector2(1280,720),Color("07152bc5"))
	move_child(shade,0)
	var layer:=Control.new()
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	shadow=Sprite2D.new()
	shadow.texture=MISC
	shadow.hframes=12
	shadow.vframes=2
	shadow.frame=15
	shadow.scale=Vector2(5,4)
	shadow.modulate=Color("1c1827")
	shadow.position=Vector2(984,488)
	layer.add_child(shadow)
	figure=Sprite2D.new()
	figure.texture=preload("res://art/zaisan/briefing.png")
	figure.hframes=12
	figure.vframes=1
	figure.flip_h=true
	figure.scale=Vector2.ONE*2
	figure.position=Vector2(984,354)
	layer.add_child(figure)
	# The cover and dialogue use the same borderless figure on the darkened scene.
	cover.place_label=word(cover,Vector2(102,148),Vector2(632,42),"",2,GOLD)
	cover.title_label=word(cover,Vector2(100,202),Vector2(676,84),"",4,PALE)
	cover.hook_label=word(cover,Vector2(104,315),Vector2(655,81),"",3,Color.WHITE)
	cover.hook_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	area(cover,Vector2(102,299),Vector2(550,4),GOLD)
	var b:=Button.new()
	b.position=Vector2(104,457)
	b.size=Vector2(346,72)
	b.text=tr("Начать")
	Style.type(b,3)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_stylebox_override("normal",Style.button(GOLD,Color("9b531f")))
	b.add_theme_stylebox_override("hover",Style.button(PALE,GOLD))
	b.add_theme_stylebox_override("pressed",Style.button(GOLD,INK))
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(func():cover.start_requested.emit())
	cover.start_requested.connect(g._advance)
	cover.add_child(b)
	cover.start_button=b
	cover.configure(1,g.stage,g.completed,"")
	g.story_portrait.hide()
	g.body.add_theme_font_override("normal_font",Style.face(2))
	g.body.add_theme_constant_override("line_separation",10)
	g.body.add_theme_color_override("default_color",Color("fff6d9"))
	g.primary.focus_mode=Control.FOCUS_NONE
	count=word(self,Vector2(100,180),Vector2(670,32),"",2,GOLD)

func dialogue()->void:
	g.story_portrait.hide()
	if g.phase not in [g.Phase.INTRO,g.Phase.ENCOUNTER,g.Phase.OUTRO]:
		if g.phase in [g.Phase.WON,g.Phase.LOST]:
			Style.type(g.heading,3 if g.heading.text.length()<=32 else 2)
			g.body.add_theme_font_size_override("normal_font_size",20)
			var result:=Style.button(Color("102c38"),GOLD)
			result.set_content_margin_all(24)
			g.panel.add_theme_stylebox_override("panel",result)
			for button in [g.primary,g.secondary]:
				Style.type(button)
				button.add_theme_stylebox_override("normal",Style.button(BLUE,GOLD))
				button.add_theme_stylebox_override("hover",Style.button(Color("185560"),PALE))
				button.add_theme_stylebox_override("pressed",Style.button(INK,GOLD))
		return
	if is_instance_valid(g.panel_tween):g.panel_tween.kill()
	g.panel.modulate=Color.WHITE
	g.panel.offset_left=-542
	g.panel.offset_right=150
	g.panel.offset_top=-134
	g.panel.offset_bottom=148
	g.primary.custom_minimum_size=Vector2(310,58)
	g.primary.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	g.body.custom_minimum_size=Vector2(604,102)
	g.body.add_theme_font_size_override("normal_font_size",20)
	g.heading.add_theme_constant_override("outline_size",0)
	Style.type(g.heading,2 if g.heading.text.length()>29 else 3)
	var box:=Style.button(Color("0a383f"),GOLD)
	box.content_margin_top=24
	box.content_margin_bottom=22
	box.content_margin_left=30
	box.content_margin_right=30
	g.speech_box.add_theme_stylebox_override("panel",box)
	g.panel.reset_size()
	g.panel_tween=g.create_tween()
	g.panel_tween.tween_property(g.panel,"offset_top",-134.0,.15).from(-122.0)
	sync()

func _process(delta:float)->void:
	if is_instance_valid(figure) and figure.visible:
		face_time+=delta
		figure.frame=posmod(floori(face_time*6),12)

func sync()->void:
	var active:bool=g.phase in [g.Phase.EXPLORE,g.Phase.FIGHT] and not g.paused
	var story:bool=g.phase in [g.Phase.INTRO,g.Phase.ENCOUNTER,g.Phase.OUTRO]
	var boss:bool=g.phase==g.Phase.FIGHT
	cover.visible=g.phase==g.Phase.TITLE
	shade.visible=story or cover.visible or g.phase in [g.Phase.WON,g.Phase.LOST]
	count.visible=g.phase==g.Phase.INTRO
	if count.visible:count.text=tr("Глава %s")%"I"+"    /    "+str(g.dialog_index+1)+" · 3"
	figure.visible=story or cover.visible
	shadow.visible=figure.visible
	for i in 2:
		var m:Array=meters[i]
		m[0].visible=active and (i==0 or boss)
		var ratio:float=float(g.hp)/g.MAX_HP if i==0 else float(g.boar_hp)/g.boss_max_hp
		var width:=roundf(314*clampf(ratio,0,1))
		m[1].size.x=width
		m[2].size.x=width
	g.fight_call.visible=active and boss and g.countdown>0
	if g.fight_call.visible:g.fight_call.text=tr(["СРАЖАТЬСЯ!","3","2","1"][clampi(ceili(g.countdown/.8)-1,0,3)])
	g.controls.visible=active and g.countdown<=0 and g.drink_time<=0
	g.pause_button.visible=active
	pad.visible=g.controls.visible
	pad.position=g.stick.position
	knob.position=(pad.size*.5-knob.size*.5+g.stick.displacement*46).round()
	g.action_buttons.power.modulate=Color.WHITE if g.super_charge_hits>=5 else Color("8d8984")
	tip.visible=active and g.clock<g.tip_until and not g.exploration.inside
	if tip.visible:tip.text=g.quick_tip
	g.banner.visible=active and g.banner_timer>0 and not tip.visible and not g.exploration.inside and g.countdown<=0
	if g.banner.visible:g.banner.text=tr(g.banner_text)

