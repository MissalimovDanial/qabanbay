extends Node2D
## Original steppe atlas: five chapters, opened in story order.
const SAVE_PATH := "user://steppe_sand_campaign.cfg"
const SCENES := ["main", "level_two", "level_three", "level_four", "level_five"]
const Chapters = preload("res://scripts/chapter_data.gd")
const UI_FONT = preload("res://art/fonts/NotoSans.ttf")
const Style=preload("res://scripts/ui/steppe_style.gd")
const Plate=preload("res://scripts/chapter_presentation.gd")
const ATLAS=preload("res://art/animation/steppe-atlas.png")
var NODE_POSITIONS := [Vector2(191, 551), Vector2(285, 353), Vector2(478, 482), Vector2(583, 324), Vector2(743, 195)]
const ROMAN := ["I", "II", "III", "IV", "V"]
const MAP_SUMMARIES := [
	"Спаси табун от кабана.",
	"Останови разведчиков у переправы.",
	"Победи Арслана верхом.",
	"Обойди дозоры и лучников.",
	"Прикрой отход отряда."
]
const GOLD := Color("e9c781")
const LIGHT_GOLD := Color("ffe6a6")
const INK := Color("143734")
const CREAM := Color("f5e7c4")
var completed: Array[bool] = []
var unlocked_count := 1
var developer_mode := false
var selected := 0
var node_buttons: Array[Button] = []
var detail_title: Label
var detail_place: Label
var detail_body: Label
var difficulty: Label
var detail_status: Label
var launch_button: Button
var header: Label
var progress: Label
var phase_clock := 0.0
var _node_names: Array[Button] = []
var developer_button: Button
var menu_button: Button

func _ready() -> void:
	var layout:=get_node_or_null("MapLayout")
	if layout and layout.get_child_count()==5:
		for index in range(5):
			NODE_POSITIONS[index]=layout.get_child(index).position
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reload_progress()
	_build_ui()
	_select(selected)
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	var sound = preload("res://scripts/audio.gd").new()
	add_child(sound)
	sound.enabled = not bool(save.get_value("settings", "muted", false))
	var notified := int(save.get_value("settings", "notified_chapter", 1))
	if unlocked_count > notified:
		sound.play("unlock")
		save.set_value("settings", "notified_chapter", unlocked_count)
		save.save(SAVE_PATH)

func reload_progress() -> void:
	Chapters.import_first_trial()
	completed.clear()
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	developer_mode = bool(save.get_value("settings", "developer_mode", false))
	for i in range(5):
		completed.append(bool(save.get_value("level%d" % (i+1), "completed", false)))
	unlocked_count = 1
	for i in range(4):
		if not completed[i]:
			break
		unlocked_count = i+2
	selected = mini(4, unlocked_count-1)
	if is_instance_valid(detail_title):
		_select(selected)
		_refresh_progress()

func can_launch(chapter_index: int) -> bool:
	return chapter_index >= 0 and chapter_index < 5 and (developer_mode or chapter_index < unlocked_count)

