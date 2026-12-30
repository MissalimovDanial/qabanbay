extends Node2D
const UI=preload("res://scripts/orda/kit.gd")
const LANGUAGES:=["ru","en","kk"]
var settings
var language_picker:OptionButton
var volume_slider:HSlider
var volume_value:Label
var controls_button:Button
var voice_button:Button
var help_panel:Panel
var preview_panel:Panel
var preview_nodes:Dictionary={}
var reset_button:Button
var help_close:Button
var dragged_control:=""
var drag_pointer:=-99

func _ready()->void:
	settings=get_node("/root/GameSettings")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	UI.title(self,"НАСТРОЙКИ ИГРЫ",_back)
	var board:=UI.panel(self,178,144,924,494)
	UI.panel(board,22,20,880,454,1)
	for i in 2:
		UI.icon(board,11,46,71+95*i)
		UI.label(board,["ЯЗЫК","ГРОМКОСТЬ"][i],99,62+i*95,300,62,3,UI.GOLD,true)
	language_picker=UI.choice(board,["Русский","English","Қазақша"],388,56,454,70)
	language_picker.select(LANGUAGES.find(settings.language))
	language_picker.item_selected.connect(_change_language)
	volume_slider=HSlider.new()
	volume_slider.position=Vector2(396,165)
	volume_slider.size=Vector2(338,52)
	volume_slider.min_value=0
	volume_slider.max_value=100
	volume_slider.step=1
	volume_slider.value=roundf(settings.volume*100)
	volume_slider.focus_mode=Control.FOCUS_NONE
	for key in ["slider","grabber_area","grabber_area_highlight"]:
		var box:=UI.F.button(UI.DARK if key=="slider" else Color("25b7a0"),Color("bd813c"))
		box.set_content_margin_all(9)
		volume_slider.add_theme_stylebox_override(key,box)
	for key in ["grabber","grabber_highlight"]:
		volume_slider.add_theme_icon_override(key,UI.crop(preload("res://art/orda/icons.png"),Rect2(22,0,22,22)))
	board.add_child(volume_slider)
	volume_value=UI.label(board,"%d%%"%volume_slider.value,753,165,80,52,3)
	volume_slider.value_changed.connect(_change_volume)
	controls_button=UI.button(board,"РАСПОЛОЖЕНИЕ КНОПОК",84,256,756,75,_show_controls,0,3)
	voice_button=UI.button(board,"ГОЛОСОВОЕ УПРАВЛЕНИЕ",84,352,756,75,_voice,0,3)
	UI.icon(controls_button,3,24,16)
	UI.icon(voice_button,5,24,16)
	help_panel=UI.panel(self,92,116,1096,578)
	UI.label(help_panel,"Перетащите кнопки в удобные места",28,15,1040,52,2,UI.GOLD)
	preview_panel=UI.panel(help_panel,48,74,1000,396,1)
	for action in ["stick","jump","attack","power"]:
		var texture:Texture2D=load("res://art/ui/control_"+("joystick" if action=="stick" else action)+".png")
		var size:=120 if action=="stick" else 100
		preview_nodes[action]=UI.image(preview_panel,texture,0,0,size,size)
	reset_button=UI.button(help_panel,"СБРОСИТЬ",50,489,358,60,_reset_controls,3)
	help_close=UI.button(help_panel,"НАЗАД",698,489,350,60,_close)
	help_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	help_panel.hide()

func _change_language(i:int)->void:
	settings.set_language(LANGUAGES[i])
	language_picker.select(i)

func _change_volume(value:float)->void:
	settings.set_volume(value/100.0)
	volume_value.text="%d%%"%roundi(value)

func _show_controls()->void:
	_position_preview_controls()
	help_panel.show()

func _close()->void:
	drag_pointer=-99
	dragged_control=""
	help_panel.hide()

func _position_preview_controls()->void:
	for action in preview_nodes:
		var p:Vector2=settings.control_center(action)
		var n:Control=preview_nodes[action]
		n.position=(Vector2(1000*p.x,62+(p.y-.16)*272/.76)-n.size*.5).round()

func _reset_controls()->void:
	settings.reset_controls()
	_position_preview_controls()

func _voice()->void:
	get_tree().change_scene_to_file("res://scenes/voice_settings.tscn")

func _back()->void:
	if help_panel.visible:_close()
	else:get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel"):_back()

func _input(event: InputEvent) -> void:
	if not help_panel.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_drag(event.index, event.position)
		elif drag_pointer == event.index:
			_end_drag(event.position)
	elif event is InputEventScreenDrag and drag_pointer == event.index:
		_move_drag(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_drag(-2, event.position)
		elif drag_pointer == -2:
			_end_drag(event.position)
	elif event is InputEventMouseMotion and drag_pointer == -2:
		_move_drag(event.position)

func _begin_drag(pointer: int, screen_point: Vector2) -> void:
	if not preview_panel.get_global_rect().has_point(screen_point):
		return
	var local: Vector2 = screen_point - preview_panel.get_global_rect().position
	var nearest := ""
	var nearest_distance := INF
	for action in ["attack", "jump", "power", "stick"]:
		var node: Control = preview_nodes[action]
		var distance: float = local.distance_to(node.position + node.size * 0.5)
		if distance <= node.size.x * 0.5 + 8.0 and distance < nearest_distance:
			nearest = action
			nearest_distance = distance
	if nearest != "":
		dragged_control = nearest
		drag_pointer = pointer
		get_viewport().set_input_as_handled()

func _move_drag(screen_point: Vector2) -> void:
	if dragged_control == "":
		return
	var local: Vector2 = screen_point - preview_panel.get_global_rect().position
	var point := Vector2(local.x / preview_panel.size.x, 0.16 + (local.y - 62.0) / 272.0 * 0.76)
	settings.set_control_center(dragged_control, point, false)
	_position_preview_controls()
	get_viewport().set_input_as_handled()

func _end_drag(screen_point: Vector2) -> void:
	_move_drag(screen_point)
	settings.set_control_center(dragged_control, settings.control_center(dragged_control))
	dragged_control = ""
	drag_pointer = -99
