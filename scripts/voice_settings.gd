extends Node2D
const UI=preload("res://scripts/orda/kit.gd")
const ACTIONS := ["map", "menu", "start_chapter", "training", "pause", "jump", "attack", "power"]
const ACTION_LABELS := ["Карта", "Меню", "Начать главу", "Тренировка", "Пауза", "Прыжок", "Атака", "Суператака"]
var voice
var status_label:Label
var heard_label:Label
var mic:TextureRect
var enabled_button:Button
var phrase_field:LineEdit
var action_picker:OptionButton
var chapter_picker:OptionButton
var warning:Label
var create_tab:Button
var list_tab:Button
var list_scroll:ScrollContainer
var list_panel:VBoxContainer
var editor:Control
var chapter_label:Label
var save:Button

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	voice=get_node("/root/VoiceCommands")
	UI.title(self,"ГОЛОСОВОЕ УПРАВЛЕНИЕ",_back)
	var board:=UI.panel(self,116,128,1048,535)
	UI.panel(board,18,17,1012,139,1)
	mic=UI.icon(board,5,42,41)
	enabled_button=UI.button(board,"",100,36,225,58,Callable(),2)
	enabled_button.toggle_mode=true
	enabled_button.button_pressed=voice.enabled
	enabled_button.toggled.connect(_toggle_voice)
	status_label=UI.label(board,"",348,33,654,65,2,UI.MINT)
	status_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	heard_label=UI.label(board,"",35,97,978,45)
	heard_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	create_tab=UI.button(board,"СОЗДАТЬ КОМАНДУ",30,171,487,56,_switch_tab.bind(false))
	list_tab=UI.button(board,"МОИ КОМАНДЫ",531,171,487,56,_switch_tab.bind(true))
	editor=Control.new()
	board.add_child(editor)
	UI.label(editor,"Фраза",52,245,211,58,2,UI.GOLD,true)
	UI.label(editor,"Действие",52,319,211,58,2,UI.GOLD,true)
	phrase_field=LineEdit.new()
	phrase_field.position=Vector2(262,245)
	phrase_field.size=Vector2(720,58)
	phrase_field.max_length=36
	phrase_field.placeholder_text=tr("Например: алға")
	phrase_field.alignment=HORIZONTAL_ALIGNMENT_CENTER
	UI.F.type(phrase_field)
	phrase_field.add_theme_stylebox_override("normal",UI.frame(1))
	phrase_field.add_theme_stylebox_override("focus",UI.frame(2))
	phrase_field.add_theme_color_override("font_color",Color.WHITE)
	phrase_field.add_theme_color_override("font_placeholder_color",Color("d1c7a9"))
	phrase_field.text_submitted.connect(func(_s):_save_command())
	editor.add_child(phrase_field)
	action_picker=UI.choice(editor,ACTION_LABELS,262,319,720,58)
	action_picker.item_selected.connect(func(_i):_update_chapter_visibility())
	chapter_label=UI.label(editor,"Глава",52,389,175,55,2,UI.GOLD,true)
	chapter_picker=UI.choice(editor,["I","II","III","IV","V"],262,389,250,55)
	warning=UI.label(editor,"",43,450,582,55,2,UI.MINT,true)
	save=UI.button(editor,"СОХРАНИТЬ",638,445,344,64,_save_command,2)
	list_scroll=ScrollContainer.new()
	list_scroll.position=Vector2(44,243)
	list_scroll.size=Vector2(960,267)
	list_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	board.add_child(list_scroll)
	list_panel=VBoxContainer.new()
	list_panel.custom_minimum_size.x=910
	list_panel.add_theme_constant_override("separation",8)
	list_scroll.add_child(list_panel)
	voice.status_changed.connect(_show_status)
	voice.phrase_heard.connect(_show_phrase)
	_show_status(voice.status)
	_show_phrase("")
	_switch_tab(false)

func _switch_tab(show_list:bool)->void:
	editor.visible=not show_list
	list_scroll.visible=show_list
	UI.skin(create_tab,1 if show_list else 2)
	UI.skin(list_tab,2 if show_list else 1)
	if show_list:_refresh_list()
	else:_update_chapter_visibility()

func _update_chapter_visibility()->void:
	chapter_picker.visible=ACTIONS[action_picker.selected]=="start_chapter"
	chapter_label.visible=chapter_picker.visible

func _save_command()->void:
	var phrase:=phrase_field.text
	var action:String=ACTIONS[action_picker.selected]
	var context:="level" if action in ["pause","attack","jump","power"] else "any"
	for item in voice.bindings:
		if voice.normalize(phrase)==item.phrase and (context=="any" or item.screen in ["any",context]):
			warning.text=tr("Фраза уже занята")
			return
	if voice.add_binding(phrase,action,context,chapter_picker.selected+1):
		warning.text=tr("Команда сохранена")
		phrase_field.clear()
		phrase_field.release_focus()
	else:warning.text=tr("Введите другую фразу")

func _refresh_list()->void:
	for child in list_panel.get_children():
		list_panel.remove_child(child)
		child.queue_free()
	if voice.bindings.is_empty():
		var empty:=UI.label(list_panel,"Вы ещё не добавили команды",0,0,900,80)
		empty.custom_minimum_size=Vector2(910,80)
	for i in voice.bindings.size():
		var item:Dictionary=voice.bindings[i]
		var row:=UI.panel(list_panel,0,0,922,58,1)
		row.custom_minimum_size=Vector2(922,58)
		var action:=tr(ACTION_LABELS[ACTIONS.find(item.action)])
		if item.action=="start_chapter":action+=" "+str(item.chapter)
		var name_label:=UI.label(row,item.phrase,20,4,450,50,2,UI.CREAM,true)
		name_label.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
		UI.label(row,action,475,4,244,50,2,UI.GOLD)
		UI.button(row,"УДАЛИТЬ",725,5,181,48,_remove.bind(i),3)

func _remove(index:int)->void:
	voice.remove_binding(index)
	_refresh_list()

func _show_status(message:String)->void:
	status_label.text=tr(message)
	enabled_button.text=tr("ВКЛЮЧЕНО" if voice.enabled else "ВЫКЛЮЧЕНО")
	mic.texture=UI.crop(preload("res://art/orda/icons.png"),Rect2(110 if voice.enabled else 132,0,22,22))

func _toggle_voice(value:bool)->void:
	voice.set_enabled(value)
	_show_status(voice.status)

func _show_phrase(phrase:String)->void:
	heard_label.text=tr("Речь обрабатывает служба телефона; она может использовать интернет.") if phrase.is_empty() else tr("Услышано: %s")%phrase

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel"):_back()

func _back()->void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")