func _label(text: String, font_size: int, color: Color, at: Vector2, extent: Vector2, parent: Node) -> Label:
	var label := Label.new()
	label.text = tr(text)
	label.position = at
	label.size = extent
	label.add_theme_font_override("font", UI_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _menu_action(parent:Control,node_name:String,at:Vector2,extent:Vector2,callback:Callable)->Button:
	var btn:=Button.new()
	btn.name=node_name
	btn.position=at
	btn.size=extent
	btn.focus_mode=Control.FOCUS_NONE
	btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	Style.type(btn)
	btn.add_theme_color_override("font_color",LIGHT_GOLD)
	btn.add_theme_stylebox_override("normal",Style.button(Color("123c40"),Color("c99151")))
	btn.add_theme_stylebox_override("hover",Style.button(Color("1d665d"),LIGHT_GOLD))
	btn.add_theme_stylebox_override("pressed",Style.button(Color("38201f"),GOLD))
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn

func _build_ui()->void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var root:=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	header=_label("КАБАНБАЙ",40,LIGHT_GOLD,Vector2(97,34),Vector2(420,50),root)
	Style.type(header,4)
	var subtitle:=_label("Путь батыра",20,CREAM,Vector2(99,76),Vector2(420,28),root)
	Style.type(subtitle)
	progress=_label("",18,CREAM,Vector2(384,47),Vector2(418,46),root)
	Style.type(progress)
	progress.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	progress.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	developer_button=_menu_action(root,"DeveloperMode",Vector2(834,41),Vector2(220,55),_toggle_developer_mode)
	menu_button=_menu_action(root,"BackToMenu",Vector2(1070,41),Vector2(165,55),_back_to_menu)
	menu_button.text=tr("МЕНЮ")
	for i in range(5):
		for caption in [false,true]:
			var b:=Button.new()
			b.name=("ChapterCaption" if caption else "Chapter")+str(i+1)
			b.position=NODE_POSITIONS[i]-Vector2(38,38)
			b.size=Vector2(76,76)
			b.accessibility_name=tr(Chapters.CHAPTERS[i].title)
			for state in ["normal","hover","pressed","focus","hover_pressed"]:
				b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
			b.focus_mode=Control.FOCUS_NONE
			b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			b.pressed.connect(_select.bind(i))
			root.add_child(b)
			if caption:
				Style.type(b)
				b.add_theme_color_override("font_hover_color",Color("a3331c"))
				b.add_theme_color_override("font_pressed_color",Color("572616"))
				_node_names.append(b)
			else:node_buttons.append(b)
	detail_place=_label("",20,GOLD,Vector2(935,303),Vector2(286,30),root)
	detail_title=_label("",30,CREAM,Vector2(935,328),Vector2(286,68),root)
	detail_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail_status=_label("",20,GOLD,Vector2(935,413),Vector2(286,32),root)
	detail_body=_label("",19,Color("f8ebca"),Vector2(942,458),Vector2(272,82),root)
	detail_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	difficulty=_label("",18,Color("dfc79a"),Vector2(938,546),Vector2(282,29),root)
	for item:Label in [detail_place,detail_title,detail_status,detail_body,difficulty]:
		item.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		item.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	Style.type(detail_title,3)
	Style.type(detail_place)
	Style.type(detail_status)
	launch_button=_menu_action(root,"LaunchChapter",Vector2(945,591),Vector2(267,60),_launch)
	launch_button.add_theme_color_override("font_color",Color("311e19"))
	launch_button.add_theme_color_override("font_hover_color",INK)
	launch_button.add_theme_color_override("font_disabled_color",Color("baa991"))
	launch_button.add_theme_stylebox_override("normal",Style.button(Color("f0b951"),Color("a3602d")))
	launch_button.add_theme_stylebox_override("hover",Style.button(LIGHT_GOLD,GOLD))
	launch_button.add_theme_stylebox_override("disabled",Style.button(Color("343634"),Color("82613b")))
	_refresh_progress()

func _refresh_progress()->void:
	progress.text=tr("РЕЖИМ РАЗРАБОТЧИКА") if developer_mode else tr("%d из 5 испытаний пройдено")%completed.count(true)
	developer_button.text=tr("Все главы")
	header.text=tr("КАБАНБАЙ")
	menu_button.text=tr("МЕНЮ")
	_refresh_node_tags()

func _refresh_node_tags()->void:
	for i in range(_node_names.size()):
		var b:=_node_names[i]
		b.text=tr(Chapters.CHAPTERS[i].title)
		var width:=Style.face().get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+20.0
		b.size=Vector2(width,38)
		var center:Vector2=NODE_POSITIONS[i]
		b.position=Vector2(clampf(center.x-width*.5,65,861-width),center.y+40).round()
		b.add_theme_color_override("font_color",Color("143b39") if i==selected else Color("49281e"))

func _toggle_developer_mode() -> void:
	developer_mode = not developer_mode
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	save.set_value("settings", "developer_mode", developer_mode)
	save.save(SAVE_PATH)
	_select(selected)
	_refresh_progress()

func _select(index: int) -> void:
	selected = clampi(index,0,4)
	if not is_instance_valid(detail_title):
		queue_redraw()
		return
	detail_place.text = tr("Глава %s") % ROMAN[selected]
	detail_title.text = tr(Chapters.CHAPTERS[selected].title)
	var title_width:=Style.face(3).get_string_size(detail_title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x
	Style.type(detail_title,2 if title_width>280 else 3)
	detail_title.size=Vector2(286,68)
	if not can_launch(selected):
		detail_status.text = tr("ЗАКРЫТО")
		detail_status.add_theme_color_override("font_color",Color("c0aa89"))
	elif completed[selected]:
		detail_status.text = tr("ПРОЙДЕНО")
		detail_status.add_theme_color_override("font_color",Color("a8d9b0"))
	else:
		detail_status.text = tr("ДОСТУПНО")
		detail_status.add_theme_color_override("font_color",GOLD)
	detail_body.text = tr(MAP_SUMMARIES[selected])
	difficulty.text = tr("Сложность: %d/5") % (selected+1)
	launch_button.text = tr("Закрыто") if not can_launch(selected) else tr("Повторить") if completed[selected] else tr("Играть")
	launch_button.disabled = not can_launch(selected)
	_refresh_node_tags()
	queue_redraw()

var loading_chapter := false

func _launch() -> void:
	if loading_chapter or not can_launch(selected):
		return
	loading_chapter = true
	var path := "res://scenes/%s.tscn" % SCENES[selected]
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)
	var loading := preload("res://scripts/ui/chapter_loading.gd").new()
	loading.chapter_index = selected
	loading.chapter_title = Chapters.CHAPTERS[selected].title
	loading.tip = [
		"Отталкивайся от края, чтобы перепрыгнуть широкую трещину.",
		"Отведи джойстик к краю, чтобы перейти на галоп.",
		"Пропусти стрелу и перепрыгни встречного всадника.",
		"Подойди к лучнику после того, как он выпустит стрелу.",
		"Пять попаданий заряжают сильный удар."
	][selected]
	layer.add_child(loading)
	loading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tree := get_tree()
	await tree.process_frame
	var chapter_scene: PackedScene
	if OS.has_feature("web"):
		loading.ratio = -1.0
		await tree.create_timer(0.65).timeout
		chapter_scene = load(path) as PackedScene
	else:
		var started := Time.get_ticks_msec()
		# All five levels inherit the same controller. Loading its GDScript on
		# the scene loader thread leaves RefCounted objects behind in Godot 4.7.2.
		# Keep it alive on the main thread until the scene has taken ownership.
		var controller := load("res://scripts/level_two.gd") as Script
		if is_instance_valid(controller) and ResourceLoader.load_threaded_request(path, "PackedScene") == OK:
			var progress := []
			var status := ResourceLoader.load_threaded_get_status(path, progress)
			while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				loading.ratio = progress[0] if not progress.is_empty() else 0.0
				await tree.process_frame
				status = ResourceLoader.load_threaded_get_status(path, progress)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				chapter_scene = ResourceLoader.load_threaded_get(path) as PackedScene
		var wait_time := 0.65 - (Time.get_ticks_msec() - started) / 1000.0
		if wait_time > 0.0:
			loading.ratio = 1.0 if chapter_scene else 0.0
			await tree.create_timer(wait_time).timeout
	if chapter_scene and tree.change_scene_to_packed(chapter_scene) == OK:
		return
	layer.queue_free()
	loading_chapter = false
	detail_status.text = tr("ОШИБКА ЗАГРУЗКИ")
	detail_body.text = tr("Не удалось открыть главу. Попробуй ещё раз.")

func _input(event: InputEvent) -> void:
	if loading_chapter:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key in [KEY_RIGHT,KEY_D]:
			_select(selected+1)
		elif key in [KEY_LEFT,KEY_A]:
			_select(selected-1)
		elif key in [KEY_ENTER,KEY_KP_ENTER]:
			_launch()
		elif key == KEY_ESCAPE:
			_back_to_menu()
		elif key == KEY_F2:
			_toggle_developer_mode()

func _back_to_menu() -> void:
	if not loading_chapter:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _process(delta: float) -> void:
	phase_clock += delta
	queue_redraw()

func _wood()->void:
	# Deterministic grain and mortises under a woven border.
	draw_rect(Rect2(0,0,1280,720),Color("28171a"))
	for board in range(11):
		var y:=board*68
		draw_rect(Rect2(0,y,1280,65),Color("603121") if board%2 else Color("503024"))
		draw_rect(Rect2(0,y,1280,3),Color("815039"))
		for j in range(69):
			var x:=(board*227+j*193)%1320-60
			draw_rect(Rect2(x,y+5+((j*j*3+j*13+board*5)%57),26+(j*13)%161,2),Color("ffb05720") if j%3 else Color("220f1490"))
	for x in range(22,1280,46):
		for y in [10,708]:Style.horns(self,Vector2(x,y),2,Color("dc9b4a"))
	for x in [11,1267]:
		for y in range(46,690,43):
			draw_rect(Rect2(x-5,y-5,11,11),Color("c88b47"))
			draw_rect(Rect2(x-3,y-3,7,7),Color("67422d"))
	draw_rect(Rect2(23,23,1234,674),Color("d59c51"),false,2)
	Style.horns(self,Vector2(58,64),3,GOLD)

func _scroll(box:Rect2,active:bool)->void:
	var paper:=Color("ffe6a0") if active else Color("eec886")
	draw_rect(box.grow(3),Color("49251c"))
	draw_rect(box,paper)
	draw_rect(box.grow(-3),Color("af753d"),false,1)
	for x in [box.position.x-5,box.end.x-6]:
		draw_rect(Rect2(x-2,box.position.y-5,15,48),Color("502916"))
		draw_rect(Rect2(x,box.position.y-3,11,44),Color("ab6633"))
		draw_rect(Rect2(x+2,box.position.y-3,5,43),paper)
		draw_rect(Rect2(x+3,box.position.y-3,2,41),LIGHT_GOLD)

func _medal(i:int)->void:
	var at:Vector2=NODE_POSITIONS[i]
	var open:=can_launch(i)
	var active:=selected==i
	if active:
		for j in range(12):
			var p:=at+Vector2.RIGHT.rotated(j*TAU/12)*(43+roundf(sin(phase_clock*3)*2))
			draw_rect(Rect2(p.round()-Vector2(3,3),Vector2(6,6)),Color("fff59e"))
	var colors:=[Color("301c17"),Color("a45528"),Color("ffdc83"),Color("733b24"),Color("bd7b38"),Color("392322"),Color("156664") if active else Color("213a3c") if open else Color("53453d")]
	for ring in range(colors.size()):
		var radius:=38-2*ring
		for dy in range(-radius,radius,2):
			var half:=2*floori(sqrt(radius*radius-dy*dy)*.5)
			draw_rect(Rect2(at.x-half,at.y+dy,2*half,2),colors[ring])
	for j in range(12):
		var p:Vector2=(at+Vector2.RIGHT.rotated(j*TAU/12)*31).round()
		draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)),LIGHT_GOLD)
	var font:=Style.face(3)
	var w:=font.get_string_size(ROMAN[i],HORIZONTAL_ALIGNMENT_LEFT,-1,30).x
	draw_string(font,at+Vector2(-w*.5+1,10),ROMAN[i],HORIZONTAL_ALIGNMENT_LEFT,-1,30,LIGHT_GOLD if open else Color("ead5ba"))
	if not open:
		draw_rect(Rect2(at+Vector2(16,10),Vector2(12,16)),Style.DARK,false,4)
		draw_rect(Rect2(at+Vector2(11,17),Vector2(22,15)),GOLD)
		draw_rect(Rect2(at+Vector2(20,21),Vector2(4,7)),Style.DARK)
	elif completed[i]:
		draw_polyline(PackedVector2Array([at+Vector2(9,24),at+Vector2(16,31),at+Vector2(31,13)]),Color("fff4a1"),5,false)
	_scroll(_node_names[i].get_rect(),active)

func _draw()->void:
	if _node_names.size()!=5:return
	_wood()
	Style.rim(self,Rect2(36,119,858,562),Color("8d552f"))
	draw_texture_rect(ATLAS,Rect2(46,129,838,542),false,Color("f7e2c7"))
	for i in range(4):
		var a:Vector2=NODE_POSITIONS[i]
		var b:Vector2=NODE_POSITIONS[i+1]
		var bend:Vector2=Vector2(38,15) if i%2 else Vector2(-36,-27)
		for j in range(1,22):
			var t:=float(j)/22.0
			var p:Vector2=(a.lerp(b,t)+bend*sin(PI*t)).round()
			draw_rect(Rect2(p-Vector2(5,5),Vector2(10,10)),Color("673d27"))
			draw_rect(Rect2(p-Vector2(3,3),Vector2(6,6)),Color("ffe4a1") if can_launch(i+1) else Color("d89653"))
	for i in range(5):_medal(i)
	Style.rim(self,Rect2(909,119,339,562),Color("0f383b"))
	for x in [929,1226]:
		for y in range(310,644,16):
			draw_rect(Rect2(x,y,2,7),Color("956b41"))
	var picture:=Rect2(931,141,295,153)
	draw_texture_rect_region(Plate.CHAPTER_COVERS,picture,Plate.cover_region(selected,picture.size))
	draw_rect(picture,GOLD,false,3)
	for y in [450,580]:
		draw_rect(Rect2(948,y,261,2),Color("966b41"))
		Style.horns(self,Vector2(1077,y),2,GOLD)
