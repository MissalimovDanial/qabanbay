extends Node2D

const CastArt=preload("res://scripts/steppe_cast.gd")
const Chapters = preload("res://scripts/chapter_data.gd")
const Land = preload("res://scripts/landform.gd")
const YouthMotion = preload("res://scripts/youth_motion.gd")
const ChapterTwoMotion = preload("res://scripts/chapter_two_motion.gd")
@export_range(1, 5) var chapter_number: int = 1
var stage: Dictionary = {}
var route_rocks: Array = []
var yurt_spans: Array[Vector2] = []
var route_charms: Array = []
var route_supplies: Array = []
var collected_supplies: Dictionary = {}
var boss_max_hp := 5
var heal_timer := 0.0
var footstep_timer := 0.0
var ground_marks: Array[Dictionary] = []
var boss_chain := 0
var boss_attack_start := 0.0
var boss_attack_target := 0.0
var boss_combo_left := 0
var route_platforms: Array = []
var route_gaps: Array = []
var grounded := true
var landing_timer := 0.0
var swing_hits: Dictionary = {}
var attack_buffer := 0.0
var combo_step := 0
var combo_deadline := 0.0
var hitstop_left := 0.0
var npc_passed := false
var npc_bubble: PanelContainer
var npc_text: Label
var attack_count := 0
## Super attack is earned by confirmed normal hits, not by elapsed time.
var super_charge_hits := 0
const SUPER_REQUIRED_HITS := 5
var training_stage := 0
var lesson_open := false
var lesson_target := "right"
var lesson_arrow: Line2D
var lesson_hint:Label
var run_distance := 0.0
@export var herd_tracks := PackedFloat32Array([2770, 5451, 10473, 14088])
const HERD_CLUES := ["У камышей свежие следы. Табун прошёл вдоль берега.", "Следы сбились в кучу. Кто-то спугнул лошадей.", "Рядом с копытами видны следы кабана.", "Слышно ржание. Табун уже близко!"]
var found_tracks := {}

const Art = preload("res://scripts/level_art.gd")
const Sound = preload("res://scripts/audio.gd")
const LivingWorld = preload("res://scripts/living_world.gd")
var living_world: RefCounted = LivingWorld.new()
const WeatherManager = preload("res://scripts/weather_manager.gd")
var weather: RefCounted = WeatherManager.new()
var weather_tone: CanvasModulate
var scenic_parallax: Parallax2D
const AttackButton = preload("res://scripts/ui/round_action_button.gd")
const ChapterPresentation = preload("res://scripts/chapter_presentation.gd")
var MAX_HP := 7
var gear
var ledger
var guard_attempts:=0
var chapter_bonus:=-1
const FLOOR_Y := 550.0
var WORLD_END := 72000.0
var ARENA_START := 70000.0
const SPEED := 185.0
const RUN_SPEED := 265.0
var stride_moving := false
var stride_sprinting := false
var camera_y := 0.0
var drink_time := 0.0
var drink_heal := 0
var super_delay := 0.0
var elder_intro := 0.0
var horse_event := -1.0
var horse_fled := false
var herd_contact_at := -1.0
var charge_speed := 0.0
const HERD_OFFSETS := [0.0,238.0,491.0]
const HERD_LEAD := 465.0
const HERD_CONTACT := 153.0
var victory_timer := -1.0
var victory_line := ""
const FINISH_CAMERA_STOP := 2.14
const RUN_HOME := 2.55
var victory_face:=1.0
var route_depths: Array = []
var checkpoint_x := 180.0
var checkpoint_y := 550.0
var exploration:Node2D
const GRAVITY := 1700.0
const FOOT_JUMP := 535.0
const HORSE_JUMP := 590.0
const CAVE_JUMP := 510.0
const MELEE_WINDUP := 0.40
const BOW_WINDUP := 0.42
const BOAR_MAX_HP := 5
const SAVE_PATH := Chapters.SAVE_PATH
enum Phase { TITLE, INTRO, EXPLORE, ENCOUNTER, FIGHT, OUTRO, WON, LOST, CINEMATIC }

const INTRO := [
	["Зайсан · начало XVIII века", "Утро на берегу Зайсана. Ерасыл складывает у юрты последние поленья, когда со стороны пастбища доносится крик."],
	["Пастух", "Ерасыл, к табуну вышел кабан! Лошади жмутся к воде. Один я их не уведу."],
	["Ерасыл", "Отведи людей в аул. Я пойду по следам и выведу лошадей на тропу."]
]
const OUTRO := [
	["Ерасыл", "Я победил! Табун в безопасности. Пора возвращаться в аул."],
	["Пастух", "Ты не отступил, Ерасыл. Сегодня ты защитил наш аул. Мы запомним твою смелость."],
	["Первое испытание", "Так начинается путь будущего Кабанбай батыра. Впереди — дорога к Аягозу. Но это уже следующая глава."]
]
const ROCKS := [Rect2(980, FLOOR_Y - 45, 90, 45), Rect2(1930, FLOOR_Y - 60, 100, 60), Rect2(2760, FLOOR_Y - 50, 110, 50)]
const HERBS := [4140.0, 5080.0]
const CHARMS := [Vector2(720, 495), Vector2(1025, 400), Vector2(1720, 495), Vector2(1980, 390), Vector2(2815, 400), Vector2(3440, 495)]

var phase := Phase.TITLE
var hero := Vector2(180, FLOOR_Y)
var vertical_speed := 0.0
var facing := 1.0
var hp := MAX_HP
var boar := Vector2(4680, FLOOR_Y)
var boar_hp := BOAR_MAX_HP
var boar_stride:=0.0
var boar_state := "approach"
var boar_timer := 0.0
var charge_direction := -1.0
var boar_facing := -1.0
var attack_timer := 0.0
var attack_cooldown := 0.0
var super_timer := 0.0
const SUPER_EFFECT_TIME := 0.48
const SUPER_DAMAGE := 5
var empowered := false
var super_used := false
const SUPER_RECOVERY := 4.0
var attack_landed := false
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var invulnerable := 0.0
var camera_x := 0.0
var clock := 0.0
var elapsed := 0.0
var run_clock := 0.0
var hit_flash := 0.0
var shake := 0.0
var paused := false
var muted := false
var touch_actions: Dictionary = {}
var screen_touches: Dictionary = {}
var keys: Dictionary = {}
var previous: Dictionary = {}
var dialog_index := 0
var collected: Dictionary = {}
var defeated_enemies: Dictionary = {}
var herbs := [false, false]
var dive_previous_y:=0.0
var elder_started_at:=-1.0
var air_kick:=false
var dummy_hp := 3
var checkpoint := false
var completed := false
var best_time := 0.0
var best_progress := 0.0
var death_bins: Array = [0,0,0,0,0,0,0,0,0,0,0,0]
var death_positions: Array = []
var deaths := 0
var damage_taken := 0
var tutorial := {"move": false, "jump": false, "attack": false, "run": false}
var banner_text := ""
var banner_timer := 0.0
var particles: Array[Dictionary] = []
var qa_enabled := false
var art = Art.new()
const CharacterFrames = preload("res://scripts/character_frames.gd")
var character_frames := CharacterFrames.new()
var defeated_at := 0.0
var death_at:=-1.0
var audio: Node
var ui: CanvasLayer
var hud: Label
var stick := preload("res://scripts/ui/trail_stick.gd").new()
var rival_hud: Control
var fight_call: Label
var countdown := 0.0
var lens := 1.0
var player_hud: Control
var chapter_banner: Control
var loot_label: Label
var objective: Label
var hint: Label
var boss_label: Label
var banner: Label
var panel: PanelContainer
const Style=preload("res://scripts/ui/steppe_style.gd")
const Portrait=preload("res://scripts/ui/story_portrait.gd")
var story_row: HBoxContainer
var speech_box:PanelContainer
var story_portrait: Control
var panel_tween: Tween
var heading: Label
var body: RichTextLabel
var primary: Button
var secondary: Button
var pause_button: Button
var pause_overlay: Control
var controls: Control
var action_buttons: Dictionary = {}
var chapter_screen: Control

var terrain_layer:Node2D
var life_layer:Node2D
const Aul=preload("res://scripts/aul_layer.gd")
var aul_layer:Aul

func _layer(label:String,depth:int,renderer:Callable)->Node2D:
	var layer:=Node2D.new()
	layer.name=label
	layer.z_as_relative=false
	layer.z_index=depth
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	layer.draw.connect(renderer)
	add_child(layer)
	return layer

func _sync_layers()->void:
	var outdoor:=phase not in [Phase.TITLE,Phase.INTRO,Phase.OUTRO,Phase.ENCOUNTER] and not (chapter_number==5 and phase==Phase.CINEMATIC and victory_timer>=4.5)
	if not is_instance_valid(terrain_layer) or not is_instance_valid(life_layer):return
	terrain_layer.visible=outdoor
	life_layer.visible=outdoor and not (_boss_present() and chapter_number==3)
	scenic_parallax.visible=outdoor and not _boss_present()
	if is_instance_valid(aul_layer):
		aul_layer.visible=outdoor and (chapter_number==1 or absf(camera_x-8936)<2150)
		aul_layer.position.x=-roundf(camera_x)
		aul_layer.time=clock
		aul_layer.queue_redraw()
	terrain_layer.queue_redraw()
	life_layer.queue_redraw()

func _terrain()->void:
	var size:=get_viewport_rect().size
	var c:=terrain_layer
	art.background(c,camera_x,size,chapter_number,WORLD_END)
	weather.draw_sky(c,camera_x,clock,size.x)
	living_world.draw_sky(c,camera_x,clock,chapter_number,size.x)
	art.lakeside(c,stage.get("scenic_lakes",[]),camera_x,clock)
	living_world.draw_landscape(c,camera_x,clock,chapter_number,hero.x,size.x)
	art.ground(c,camera_x,size.x,FLOOR_Y,route_gaps,route_depths,stage.get("doors",[]))

func _ambient_life()->void:
	living_world.draw_life(life_layer,camera_x,clock,chapter_number,hero.x,get_viewport_rect().size.x)

func _ready() -> void:
	ledger=get_node("/root/BatyrProgress")
	gear=preload("res://scripts/orda/gear.gd").new(ledger)
	MAX_HP=7+gear.vitality
	hp=MAX_HP
	get_node("/root/VoiceCommands").action_requested.connect(_voice_action)
	qa_enabled = OS.has_feature("web") and OS.get_cmdline_user_args().has("--qa")
	stage = Chapters.stage(chapter_number)
	character_frames.hero_age=chapter_number
	# Authored scene nodes are the source of truth when an editable Layout exists.
	# Script-only fixtures and older scenes keep the original chapter defaults.
	var layout := get_node_or_null("Layout")
	if layout != null and layout.has_method("data"):
		stage.merge(layout.data(), true)
	living_world.configure_markers(get_node_or_null("AulLife"),chapter_number)
	WORLD_END = float(stage.get("world_end",WORLD_END))
	ARENA_START = float(stage.get("arena_start",ARENA_START))
	route_depths = Land.covered_trail(stage.get("ravines",[]),stage.get("doors",[]))
	route_rocks = stage.get("rocks", ROCKS).duplicate()
	yurt_spans = Land.yurt_clearance(stage.get("decor",[]),stage.get("doors",[]))
	route_platforms = stage.platforms.duplicate()
	route_gaps = stage.gaps.duplicate()
	route_charms = []
	route_supplies = stage.get("supplies", [])
	for name in ["yurt","grass_tuft","rock","heart","empty_heart","practice_dummy","secret_door","kumys"]:
		art._asset(name)
	CharacterFrames.Cast.sheet(CharacterFrames.Cast.hero_name(chapter_number))
	CharacterFrames.Cast.sheet("elder")
	art.landscape_chapter=chapter_number
	art._surface_strip(null,0,WORLD_END,FLOOR_Y,route_depths)
	boss_max_hp = stage.hp
	boar_hp = boss_max_hp
	if not _chapter_unlocked():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/campaign_map.tscn")
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	weather_tone = CanvasModulate.new()
	weather_tone.name = "WeatherTone"
	add_child(weather_tone)
	scenic_parallax=preload("res://scripts/visual_parallax.gd").new()
	scenic_parallax.chapter=chapter_number
	scenic_parallax.name="ScenicParallax"
	add_child(scenic_parallax)
	z_index=1
	terrain_layer=_layer("Terrain",-3,_terrain)
	if chapter_number<=2:
		aul_layer=Aul.new()
		aul_layer.name="Aul"
		aul_layer.build(chapter_number,stage.get("doors",[]))
		add_child(aul_layer)
	life_layer=_layer("BackgroundActors",1,_ambient_life)
	life_layer.show_behind_parent=true
	_sync_layers()
	audio = Sound.new()
	audio.chapter=chapter_number
	add_child(audio)
	audio.set_chapter(chapter_number)
	_load_progress()
	_build_ui()
	ui.layer=10
	var overlay:=CanvasLayer.new()
	overlay.layer=5
	add_child(overlay)
	exploration=load("res://scripts/exploration.gd").new()
	exploration.setup(self)
	overlay.add_child(exploration)
	_title()

func _exit_tree()->void:
	CharacterFrames.Cast.sheets.clear()

func _chapter_unlocked() -> bool:
	return true

func _return_title() -> void:
	_open_campaign_map()

func _open_campaign_map() -> void:
	paused = false
	_clear_input()
	if ResourceLoader.exists("res://scenes/campaign_map.tscn"):
		get_tree().call_deferred("change_scene_to_file", "res://scenes/campaign_map.tscn")
	else:
		_title()

func _load_progress() -> void:
	Chapters.import_first_trial()
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		completed = save.get_value("level%d" % chapter_number, "completed", false)
		best_time = save.get_value("level%d" % chapter_number, "best_time", 0.0)
		best_progress = clampf(float(save.get_value("level%d" % chapter_number,"best_progress",0.0)),0.0,1.0)
		if completed: best_progress=1.0
		var saved_deaths: Array = save.get_value("level%d" % chapter_number,"death_bins",[])
		if saved_deaths.size() == 12:
			death_bins = saved_deaths.duplicate()
		death_positions = []
		var saved_positions: Array = save.get_value("level%d" % chapter_number,"death_positions",[])
		for saved_position in saved_positions:
			if saved_position is float or saved_position is int:
				death_positions.append(clampf(float(saved_position),0.0,1.0))
		muted = save.get_value("settings", "muted", false)
	audio.enabled = not muted

func _save_progress() -> void:
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	save.set_value("level%d" % chapter_number, "completed", completed)
	save.set_value("level%d" % chapter_number, "best_time", best_time)
	save.set_value("level%d" % chapter_number, "best_progress", best_progress)
	save.set_value("level%d" % chapter_number, "death_bins", death_bins)
	save.set_value("level%d" % chapter_number, "death_positions", death_positions)
	save.set_value("settings", "muted", muted)
	if save.save(SAVE_PATH) != OK:
		_notice("Не удалось сохранить прогресс. Играть можно продолжить.")

func _title() -> void:
	phase = Phase.TITLE
	_clear_input()
	panel.hide()
	chapter_screen.configure(chapter_number, stage, completed, _time(best_time))
	chapter_screen.show()
	_refresh_ui()

func _label(size: int, color := Color("f4e6bf")) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("11232b"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(4)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color("f4e6bf"))
	button.add_theme_stylebox_override("normal", _style(Color("133d48"), Color("c79c53")))
	button.add_theme_stylebox_override("pressed", _style(Color("93682e"), Color("ffdda0")))
	button.add_theme_stylebox_override("hover", _style(Color("28616a"), Color("ffdda0")))
	return button

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	player_hud = preload("res://scripts/ui/player_hud.gd").new()
	player_hud.name = "PlayerHUD"
	player_hud.position = Vector2(18, 16)
	player_hud.size = Vector2(415, 64)
	player_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(player_hud)
	player_hud.setup(chapter_number)
	rival_hud=preload("res://scripts/ui/player_hud.gd").new()
	root.add_child(rival_hud)
	rival_hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	rival_hud.offset_left=-505
	rival_hud.offset_right=-90
	rival_hud.offset_top=16
	rival_hud.offset_bottom=80
	rival_hud.setup(chapter_number,true)
	fight_call=_label(62,Color("fff0c0"))
	root.add_child(fight_call)
	fight_call.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	fight_call.offset_left=-310
	fight_call.offset_right=310
	fight_call.offset_top=-120
	fight_call.offset_bottom=-32
	fight_call.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	fight_call.add_theme_constant_override("outline_size",6)
	fight_call.add_theme_color_override("font_outline_color",Color("30252b"))
	chapter_banner = preload("res://scripts/ui/chapter_banner.gd").new()
	chapter_banner.name = "ChapterBanner"
	chapter_banner.position = Vector2(475, 18)
	chapter_banner.size = Vector2(330, 62)
	chapter_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(chapter_banner)
	hud = _label(22)
	hud.position = Vector2(25, 18)
	root.add_child(hud)
	loot_label = _label(22)
	loot_label.position = Vector2(79, 75)
	root.add_child(loot_label)
	objective = _label(23)
	objective.position = Vector2(25, 58)
	root.add_child(objective)
	hint = _label(18, Color("f5d793"))
	hint.position = Vector2(25, 96)
	root.add_child(hint)
	boss_label = _label(20, Color("ffcc96"))
	boss_label.position = Vector2(690, 22)
	root.add_child(boss_label)
	banner = _label(24, Color("ffe8a1"))
	banner.position = Vector2(250, 146)
	banner.size = Vector2(780, 70)
	banner.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	banner.add_theme_font_size_override("font_size",20)
	banner.add_theme_constant_override("outline_size",5)
	banner.add_theme_color_override("font_outline_color", Color("122429"))
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(banner)
	pause_button = AttackButton.new()
	pause_button.action = "pause"
	pause_button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "focus"]:
		pause_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.position = Vector2(-94, 12)
	pause_button.size = Vector2(72, 72)
	pause_button.pressed.connect(_toggle_pause)
	root.add_child(pause_button)
	pause_overlay = preload("res://scripts/ui/level_pause.gd").new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(pause_overlay)
	pause_overlay.hide()
	pause_overlay.resume_requested.connect(_toggle_pause)
	pause_overlay.exit_requested.connect(func():
		_save_progress()
		_return_title())
	controls = Control.new()
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(controls)
	controls.add_child(stick)
	stick.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	stick.size = Vector2(210, 210)
	stick.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_add_action("power", Vector2(-231,-200),true)
	_add_action("jump", Vector2(-240,-100),true)
	_add_action("attack", Vector2(-123,-132),true)
	controls.resized.connect(_apply_control_layout)
	call_deferred("_apply_control_layout")
	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-380, -265)
	panel.size = Vector2(760, 530)
	panel.add_theme_stylebox_override("panel", _style(Color("102c38f5"), Color("c79c53")))
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	story_row = HBoxContainer.new()
	story_row.add_theme_constant_override("separation",18)
	column.add_child(story_row)
	story_portrait = preload("res://scripts/ui/story_portrait.gd").new()
	story_portrait.hide()
	story_row.add_child(story_portrait)
	speech_box=PanelContainer.new()
	speech_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	story_row.add_child(speech_box)
	var story_text := VBoxContainer.new()
	story_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_text.add_theme_constant_override("separation",8)
	speech_box.add_child(story_text)
	heading = _label(38,Color("f3c871"))
	heading.add_theme_font_override("font",ThemeDB.fallback_font)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_text.add_child(heading)
	body = RichTextLabel.new()
	body.bbcode_enabled = false
	body.fit_content = true
	body.scroll_active = false
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_font_size_override("normal_font_size",23)
	body.add_theme_font_size_override("bold_font_size",25)
	body.add_theme_font_size_override("italics_font_size",23)
	body.add_theme_constant_override("line_separation",5)
	body.add_theme_color_override("default_color",Color("f4e6bf"))
	body.add_theme_font_override("normal_font",ThemeDB.fallback_font)
	body.custom_minimum_size = Vector2(700, 275)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_text.add_child(body)
	primary = _button("Начать")
	primary.custom_minimum_size.y = 58
	primary.pressed.connect(_advance)
	column.add_child(primary)
	secondary = _button("Пропустить вступление")
	secondary.custom_minimum_size.y = 48
	secondary.pressed.connect(_secondary)
	column.add_child(secondary)
	npc_bubble = PanelContainer.new()
	npc_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	npc_bubble.size = Vector2(360, 112)
	npc_bubble.add_theme_stylebox_override("panel", _style(Color("132d35f5"), Color("dfbb76")))
	root.add_child(npc_bubble)
	npc_text = _label(19)
	npc_text.custom_minimum_size = Vector2(310, 75)
	npc_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	npc_bubble.add_child(npc_text)
	lesson_arrow = Line2D.new()
	lesson_arrow.width = 6
	lesson_arrow.default_color = Color("ffe394")
	ui.add_child(lesson_arrow)
	lesson_hint=_label(17,Color("ffdf9c"))
	lesson_hint.size=Vector2(220,54)
	lesson_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	lesson_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui.add_child(lesson_hint)
	chapter_screen = ChapterPresentation.new()
	chapter_screen.hide()
	root.add_child(chapter_screen)
	chapter_screen.start_requested.connect(_advance)

func _add_action(action: String, _offset: Vector2, _right_side: bool) -> void:
	var button: Button = AttackButton.new()
	button.action = action
	if action=="power":
		button.super_symbol = true
	button.focus_mode = Control.FOCUS_NONE
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 88)
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	button.size = Vector2(148, 148)
	button.button_down.connect(func():
		touch_actions[action] = true
		_queue_attack(action))
	button.button_up.connect(func(): touch_actions[action] = false)
	controls.add_child(button)
	action_buttons[action] = button

func _apply_control_layout() -> void:
	# Deferred layout may run after change_scene_to_packed detached the level.
	if not is_inside_tree() or not is_instance_valid(controls) or not is_instance_valid(stick):
		return
	var settings = get_node_or_null("/root/GameSettings")
	if not is_instance_valid(settings):
		return
	var area := controls.size
	if area.x <= 0.0 or area.y <= 0.0:
		area = get_viewport_rect().size
	stick.position = (area * settings.control_center("stick")).clamp(stick.size * 0.5, area - stick.size * 0.5) - stick.size * 0.5
	for action in action_buttons:
		if not is_instance_valid(action_buttons[action]):continue
		var button: Button = action_buttons[action]
		button.position = (area * settings.control_center(action)).clamp(button.size * 0.5, area - button.size * 0.5) - button.size * 0.5

func _show_panel(title: String, text: String, action: String) -> void:
	var story := phase in [Phase.INTRO,Phase.OUTRO,Phase.ENCOUNTER] or lesson_open
	var opponent := false
	if story:
		story_portrait.call("set_speaker","Ерасыл" if lesson_open else title,chapter_number)
		opponent = bool(story_portrait.call("is_opponent"))
		story_row.move_child(story_portrait,0 if opponent else 1)
		var style:=Style.button(Color("0b3e42f9"),Color("eab965"))
		style.content_margin_top=33
		style.content_margin_left=36
		style.content_margin_right=36
		style.content_margin_bottom=24
		speech_box.add_theme_stylebox_override("panel",style)
		panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		Style.type(heading,3 if tr(title).length()<=32 else 2)
		Style.type(primary)
		primary.size_flags_horizontal=Control.SIZE_SHRINK_END if opponent else Control.SIZE_SHRINK_BEGIN
		primary.custom_minimum_size=Vector2(762,62)
		primary.add_theme_stylebox_override("normal",Style.button(Color("edb75b"),Color("93562c")))
		primary.add_theme_color_override("font_color",Color("1d3030"))
	else:
		speech_box.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		panel.add_theme_stylebox_override("panel",_style(Color("102c38f5"),Color("c79c53")))
		heading.add_theme_font_override("font",ThemeDB.fallback_font)
		primary.size_flags_horizontal=Control.SIZE_FILL
		primary.custom_minimum_size=Vector2(0,58)
		primary.add_theme_stylebox_override("normal",_style(Color("133d48"),Color("c79c53")))
		primary.add_theme_color_override("font_color",Color("f4e6bf"))
	story_portrait.visible = story
	body.custom_minimum_size = Vector2(690,140) if story else Vector2(700,275)
	panel.offset_left = -542 if story else -380
	panel.offset_right = 542 if story else 380
	panel.offset_top = -154 if story else -265
	panel.offset_bottom = 235 if story else 265
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if story else HORIZONTAL_ALIGNMENT_CENTER
	if not story:heading.add_theme_font_size_override("font_size",38)
	heading.add_theme_color_override("font_color",Color("ffcf76") if story else Color("f3c871"))
	heading.add_theme_constant_override("shadow_offset_x",0 if story else 2)
	heading.add_theme_constant_override("shadow_offset_y",0 if story else 2)
	body.add_theme_font_size_override("normal_font_size",24 if story else 23)
	body.add_theme_font_size_override("bold_font_size",21 if story else 23)
	body.add_theme_font_size_override("italics_font_size",21 if story else 23)
	_clear_input()
	if is_instance_valid(chapter_screen):
		chapter_screen.hide()
	heading.text = tr(title)
	body.text = tr(text)
	primary.text = tr(action)
	panel.show()
	if story and not lesson_open:
		scale=Vector2.ONE
		position=Vector2.ZERO
	_sync_layers()
	queue_redraw()
	if is_instance_valid(panel_tween): panel_tween.kill()
	if story:
		var destination_left := panel.offset_left
		var destination_right := panel.offset_right
		var slide := 72.0 if opponent else -72.0
		panel.offset_left += slide
		panel.offset_right += slide
		panel.modulate.a = 0.0
		panel_tween = create_tween().set_parallel(true)
		panel_tween.tween_property(panel,"offset_left",destination_left,0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		panel_tween.tween_property(panel,"offset_right",destination_right,0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		panel_tween.tween_property(panel,"modulate:a",1.0,0.20)
	else:
		panel.modulate.a = 1.0
	secondary.visible = phase in [Phase.WON, Phase.LOST] or paused
	secondary.text = tr("Карта пути") if phase in [Phase.WON,Phase.LOST] or paused else tr("Пропустить вступление")

func _advance() -> void:
	if paused:
		_toggle_pause()
		return
	if lesson_open:
		lesson_open = false
		lesson_arrow.hide()
		panel.hide()
		_clear_input()
		_refresh_ui()
		return
	if phase == Phase.TITLE:
		_restart(false)
		phase = Phase.INTRO
		dialog_index = 0
		_show_dialog(INTRO)
	elif phase == Phase.INTRO:
		dialog_index += 1
		if dialog_index < INTRO.size():
			_show_dialog(INTRO)
		else:
			phase = Phase.EXPLORE
			panel.hide()
			banner_timer = 0
	elif phase == Phase.ENCOUNTER:
		phase = Phase.FIGHT
		boar_state = "approach"
		panel.hide()
		_begin_faceoff()
	elif phase == Phase.OUTRO:
		dialog_index += 1
		if dialog_index < OUTRO.size():
			_show_dialog(OUTRO)
		else:
			phase = Phase.WON
			_show_results()
	elif phase == Phase.WON:
		_open_campaign_map()
	elif phase == Phase.LOST:
		_retry()
	_refresh_ui()

func _secondary() -> void:
	if phase == Phase.INTRO:
		phase = Phase.EXPLORE
		panel.hide()
		_clear_input()
	elif phase == Phase.WON:
		_return_title()
	else:
		_return_title()
		return
	_refresh_ui()

func _retry() -> void:
	if checkpoint:
		_restart(true)
	else:
		var kept_loot := collected.duplicate()
		var kept_deaths := deaths
		var kept_elapsed := elapsed
		_restart(false)
		collected = kept_loot
		deaths = kept_deaths
		elapsed = kept_elapsed

func _show_dialog(lines: Array) -> void:
	_show_panel(lines[dialog_index][0], lines[dialog_index][1], "Продолжить" if phase == Phase.INTRO else "Далее")

func _restart(at_encounter: bool) -> void:
	if not at_encounter:
		guard_attempts=0
		chapter_bonus=-1
	audio.start_score()
	_reset_stride()
	countdown=0.0
	lens=1.0
	scale=Vector2.ONE
	position=Vector2.ZERO
	death_at=-1.0
	victory_timer=-1.0
	horse_event=-1.0
	horse_fled=false
	herd_contact_at=-1.0
	charge_speed=0.0
	position.y=0
	camera_y=0
	chapter_screen.hide()
	hero = Vector2(checkpoint_x, checkpoint_y) if at_encounter else stage.get("hero_spawn", Vector2(180, FLOOR_Y))
	boar = stage.get("boss_spawn", Vector2(4680, FLOOR_Y))
	hp = MAX_HP
	grounded = true
	landing_timer = 0
	swing_hits.clear()
	attack_buffer = 0
	combo_step = 0
	combo_deadline = 0.0
	hitstop_left = 0.0
	heal_timer = 0
	footstep_timer = 0
	ground_marks.clear()
	boss_chain = 0
	boss_combo_left = 0
	boss_attack_start = boar.x
	boss_attack_target = boar.x
	boar_facing = -1
	charge_direction = -1
	boar_hp = boss_max_hp
	boar_state = "approach"
	boar_timer = 0
	vertical_speed = 0
	facing = 1
	attack_timer = 0
	air_kick=false
	elder_started_at=0.0
	elder_intro=1.35 if chapter_number==1 and not at_encounter else 0.0
	drink_time=0.0
	super_delay=0.0
	super_charge_hits=0
	super_timer = 0
	empowered = false
	super_used = false
	dodge_timer = 0
	dodge_cooldown = 0
	invulnerable = 0
	shake = 0
	hit_flash = 0
	if not at_encounter:
		defeated_enemies.clear()
		found_tracks.clear()
		npc_passed = false
		training_stage = 0
		run_distance = 0
		lesson_open = false
		route_platforms = stage.platforms.duplicate()
		attack_count = 0
		collected.clear()
		collected_supplies.clear()
		herbs = [false, false]
		dummy_hp = 3
		checkpoint = false
		checkpoint_x=180
		checkpoint_y=FLOOR_Y
		elapsed = 0
		deaths = 0
		damage_taken = 0
		tutorial = {"move": false, "jump": false, "attack": false, "run": false}
	particles.clear()
	if is_instance_valid(exploration) and not at_encounter:
		exploration.reset()
	phase = Phase.FIGHT if at_encounter and checkpoint_x>=ARENA_START else Phase.EXPLORE
	if at_encounter:
		horse_fled=checkpoint_x>=ARENA_START
		horse_event=6.0 if horse_fled else -1.0
	paused = false
	_clear_input()
	panel.hide()
	camera_x = clampf(hero.x - 430, 0, WORLD_END - 1280)
	_refresh_ui()

func _clear_input() -> void:
	stick.release()
	touch_actions.clear()
	screen_touches.clear()
	keys.clear()
	previous.clear()
	attack_buffer = 0.0

func _toggle_pause() -> void:
	if lesson_open: return
	if phase not in [Phase.EXPLORE, Phase.FIGHT]:
		return
	paused = not paused
	_clear_input()
	if paused:
		best_progress=maxf(best_progress,_level_progress())
		_save_progress()
		pause_overlay.set_data(_level_progress(),best_progress)
		pause_overlay.show()
		pause_overlay.get_parent().move_child(pause_overlay,pause_overlay.get_parent().get_child_count()-1)
	else:
		pause_overlay.hide()
	_refresh_ui()

func _level_progress() -> float:
	var start_x:float=stage.get("hero_spawn",Vector2(180,FLOOR_Y)).x
	return clampf((hero.x-start_x)/maxf(1.0,WORLD_END-start_x),0.0,1.0)

func _record_death() -> void:
	var point:=_level_progress()
	var bin:=clampi(floori(point*12.0),0,11)
	death_bins[bin]=int(death_bins[bin])+1
	death_positions.append(point)
	best_progress=maxf(best_progress,point)
	_save_progress()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(panel) and not paused:
		_toggle_pause()

func _input(event: InputEvent) -> void:
	if paused and is_instance_valid(pause_overlay) and pause_overlay.visible:
		var pointer_press:bool=event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
		if pointer_press:
			var local_point:Vector2=event.position-pause_overlay.get_global_rect().position
			if pause_overlay.handle_pointer(local_point):
				get_viewport().set_input_as_handled()
				return
	if not controls.visible:
		if event is InputEventScreenTouch and not event.pressed:
			stick.track(event.index,event.position,false,false)
			screen_touches.erase(event.index)
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
			stick.track(-2,event.position,false,false)
	if controls.visible:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			var start:bool=event is InputEventScreenTouch and event.pressed
			var down:bool=not (event is InputEventScreenTouch and not event.pressed)
			if stick.track(event.index,event.position,down,start):
				get_viewport().set_input_as_handled()
				return
			if start:
				for action in action_buttons:
					var button:Button=action_buttons[action]
					if button.visible and button.get_global_rect().has_point(event.position):
						screen_touches[event.index]=action
						_queue_attack(action)
						break
			if screen_touches.has(event.index):
				if not down: screen_touches.erase(event.index)
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if stick.track(-2,event.position,event.pressed,event.pressed):
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventMouseMotion and stick.owner_id==-2:
			stick.track(-2,event.position,true,false)
			return
	if event is InputEventKey:
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if event.echo:
			return
		if event.pressed:
			if code == KEY_ESCAPE:
				_toggle_pause()
			elif code == KEY_ENTER and (panel.visible or phase == Phase.TITLE):
				_advance()
		if code in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT, KEY_SPACE, KEY_J, KEY_G, KEY_K, KEY_L]:
			keys[code] = event.pressed
			if event.pressed and code in [KEY_J,KEY_G]:
				_queue_attack("attack")

func _queue_attack(action: String) -> void:
	if action=="attack" and (exploration.room_grounded if exploration.inside else grounded) and _control_unlocked(action) and not paused and not lesson_open and phase in [Phase.EXPLORE,Phase.FIGHT]:
		attack_buffer = 0.34

func _voice_action(action: String) -> void:
	if action == "pause":
		_toggle_pause()
	elif action == "attack":
		_queue_attack("attack")
	elif action in ["jump", "power"] and not paused and phase in [Phase.EXPLORE, Phase.FIGHT]:
		var code := KEY_SPACE if action == "jump" else KEY_L
		keys[code] = true
		await get_tree().create_timer(0.16).timeout
		if is_inside_tree(): keys[code] = false

func _held(action: String) -> bool:
	if not _control_unlocked(action):
		return false
	if action=="left" and stick.displacement.x < -0.18: return true
	if action=="right" and stick.displacement.x > 0.18: return true
	if action=="run" and absf(stick.displacement.x) >= 0.95: return true
	if screen_touches.values().has(action) or touch_actions.get(action, false):
		return true
	var bindings := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "jump": [KEY_SPACE], "attack": [KEY_J, KEY_G], "run": [KEY_K], "power": [KEY_L]}
	for key in bindings[action]:
		if keys.get(key, false):
			return true
	return false

func _movement_axis() -> float:
	if stick.owner_id != -1:
		var tilt := stick.displacement.x
		if absf(tilt) <= 0.18:
			return 0.0
		return signf(tilt) * lerpf(0.55, 1.0, clampf((absf(tilt) - 0.18) / 0.77, 0.0, 1.0))
	return float(_held("right")) - float(_held("left"))

func _reset_stride() -> void:
	stride_moving = false
	stride_sprinting = false
	run_clock = 0.0

func _wants_to_sprint(movement: float) -> bool:
	return movement != 0.0 and _held("run") and not air_kick

func _step_stride(_delta: float, distance: float, _sprinting: bool, on_ground: bool) -> void:
	if not is_finite(distance):
		_reset_stride()
		return
	stride_moving = on_ground and distance > 0.1
	stride_sprinting = _sprinting
	if not on_ground:
		return
	if stride_moving:
		var mounted: bool = _is_mounted() and not _in_room()
		var stride_length := 140.0 if mounted else 114.0
		if chapter_number == 2 and not mounted:
			stride_length = 114.0 if _sprinting else 90.0
		if chapter_number == 1 and not mounted:
			stride_length = 72.0 if _sprinting else 60.0
		run_clock = fposmod(run_clock + distance / stride_length, 1.0)

func _stride_frame() -> int:
	return floori(run_clock * 6.0)

func _air_frame(speed: float, takeoff: float) -> int:
	return clampi(floori((speed + takeoff) * 3.0 / takeoff), 0, 5)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(exploration) or not hero.is_finite():
		return
	var previous_boar:=boar.x
	if not paused:
		clock += delta
		weather.tick(delta,clock,chapter_number,hero.x,ARENA_START)
		if is_instance_valid(weather_tone):
			weather_tone.color = weather.light if phase in [Phase.EXPLORE, Phase.FIGHT, Phase.CINEMATIC] else Color.WHITE
		living_world.wind_strength = weather.wind_strength
		if phase in [Phase.EXPLORE, Phase.FIGHT]:
			living_world.tick(clock, hero.x, chapter_number, audio)
		if phase==Phase.CINEMATIC:
			_tick_cinematic(delta)
		banner_timer = maxf(0, banner_timer - delta)
		hitstop_left = maxf(0.0,hitstop_left-delta)
		if phase in [Phase.EXPLORE, Phase.FIGHT] and hitstop_left <= 0.0:
			_tick(delta)
		boar_stride=fposmod(boar_stride+absf(boar.x-previous_boar)*6/137.0,6.0)
		_tick_particles(delta)
		shake = move_toward(shake, 0, delta * 35)
		hit_flash = maxf(0, hit_flash - delta)
	var approach := chapter_number==1 and phase==Phase.CINEMATIC and victory_timer<0
	var focus_x:float=hero.x
	var cinematic_camera_end := WORLD_END - 980.0 if chapter_number==2 and phase==Phase.CINEMATIC and victory_timer>=0 else WORLD_END - 1280.0
	var target := clampf(focus_x - 430, 0, cinematic_camera_end)
	if approach:
		var herd_focus:float=(boar.x+_herd_start())*0.5
		var handoff:=smoothstep(0.3,2.0,horse_event-herd_contact_at) if horse_fled else 0.0
		target=clampf(lerpf(herd_focus,(hero.x+boar.x)*0.5,handoff)-get_viewport_rect().size.x*0.5,0,WORLD_END-1280)
	var closing_shot:=chapter_number==1 and phase==Phase.CINEMATIC and victory_timer>=0
	if _boss_present():
		target=clampf((hero.x+boar.x)*0.5-get_viewport_rect().size.x*0.5,0,WORLD_END-1280)
	elif closing_shot and victory_timer<FINISH_CAMERA_STOP:
		target=clampf(hero.x+victory_face*52.0-640.0,0,WORLD_END-1280)
	elif closing_shot or (chapter_number==5 and phase==Phase.CINEMATIC and victory_timer>=0):
		target=camera_x
	camera_x = lerpf(camera_x, target, minf(1, delta * 5))
	scenic_parallax.scroll_offset=Vector2(roundf(-camera_x*0.28),0.0)
	scenic_parallax.animate(clock)
	if closing_shot and victory_timer<FINISH_CAMERA_STOP:
		camera_y=lerpf(camera_y,(hero.y-FLOOR_Y)*.42,1.0-exp(-delta*8))
	elif not closing_shot:
		camera_y = move_toward(camera_y,maxf(0,hero.y-FLOOR_Y) if phase in [Phase.EXPLORE,Phase.FIGHT] else 0,delta*300)
	var arena := _boss_present()
	var desired_zoom := clampf(1000.0 / maxf(1.0,absf(hero.x-boar.x)+180.0),1.0,1.4) if arena else 1.0
	if closing_shot:
		desired_zoom=1.25 if victory_timer<FINISH_CAMERA_STOP else lens
	lens=lerpf(lens,desired_zoom,1.0-exp(-delta*4.5))
	scale=Vector2.ONE*lens
	var pivot:=get_viewport_rect().size.x*0.5
	position=Vector2(pivot*(1.0-lens),(FLOOR_Y-120)*(1.0-lens)-camera_y*lens)
	if phase in [Phase.INTRO,Phase.ENCOUNTER,Phase.OUTRO]:
		position=Vector2.ZERO
		scale=Vector2.ONE
	elif shake>0.0: position+=(Vector2(sin(clock*70),cos(clock*53))*shake*.54).round()
	_sync_layers()
	if lesson_open:
		lesson_arrow.position.y=sin(clock*6)*5
	_refresh_ui()
	if qa_enabled:
		var state := {"phase": Phase.keys()[phase], "x": hero.x, "y": hero.y, "hp": hp, "boar_x": boar.x, "boar_hp": boar_hp, "boar_state": boar_state, "boar_timer": boar_timer, "facing": facing, "collected": collected.size(), "paused": paused, "elapsed": elapsed, "completed": completed, "best_time": best_time}
		JavaScriptBridge.eval("window.__qabanbayState=" + JSON.stringify(state), true)
	queue_redraw()

func _boss_present() -> bool:
	return chapter_number==1 and phase==Phase.FIGHT and boar_hp>0

func _begin_faceoff() -> void:
	countdown=3.2
	_clear_input()
	audio.play("tutorial")

func _counting_in(dt: float) -> bool:
	if countdown<=0.0: return false
	var beat:=ceili(countdown/0.8)
	countdown=maxf(0.0,countdown-dt)
	if ceili(countdown/0.8)<beat and countdown>0.0: audio.play("charge" if countdown<=0.81 else "tutorial")
	return true

func _tick(delta: float) -> void:
	if phase not in [Phase.EXPLORE, Phase.FIGHT] or paused:
		return
	if _advance_drink(delta): return
	super_delay=maxf(0,super_delay-delta)
	if elder_intro>0.0:
		elder_intro=maxf(0.0,elder_intro-delta)
		elapsed+=delta
		return
	if is_instance_valid(exploration) and exploration.step(delta):
		return
	_tutorial_step()
	if lesson_open: return
	elapsed += delta
	if hp < MAX_HP:
		heal_timer += delta
		if heal_timer >= 5.0:
			hp = mini(MAX_HP, hp + 1)
			heal_timer = 0
			audio.play("heal")
			_burst(hero - Vector2(0, 55), Color("a4df88"), 7)
	else:
		heal_timer = 0
	footstep_timer = maxf(0, footstep_timer - delta)
	grounded = _supported(hero)
	landing_timer = maxf(0, landing_timer - delta)
	attack_buffer = maxf(0, attack_buffer - delta)
	if _held("attack") and not previous.get("attack", false):
		attack_buffer = maxf(attack_buffer,0.34)
	attack_timer = maxf(0, attack_timer - delta)
	super_timer = maxf(0, super_timer - delta)
	dodge_timer = maxf(0, dodge_timer - delta)
	dodge_cooldown = maxf(0, dodge_cooldown - delta)
	invulnerable = maxf(0, invulnerable - delta)
	var movement := _movement_axis()
	if movement != 0 and dodge_timer <= 0:
		facing = signf(movement)
		tutorial.move = true
	if _held("jump") and not previous.get("jump", false) and grounded and attack_timer<=0.0:
		vertical_speed = -(530.0 if chapter_number==2 else HORSE_JUMP) if _is_mounted() else -FOOT_JUMP
		tutorial.jump = true
		audio.play("jump")
	var sprinting := _wants_to_sprint(movement)
	if sprinting:
		tutorial.run = true
	if int(elapsed/13.0)>int((elapsed-delta)/13.0):
		audio.play("bird")
	var old_x := hero.x
	if elder_started_at<0 and hero.x>335:elder_started_at=elapsed
	var speed := RUN_SPEED if sprinting else SPEED
	if chapter_number == 1:
		speed = 205.0 if sprinting else 150.0
	if _is_mounted():
		speed = 315.0 if sprinting else 235.0
	if hero.y > FLOOR_Y + 8 and _in_shallows(hero.x):
		speed *= 0.55
	var horizontal_speed := movement * speed
	_move_hero(delta, horizontal_speed)
	if not grounded:
		attack_timer=0.0
		attack_buffer=0.0
		super_timer=0.0
	_step_stride(delta, absf(hero.x - old_x), sprinting, grounded)
	if is_instance_valid(exploration):
		exploration.after_motion(old_x)
		if exploration.inside or exploration.bounce>0 or exploration.collapsing:return
	if phase == Phase.LOST:
		return
	if grounded and absf(hero.x - old_x) > 0.1 and dodge_timer <= 0 and footstep_timer <= 0:
		_ground_step(sprinting)
	if attack_timer <= 0:
		if _held("power") and super_charge_hits>=SUPER_REQUIRED_HITS and grounded:
			_attack(true)
		elif (_held("attack") or attack_buffer > 0) and (grounded or _is_mounted()):
			_attack()
			attack_buffer = 0
	_resolve_attack()
	if grounded and air_kick:
		_burst(hero-Vector2(0,3),Color("c8ad7c"),6)
		attack_timer=0
		air_kick=false
	if lesson_open and _held(lesson_target):
		lesson_open=false
		lesson_arrow.hide()
	if chapter_number==1 and training_stage<6:
		if training_stage==2:
			hero.x=minf(hero.x,1200.0)
		if training_stage==3 and dummy_hp>0:
			hero.x = minf(hero.x,1345)
		_tutorial_step()
	if hero.x > _elder_x() + 75:
		npc_passed = true
	for action in ["jump", "run", "attack"]:
		previous[action] = _held(action)
	_pickups()
	for point in stage.get("checkpoints",[]):
		if hero.x>=point and hero.x<point+130 and grounded and point>checkpoint_x:
			checkpoint=true
			checkpoint_x=point
			checkpoint_y=hero.y
			_notice("Каменный ориентир · путь сохранён")
			audio.play("pickup")
	if chapter_number==1 and grounded and _floor_exists(hero.x) and hero.x>ARENA_START-650 and checkpoint_x<ARENA_START:
		checkpoint = true
		checkpoint_x=ARENA_START+80
		_notice("Впереди табун")
		audio.play("pickup")
	if chapter_number==1 and phase==Phase.EXPLORE and hero.x>=ARENA_START-420 and horse_event<0 and _route_clear():
		horse_event=0.0
		phase=Phase.CINEMATIC
		_clear_input()
		_notice("Кабан атакует табун!")
	if chapter_number == 1 and phase == Phase.FIGHT:
		_tick_boar(delta)

func _route_clear()->bool:
	return true

func _pickups() -> void:
	if chapter_number==1 and training_stage>=6:
		for i in range(herd_tracks.size()):
			if not found_tracks.has(i) and absf(hero.x-herd_tracks[i])<86 and grounded:
				found_tracks[i]=true
				_notice(HERD_CLUES[mini(i,HERD_CLUES.size()-1)])
				audio.play("tutorial")
	for index in range(route_supplies.size()):
		if collected_supplies.has(index):
			continue
		var at: Vector2 = route_supplies[index]
		if not grounded or absf(hero.x - at.x) > 30.0 or absf(hero.y - at.y) > 24.0:
			continue
		collected_supplies[index] = true
		_start_drink(1)
		_burst(at - Vector2(0, 28), Color("#8ed3bd"), 9)
		break

func _start_drink(restore:int) -> void:
	drink_time=0.85
	drink_heal=restore
	stride_moving=false
	attack_timer=0
	if not exploration.inside or exploration.room.kind!="passage":_clear_input()

func _advance_drink(dt:float) -> bool:
	if drink_time<=0: return false
	drink_time=maxf(0,drink_time-dt)
	if drink_time<=0:
		hp=mini(MAX_HP,hp+drink_heal)
		heal_timer=0
		audio.play("heal")
	if exploration.inside: exploration.queue_redraw()
	return true

func _is_mounted() -> bool:
	return chapter_number in [2,3]

func _attack(power: bool = false) -> void:
	var on_floor:bool=exploration.room_grounded if exploration.inside else grounded and vertical_speed>=0.0
	if not on_floor or drink_time>0.0 or attack_timer>0.0 or (power and super_charge_hits<SUPER_REQUIRED_HITS): return
	empowered=power
	air_kick=false
	if power:
		combo_step=0
	elif attack_buffer<=0.0 and not _held("attack"):
		combo_step=1
		combo_deadline=0.0
	else:
		combo_step=combo_step%3+1 if clock<=combo_deadline else 1
		combo_deadline=clock+0.68
	attack_timer = 0.30
	if power:
		super_used = true
		super_charge_hits=0
		super_delay=0.0
		super_timer = SUPER_EFFECT_TIME
		audio.play("charge")
		shake = 5
	attack_count += 1
	swing_hits.clear()
	tutorial.attack = true
	attack_landed = false
	audio.play("spear")

func _strike_damage() -> int:
	return (SUPER_DAMAGE if empowered else 2 if combo_step==3 else 1)+gear.damage

func _register_normal_hit() -> void:
	if not empowered:
		super_charge_hits=mini(SUPER_REQUIRED_HITS,super_charge_hits+1)

func _weapon_rect() -> Rect2:
	if air_kick:return Rect2(hero.x-38,minf(dive_previous_y,hero.y)-5,76,absf(hero.y-dive_previous_y)+65)
	var reach := 175.0 if _is_mounted() else 150.0
	if chapter_number == 1 and not _is_mounted():
		reach = 100.0
	var height := 156.0 if _is_mounted() else 101.0
	return Rect2(hero.x + (0.0 if facing > 0 else -reach), hero.y-height, reach, height)

func _can_hit(target: Rect2, key: String) -> bool:
	var active:=attack_timer<=0.15 and attack_timer>=0.055 if empowered else attack_timer<=0.24 and attack_timer>=0.06
	if chapter_number == 1:
		active = attack_timer <= 0.15 and attack_timer >= 0.055
	elif chapter_number == 2 and _is_mounted():
		# The hit lands during the visible mounted jab, after the windup.
		active = attack_timer <= 0.15 and attack_timer >= 0.09
	return active and grounded and not swing_hits.has(key) and _weapon_rect().intersects(target)

func _resolve_attack() -> void:
	if attack_timer <= 0 or phase not in [Phase.EXPLORE, Phase.FIGHT]:
		return
	if dummy_hp > 0 and _can_hit(Rect2(1385, FLOOR_Y - 100, 50, 100), "dummy"):
		dummy_hp -= 1
		swing_hits.dummy = true
		attack_landed = true
		_burst(Vector2(1410, FLOOR_Y - 70), Color("cfb77a"), 9)
		audio.play("hit")
		hitstop_left=0.045
		if dummy_hp == 0:
			_notice("Три точных удара! Продолжай путь.")
			audio.play("break")
	if phase == Phase.FIGHT and boar_hp > 0 and _can_hit(Rect2(boar.x - 88, FLOOR_Y - 130, 176, 130), "boss"):
		swing_hits.boss = true
		boar_hp = maxi(0, boar_hp - (mini(_strike_damage(),maxi(0,boar_hp-1)) if empowered else _strike_damage()))
		attack_landed = true
		if not empowered:
			_register_normal_hit()
		hit_flash = 0.16
		shake = 8 if empowered else 3
		hitstop_left=0.07 if combo_step==3 or empowered else 0.045
		if boar_state == "recover":
			boar_state = "stagger"
			boar_timer = 0.28
		if boar_hp <= 0:
			_win()
		else:
			_burst(boar - Vector2(0, 60), Color("ffdb8f"), 12)
			audio.play("hit")

func _solids() -> Array:
	return route_platforms

func _floor_at(x:float) -> float:
	return preload("res://scripts/landform.gd").surface(x,route_depths,FLOOR_Y)

func _floor_exists(x:float) -> bool:
	return _floor_at(x)<10000

func _in_shallows(x: float) -> bool:
	for basin in route_depths:
		if basin.get("water",false) and basin.depth>0 and x>basin.span.x and x<basin.span.y:
			return true
	return false

func _supported(at: Vector2) -> bool:
	if absf(at.y - _floor_at(at.x)) < 0.5:
		return true
	for solid in route_platforms:
		if absf(at.y - solid.position.y) < 0.5 and at.x + 17 > solid.position.x and at.x - 17 < solid.end.x:
			return true
	return false

func _move_hero(delta:float,horizontal_speed:float)->void:
	dive_previous_y=hero.y
	var distance:=maxf(absf(horizontal_speed),absf(vertical_speed)+GRAVITY*delta)*delta
	var steps:=clampi(ceili(distance/8.0),1,64)
	for i in range(steps):
		_move_hero_step(delta/steps,horizontal_speed*(0.35 if air_kick else 1.0))
		if phase==Phase.LOST:break

func _move_hero_step(delta: float, horizontal_speed: float) -> void:
	var old := hero
	var next_x := clampf(hero.x + horizontal_speed * delta, ARENA_START + 40 if phase == Phase.FIGHT else 50, WORLD_END - 80)
	var old_floor:=_floor_at(old.x)
	if old_floor<10000 and old.y>old_floor+0.1:
		old.y=old_floor
		hero.y=old_floor
		vertical_speed=0
		grounded=true
	# The terrain is solid below its surface, including the inside of both banks.
	var side:=signf(horizontal_speed)
	if side!=0 and not (grounded and vertical_speed>=0):
		var allowance:=0.2
		if _floor_at(next_x+side*16)<old.y-allowance:
			var safe_x:=old.x
			var blocked_x:=next_x
			for scan in range(10):
				var mid:float=(safe_x+blocked_x)*0.5
				if _floor_at(mid+side*16)>=old.y-allowance:safe_x=mid
				else:blocked_x=mid
			next_x=safe_x
	hero.x = next_x
	vertical_speed += GRAVITY * delta
	var next_y := hero.y + vertical_speed * delta
	var terrain_y:=_floor_at(hero.x)
	var ground_follow:=grounded and vertical_speed>=0 and absf(terrain_y-old.y)<18
	if ground_follow:
		next_y=terrain_y
		vertical_speed=0
	var landing_y := _floor_at(hero.x)
	var landed_rock: Rect2 = Rect2()
	for solid in _solids():
		if hero.x + 17 <= solid.position.x or hero.x - 17 >= solid.end.x:
			continue
		if vertical_speed >= 0 and old.y <= solid.position.y + 0.1 and next_y >= solid.position.y:
			if solid.position.y < landing_y:
				landing_y = solid.position.y
				landed_rock = solid if route_rocks.has(solid) else Rect2()
		elif not route_platforms.has(solid) and vertical_speed < 0 and old.y - 96 >= solid.end.y - 0.1 and next_y - 96 < solid.end.y:
			next_y = solid.end.y + 96
			vertical_speed = 0
	var was_grounded := grounded
	grounded = false
	if vertical_speed >= 0 and old.y <= landing_y + 0.1 and next_y >= landing_y:
		next_y = landing_y
		vertical_speed = 0
		grounded = true
		if landed_rock.size.x>0:
			grounded = false
			var slide := signf(hero.x-landed_rock.get_center().x)
			if absf(horizontal_speed)>1:
				slide = signf(horizontal_speed)
			if slide==0:
				slide = -facing
			hero.x += slide*maxf(absf(horizontal_speed),180)*delta
		if not was_grounded and landing_timer<=0:
			landing_timer = 0.12
			audio.play("platform" if route_platforms.any(func(platform): return absf(platform.position.y-next_y)<1) else "land")
	if ground_follow and vertical_speed==0:grounded=true
	hero.y = next_y
	if hero.y > FLOOR_Y + 450:
		hp = 0
		deaths += 1
		_record_death()
		phase = Phase.LOST
		audio.play("hurt")
		_show_panel("Овраг", "Разбегись и прыгни у края. Из глубокого оврага можно подняться по склону.\n\nНайденные припасы сохранятся.", "Повторить путь")

func _decor_clear(x: float, half_width: float = 20.0) -> bool:
	for gap in route_gaps:
		if x + half_width > gap.x and x - half_width < gap.y:
			return false
	return true

func _elder_x() -> float:
	var home:float=stage.get("elder_x",390.0)
	return home-70*smoothstep(0,1,clampf((elapsed-elder_started_at)/1.35,0,1)) if elder_started_at>=0 else home

func _draw_layout_decor() -> bool:
	for x in stage.get("checkpoints",[]):
		if x>=camera_x-50 and x<=camera_x+get_viewport_rect().size.x+50:
			art.cairn(self,Vector2(x-camera_x,_floor_at(x)),x<=checkpoint_x,clock)
	for index in range(route_supplies.size()):
		if not collected_supplies.has(index):
			art.supply(self, route_supplies[index] - Vector2(camera_x, 0), clock)
	if not stage.has("decor"):
		return false
	for entry in stage.decor:
		if entry.name=="yurt": continue
		if chapter_number==1 and entry.at.x<2040 and entry.name in ["tree","willow","poplar","rock","fence"]:continue
		if chapter_number==2 and absf(entry.at.x-8936.0)<825.0:continue
		var at: Vector2 = entry.at
		if at.x<camera_x-500 or at.x>camera_x+1800:
			continue
		if entry.name in ["rock","tree","poplar","dead_tree"] and not Land.clear_of_yurts(at.x,entry.size.x*0.5,yurt_spans):
			continue
		if entry.name not in ["banner","crate","tumbleweed"] and (int(entry.get("platform",-1))>=0 or _decor_clear(at.x, float(entry.get("clearance", entry.size.x * 0.5)))):
			at.y = _floor_at(at.x)
			var support:int=int(entry.get("platform",-1))
			if support>=0 and support<route_platforms.size():
				at=route_platforms[support].position+Vector2(entry.get("offset",0.0),0)
			art.prop(self, entry.name, at - Vector2(camera_x, 0), entry.size, Color.WHITE, clock, entry.at.x)
	return true

func _draw_scenic_rocks() -> void:
	for rock in route_rocks:
		var x: float = rock.get_center().x
		if x<camera_x-160 or x>camera_x+1440:
			continue
		if (chapter_number==2 and absf(x-8936)<1024) or (chapter_number==1 and x<2040):continue
		if Land.clear_of_yurts(x,rock.size.x*0.5,yurt_spans):
			art.scenic_rock(self,rock,camera_x,_floor_at(x))

func _in_room() -> bool:
	return is_instance_valid(exploration) and exploration.inside

func _ground_step(sprinting: bool) -> void:
	if not hero.is_finite() or _in_room() or not grounded:
		return
	var mounted := _is_mounted()
	if is_instance_valid(audio):
		audio.play("hoof" if mounted else "step")
	_leave_ground_mark(hero.x, hero.y, mounted)
	footstep_timer = (0.30 if sprinting else 0.41) if mounted else (0.19 if sprinting else 0.29)
	if sprinting and mounted:
		_hoof_dust(hero,facing)
	elif sprinting or chapter_number >= 4:
		_burst(hero - Vector2(facing * 13, 3), Color("#c8ad7c"), 3)

func _leave_ground_mark(world_x: float, floor_y: float, mounted: bool) -> void:
	if not is_finite(world_x) or not is_finite(floor_y) or floor_y > FLOOR_Y + 350.0:
		return
	while not ground_marks.is_empty() and (clock - float(ground_marks[0].at) > 13.0 or ground_marks.size() >= 96):
		ground_marks.pop_front()
	var side := 0 if ground_marks.is_empty() else 1 - int(ground_marks.back().side)
	ground_marks.append({"x":roundf(world_x),"y":roundf(floor_y),"at":clock,"mounted":mounted,"side":side})

func _draw_ground_marks() -> void:
	for mark in ground_marks:
		var x:float=float(mark.x)-camera_x
		if x < -30.0 or x > get_viewport_rect().size.x+30.0:
			continue
		var age:float=clock-float(mark.at)
		if age >= 13.0:
			continue
		var ink:=Color(0.23,0.17,0.12,0.45*(1.0-age/13.0))
		var p:=Vector2(roundf(x),float(mark.y)+1.0)
		if bool(mark.mounted):
			for side in [-1.0,1.0]:
				var hoof:=p+Vector2(side*12.0,0.0)
				draw_rect(Rect2(hoof+Vector2(-3.0,-3.0),Vector2(2.0,3.0)),ink)
				draw_rect(Rect2(hoof+Vector2(2.0,-3.0),Vector2(2.0,3.0)),ink)
				draw_rect(Rect2(hoof+Vector2(-2.0,0.0),Vector2(5.0,1.0)),ink)
		else:
			var foot:=p+Vector2(-5.0 if int(mark.side)==0 else 5.0,0.0)
			draw_rect(Rect2(foot+Vector2(-2.0,-5.0),Vector2(4.0,5.0)),ink)

func _refresh_npc() -> void:
	if is_instance_valid(npc_bubble):npc_bubble.hide()
	return

func _unused_npc_text() -> void:
	if not is_instance_valid(npc_bubble):
		return
	npc_bubble.visible = phase == Phase.EXPLORE and not paused and not lesson_open and not npc_passed and hero.x < _elder_x() + 75
	if not npc_bubble.visible:
		return
	var lines := ["Иди по тропе к табуну.", "Впереди тренировочное чучело.", "Подойди к чучелу и нажми кнопку удара."]
	if chapter_number >= 3:
		lines = ["Через широкую пропасть иди по подвесным платформам.", "Перед прыжком выбери место приземления.", "Пережди выпад противника и отвечай точным ударом."]
	npc_text.text = "Старейшина\n" + lines[int(elapsed / 4.0) % lines.size()]
	npc_bubble.position = Vector2(clampf(_elder_x() - camera_x - 150, 15, 905), 245)

func _tick_boar(delta: float) -> void:
	boar_timer -= delta
	var enraged := boar_hp <= boss_max_hp / 2
	match boar_state:
		"approach":
			if absf(hero.x-boar.x)>1:boar_facing=signf(hero.x-boar.x)
			boar.x = move_toward(boar.x, hero.x, 245 * delta)
			if absf(boar.x - hero.x) < 430:
				boar_state = "windup"
				boar_timer = stage.windup * (0.64 if enraged else 0.80)
				charge_direction = boar_facing
		"windup":
			if boar_timer <= 0:
				boar_state = "charge"
				boar_timer = 0.85
				boar_facing = charge_direction
				audio.play("charge")
		"charge":
			boar.x += charge_direction * (stage.speed * (1.12 if enraged else 1.0)) * delta
			if boar_timer <= 0 or boar.x < ARENA_START + 70 or boar.x > WORLD_END - 100:
				boar.x = clampf(boar.x, ARENA_START + 70, WORLD_END - 100)
				if chapter_number == 5 and enraged and boss_chain == 0:
					boss_chain = 1
					boar_state = "windup"
					boar_timer = 0.62
					charge_direction = signf(hero.x - boar.x)
					boar_facing = charge_direction
				else:
					boss_chain = 0
					boar_state = "recover"
					boar_timer = stage.recover * (0.62 if enraged else 0.76)
		"recover", "stagger":
			if boar_timer <= 0:
				boar_state = "approach"
	if boar_state in ["charge", "approach"] and absf(hero.x - boar.x) < 75 and hero.y > FLOOR_Y - 63 and invulnerable <= 0:
		_hurt()

func _hurt() -> void:
	hp -= 1
	combo_step=0
	combo_deadline=0.0
	heal_timer = 0
	damage_taken += 1
	invulnerable = 1.4
	shake = 9
	audio.play("hurt")
	_burst(hero - Vector2(0, 55), Color("ef9269"), 12)
	var away := signf(hero.x - boar.x)
	if away == 0:
		away = -boar_facing
	hero.x = clampf(hero.x + away * 80, ARENA_START + 40 if phase == Phase.FIGHT else 50, WORLD_END - 80)
	if hp <= 0:
		phase = Phase.LOST
		deaths += 1
		_record_death()
		_show_panel("Попробуй ещё раз","Перепрыгни бросок кабана и ударь копьём, пока он приходит в себя.","Повторить бой")

func _win() -> void:
	if victory_timer>=0:
		return
	defeated_at=clock
	defeated_enemies["boar_boss"] = true
	boar_state="down"
	victory_timer=0.0
	victory_face=1.0 if boar.x>=hero.x else -1.0
	facing=victory_face
	audio.play("win")
	_reset_stride()
	attack_timer=0
	super_timer=0
	hit_flash=0
	shake=0
	victory_line="Это моё первое сражение. Я победил и спас табун."
	phase=Phase.CINEMATIC
	_clear_input()

func _finish_level() -> void:
	if chapter_bonus>=0:return
	chapter_bonus=ledger.reward("chapter",chapter_number)
	phase=Phase.OUTRO
	completed=true
	best_progress=1.0
	dialog_index=0
	if chapter_number>1 and stage.outro is Array and (stage.outro.is_empty() or stage.outro[0][0]!="Кабанбай"):
		var parting_words := ["", "Разведчики отступили. Лошади могут пройти к переправе.", "Арслан повержен. Веду наших вперёд.", "Проход свободен. Идём дальше.", "Отряд отошёл. Теперь догоним своих."]
		stage.outro.push_front(["Кабанбай",parting_words[chapter_number-1]])
	if best_time<=0 or elapsed<best_time:
		best_time=elapsed
	_save_progress()
	_show_dialog(OUTRO if chapter_number==1 else stage.outro)

func _tick_cinematic(dt:float) -> void:
	if victory_timer>=0:
		victory_timer+=dt
		if victory_timer<RUN_HOME:
			var leap:=clampf((victory_timer-.08)/.68,0.0,1.0)
			hero.y=FLOOR_Y-92.0*4.0*leap*(1.0-leap)
			grounded=leap<=0 or leap>=1
			if victory_timer<.77:
				hero.x=move_toward(hero.x,boar.x-victory_face*148,dt*160)
			if victory_timer>=FINISH_CAMERA_STOP+.20:facing=-1.0
			return
		hero.x-=RUN_SPEED*dt
		hero.y=FLOOR_Y
		_step_stride(dt,RUN_SPEED*dt,true,true)
		footstep_timer-=dt
		if footstep_timer<=0:_ground_step(true)
		if hero.x-camera_x< -110.0:
			_finish_level()
	elif chapter_number==1:
		horse_event+=dt
		var old_x:=hero.x
		hero.x=move_toward(hero.x,maxf(hero.x,ARENA_START+40),dt*SPEED)
		hero.y=_floor_at(hero.x)
		facing=1
		_step_stride(dt,hero.x-old_x,false,true)
		var contact_x:=_herd_start()-HERD_CONTACT
		if not horse_fled:
			charge_speed=move_toward(charge_speed,365.0,730.0*dt)
			boar.x=move_toward(boar.x,contact_x,dt*charge_speed)
			boar.y=_floor_at(boar.x)
			boar_state="charge"
			boar_facing=1
			if is_equal_approx(boar.x,contact_x):
				herd_contact_at=horse_event
				horse_fled=true
				audio.play("hit")
				audio.play("horse")
				_burst(Vector2(boar.x+82,boar.y-64),Color("d9b58a"),7)
		else:
			var since:=horse_event-herd_contact_at
			boar.x=contact_x-14.0*smoothstep(0.0,0.25,since)
			boar.y=_floor_at(boar.x)
			boar_state="recover"
			if since>0.8: boar_facing=-1
			if since>=2.5 and not stride_moving:
				phase=Phase.ENCOUNTER
				boar_state="approach"
				_show_panel("Кабан","«Хр-р-р!» Кабан роет землю копытом и преграждает путь к табуну.","Сражаться")

func _herd_start() -> float:
	return float(stage.boss_spawn.x)+HERD_LEAD

func _herd_distance(seconds:float) -> float:
	var t:=maxf(0,seconds)
	var accel_time:=minf(t,0.78)
	return 0.5*700.0*accel_time*accel_time+546.0*maxf(t-0.78,0.0)

func _draw_horse_scene() -> void:
	if horse_fled and herd_contact_at<0: return # Checkpoint retry after the herd has escaped.
	for i in range(3):
		var since:=horse_event-herd_contact_at-i*0.21 if horse_fled else -1.0
		var flee:=_herd_distance(since)
		var x:float=_herd_start()+HERD_OFFSETS[i]+flee
		var p:=Vector2(x-camera_x,_floor_at(x))
		if p.x<-220 or p.x>1500:
			continue
		var row:=2 if since>=0 and since<.35 else 1 if flee>1.0 else 0
		var step:=clampf(since*6/.35,0,5.999) if row==2 else fposmod(flee*6/160,6)
		CharacterFrames.Cast.paint(self,"herd",row,step,p,1,1.21)

func _draw_victory_line() -> void:
	if chapter_number==1:return
	if victory_timer<0 or victory_timer>4.5:
		return
	var text_box:=Rect2(248,97,623,119)
	Style.rim(self,text_box,Color("10383af2"))
	Style.rim(self,Rect2(873,59,139,157),Color("11474b"))
	Portrait.paint(self,CastArt.HERO_IDS[chapter_number-1],Rect2(890,76,105,124),false,roundi(sin(clock*2)*2))
	draw_multiline_string(ThemeDB.fallback_font,text_box.position+Vector2(28,53),tr(victory_line),HORIZONTAL_ALIGNMENT_LEFT,568,21,-1,Color("fff2ce"))

func _show_results() -> void:
	var stars := 1 + int(hp >= 4) + int(deaths == 0)
	var title: String = "Вернёмся сильнее" if chapter_number == 5 else tr("Уровень %d завершён") % chapter_number
	_show_panel(title,tr("%s\n\nНаграды: %d / 3 · Время: %s\nЗдоровье: %d / %d · Поражений: %d\n\n%s") % [tr(stage.title),stars,_time(elapsed),hp,MAX_HP,deaths,tr("Отряд отступил. Память о поединке останется с воинами." if chapter_number == 5 else "Новая глава открыта на карте пути.")],"На карту пути")
	if chapter_bonus>=0:
		body.text+="\n"+(tr("Асыки за главу")+" +"+str(chapter_bonus) if chapter_bonus>0 else tr("Ошибка сохранения"))
	if not ResourceLoader.exists("res://scenes/campaign_map.tscn"):
		primary.text="Повторить уровень"
	secondary.hide()

func _control_unlocked(action: String) -> bool:
	if chapter_number!=1 or phase not in [Phase.EXPLORE,Phase.FIGHT]:
		return true
	match action:
		"jump": return training_stage>=2
		"attack": return training_stage>=3
		"run": return training_stage>=4
		"power": return training_stage>=5
	return true

func _lesson(stage_number: int, target: String, title: String, text: String) -> void:
	training_stage = stage_number
	lesson_open = true
	lesson_target=target
	stride_moving=false
	_show_panel(title,text,"Продолжить")
	lesson_arrow.hide()
	audio.play("tutorial")

func _tutorial_step() -> void:
	if chapter_number!=1 or phase!=Phase.EXPLORE or lesson_open:
		return
	if training_stage==0:
		training_stage=1
	elif training_stage==1 and hero.x>=470:
		_lesson(2,"jump","Перепрыгни склон","Впереди неровная тропа. Нажми кнопку прыжка справа, чтобы перескочить через неё.")
	elif training_stage==2 and tutorial.jump and hero.x>=1190:
		_lesson(3,"attack","Попробуй удар","Перед тобой тренировочное чучело. Подойди ближе и трижды нажми кнопку с копьём.")
	elif training_stage==3 and dummy_hp<=0:
		_lesson(4,"run","Побеги по тропе","Веди круг слева вправо до края: Кабанбай побежит. Отпусти круг, чтобы остановиться.")
	elif training_stage==4 and tutorial.run and hero.x>=1530:
		training_stage=6
		_notice("Теперь найди табун по следам копыт. Сильный удар откроется после попаданий по врагу.")

func _notice(text: String) -> void:
	banner_text = text
	banner_timer = 3.2

func _time(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]

func _refresh_ui() -> void:
	_refresh_npc()
	var active := phase in [Phase.EXPLORE, Phase.FIGHT]
	player_hud.visible = active and not paused
	var arena:=_boss_present()
	player_hud.update_status(hp,MAX_HP)
	rival_hud.visible=arena and not paused
	rival_hud.update_status(boar_hp,boss_max_hp)
	fight_call.visible=arena and countdown>0.0 and not paused
	if fight_call.visible:
		fight_call.text=tr(["СРАЖАТЬСЯ!","3","2","1"][clampi(ceili(countdown/0.8)-1,0,3)])
		fight_call.modulate.a=0.7+0.3*minf(1.0,fposmod(countdown,0.8)*6.0)
	pause_button.offset_top=16
	pause_button.offset_bottom=pause_button.offset_top+72
	chapter_banner.visible = false
	var chapter_goal := "Защити табун" if phase == Phase.FIGHT and chapter_number == 1 else str(stage.get("hook", "Следуй по тропе"))
	if chapter_number==1 and training_stage>=6 and not arena:
		chapter_goal="По следу табуна   %d / %d" % [found_tracks.size(),herd_tracks.size()]
	chapter_banner.set_objective(chapter_number, tr(chapter_goal))
	lesson_hint.visible=false
	lesson_arrow.visible=lesson_hint.visible
	hud.text = tr("ЕРАСЫЛ")
	loot_label.text = tr("Враги  %d") % defeated_enemies.size()
	objective.text = tr("ГЛАВА I  /  Защити табун") if phase == Phase.FIGHT else tr("ГЛАВА I  /  Найди лошадей у реки >")
	if phase == Phase.FIGHT:
		hint.text = tr({"approach": "Держи дистанцию. Кабан готовится к броску.", "windup": "Кабан бросается! Нажми прыжок.", "charge": "УКЛОНЯЙСЯ!", "recover": "Кабан остановился. Нажми удар с копьём.", "stagger": "Есть попадание! Отойди и приготовься к броску."}.get(boar_state, ""))
	elif hero.x < 800:
		hint.text = tr("Веди круг слева, чтобы двигаться по тропе.")
	elif hero.x < 1200:
		hint.text = tr("Нажми кнопку прыжка и двигайся к чучелу.")
	elif hero.x < 1650:
		hint.text = tr("Ударь тренировочное чучело три раза.")
	elif hero.x < 3100:
		hint.text = tr("Следуй по тропе к табуну.")
	else:
		hint.text = tr("Следуй к табуну > Контрольная точка перед боем")
	boss_label.text = tr("КАБАН    %d / %d") % [maxi(0, boar_hp), boss_max_hp]
	controls.visible = active and not paused and not lesson_open and countdown<=0.0 and elder_intro<=0.0 and drink_time<=0.0
	hud.visible = false
	loot_label.visible = active and not paused and chapter_number > 1
	objective.visible = false
	hint.visible = false
	pause_button.visible = active and not paused
	boss_label.visible = false
	banner.text = tr(banner_text)
	banner.visible = active and countdown<=0.0 and banner_timer > 0 and not lesson_open and not exploration.inside
	for action in action_buttons:
		action_buttons[action].visible = _control_unlocked(action)
		action_buttons[action].charge_ratio = (1.0 if super_charge_hits>=SUPER_REQUIRED_HITS else 0.0) if action=="power" else 1.0
		action_buttons[action].modulate = Color.WHITE

func _burst(at: Vector2, color: Color, count: int) -> void:
	for i in range(count):
		var angle := TAU * i / count
		particles.append({"p": at, "v": Vector2(cos(angle), sin(angle)) * (65 + i * 13), "life": 0.45, "color": color})

func _hoof_dust(foot:Vector2,dir:float)->void:
	if not foot.is_finite() or not is_finite(dir):return
	for i in range(3):
		particles.append({"p":foot+Vector2(-dir*(25+i*4),-4),"v":Vector2(-dir*(38+i*11),-27-i*6),"life":.23+i*.04,"color":Color("c2a178"),"dust":true})

func _tick_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		particles[i].life -= delta
		particles[i].p += particles[i].v * delta
		if particles[i].get("dust",false):
			particles[i].v.y+=130*delta
			particles[i].color.a=clampf(particles[i].life*2.8,0.0,.75)
		else:
			particles[i].v.y += 450 * delta
		if particles[i].life <= 0:
			particles.remove_at(i)

func _draw() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if phase in [Phase.INTRO,Phase.OUTRO,Phase.ENCOUNTER]:
		chapter_screen.draw_story(self,0 if phase==Phase.INTRO else 2,clock,true)
		return
	var size := get_viewport_rect().size
	_draw_ground_marks()
	for platform_rect in route_platforms:
		art.platform(self, platform_rect, camera_x, chapter_number, route_depths)
	if not _draw_layout_decor():
		for x in [830.0, 2200.0, 3310.0, 5070.0]:
			if not _decor_clear(x, 50):
				continue
			art.prop(self, "tree", Vector2(x - camera_x, FLOOR_Y), Vector2(160, 247), Color.WHITE, clock, x)
		for x in [610.0, 1580.0, 3040.0, 3570.0]:
			if not _decor_clear(x, 32):
				continue
			art.prop(self, "reeds", Vector2(x - camera_x, FLOOR_Y), Vector2(65, 96))
		for x in [760.0,1200.0,1700.0,2400.0,3100.0,3800.0,5200.0]:
			if _decor_clear(x,22):
				art.prop(self,"grass_tuft",Vector2(x-camera_x,FLOOR_Y),Vector2(44,28))
	_draw_elder(Vector2(_elder_x() - camera_x, FLOOR_Y))
	_draw_scenic_rocks()

	if dummy_hp>0:
		art.prop(self,"practice_dummy",Vector2(1410-camera_x,FLOOR_Y),Vector2(105,145))
		if training_stage==3 and not lesson_open:
			var finger:=Vector2(1410-camera_x,FLOOR_Y-180+sin(clock*6)*5)
			draw_circle(finger,10,Color("73512f"))
			draw_line(finger-Vector2(0,20),finger+Vector2(0,13),Color("fff1cd"),9,true)
			draw_colored_polygon(PackedVector2Array([finger+Vector2(-10,7),finger+Vector2(0,24),finger+Vector2(10,7)]),Color("fff1cd"))
	for span in stage.spikes:
		art.spikes(self,span,camera_x,FLOOR_Y)
	_draw_horse_scene()
	if training_stage>=6:
		for i in range(herd_tracks.size()):
			var x:=herd_tracks[i]-camera_x
			if x < -90 or x > size.x+90: continue
			for hoof in range(5):
				var foot:=Vector2(x+(hoof-2)*18,_floor_at(herd_tracks[i])+(3 if hoof%2 else 0))
				draw_arc(foot-Vector2(0,1),5,0.0,PI,6,Color("553d2a"),3)
				draw_line(foot-Vector2(3,0),foot-Vector2(2,3),Color("b48c58"),2)
			if not found_tracks.has(i):
				var cue:=Vector2(x,FLOOR_Y-27+sin(clock*3)*2)
				draw_colored_polygon(PackedVector2Array([cue+Vector2(0,-5),cue+Vector2(4,0),cue+Vector2(0,5),cue+Vector2(-4,0)]),Color("f8ce7c"))
	if victory_timer>=0:
		_draw_boar(boar-Vector2(camera_x,0))
		_draw_hero(hero-Vector2(camera_x,0))
	else:
		_draw_hero(hero-Vector2(camera_x,0))
		if phase==Phase.FIGHT or horse_event>=0:_draw_boar(boar-Vector2(camera_x,0))
	_draw_super_strike(self, hero - Vector2(camera_x, 0), false)
	weather.draw_precipitation(self,camera_x,clock,size.x)
	for particle in particles:
		var p: Vector2 = particle.p - Vector2(camera_x, 0)
		draw_rect(Rect2(p, Vector2(5, 5)), particle.color)
	draw_set_transform(Vector2.ZERO)
	_draw_victory_line()
	draw_rect(Rect2(0,584,size.x,maxf(0,size.y-584)),Color(0.02,0.05,0.03,0.14))
	if phase not in [Phase.EXPLORE, Phase.FIGHT] and victory_timer<0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.07, 0.1, 0.38))

func _draw_elder(p:Vector2)->void:
	if elder_started_at<0 or p.x< -180 or p.x>1460:return
	var direction:float=-1.0 if hero.x<_elder_x() else 1.0
	var time:=maxf(0,elapsed-elder_started_at)
	var distance:=70.0*smoothstep(0,1,time/1.35)
	CastArt.pose(self,p,direction,6,"walk" if time<1.35 else "idle",distance/60.0,.78,clock,{"civilian":true})

func _draw_hero(p:Vector2)->void:
	if chapter_number==1 and phase==Phase.CINEMATIC and victory_timer>=0 and victory_timer<RUN_HOME:
		var lift:=smoothstep(0,.21,victory_timer)*(1.0-smoothstep(.60,.92,victory_timer))
		var bow:=smoothstep(.86,1.30,victory_timer)*(1.0-smoothstep(1.97,2.31,victory_timer))
		var turn:=sin(PI*clampf((victory_timer-FINISH_CAMERA_STOP)/.41,0,1))
		_shadow(Vector2(p.x,FLOOR_Y),30-lift*8)
		CastArt.pose(self,p,facing,0,"cheer",lift,.68,clock,{"bow_head":bow,"turn":turn,"gait":"jump","cycle":lift*.45})
		return
	if is_instance_valid(exploration) and exploration.collapsing:
		_paint_drop(self,p,_breakthrough_pose())
		return
	if grounded and hp>0:
		_shadow(p,31)
	_paint_hero(self,p,grounded,vertical_speed,FOOT_JUMP)

func _breakthrough_pose()->float:
	if exploration.collapse_time<exploration.CRACK_TIME:
		return exploration.collapse_time/exploration.CRACK_TIME
	return lerpf(1.0,2.0,clampf((hero.y-FLOOR_Y)/150.0,0,1))

func _paint_drop(canvas:CanvasItem,foot:Vector2,phase_step:float)->void:
	var actor:int=CastArt.HERO_IDS[chapter_number-1]
	var t:=clampf(phase_step/6.0,0,1)
	CastArt.pose(canvas,foot,facing,actor,"jump",t,.65 if chapter_number==1 else 1.0,clock,{"wear":MAX_HP-hp,"banner":false})

func _paint_hero(canvas:CanvasItem,p:Vector2,on_floor:bool,vy:float,jump_speed:float)->void:
	if hp>0 and drink_time<=0:
		var gait:="jump" if not on_floor else "run" if stride_moving and stride_sprinting else "walk" if stride_moving else "idle"
		var cycle:=clampf((vy+jump_speed)/(2.0*jump_speed),0,1) if not on_floor else run_clock
		var clip_name:=gait
		var gesture:=cycle
		if attack_timer>0:
			clip_name="attack"
			gesture=1.0-attack_timer/.30
		elif invulnerable>1.30:
			clip_name="hurt"
			gesture=1.0-(invulnerable-1.30)/.25
		var actor:int=CastArt.HERO_IDS[chapter_number-1]
		var height:float=[.65,1.0,1.0,1.04,1.04][chapter_number-1]
		CastArt.pose(canvas,p,facing,actor,clip_name,gesture,height,clock,{"cycle":cycle,"gait":gait,"combo":combo_step,"wear":MAX_HP-hp})
		return
	var id:int=CastArt.HERO_IDS[chapter_number-1]
	if hp<=0 and death_at<0: death_at=clock
	var t:=1-drink_time/.85 if hp>0 else (clock-death_at)*1.7
	CastArt.pose(canvas,p,facing,id,"drink" if hp>0 else "down",t,.65 if chapter_number==1 else 1.0,clock,{"banner":false})

func _draw_super_strike(canvas:CanvasItem,foot:Vector2,mounted:bool)->void:
	if super_timer<=0 or not empowered or attack_timer<=0:return
	var t:=1.0-attack_timer/.30
	if t<.38 or t>.82:return
	var flash:=sin(PI*(t-.38)/.44)
	var reach_x:=96 if chapter_number==1 else 160 if mounted else 141
	var tip_y:=-53 if chapter_number==1 else -118 if mounted else -88
	var tip:=foot+Vector2(facing*reach_x,tip_y)
	var ink:=Color(1,.88,.44,flash)
	for i in range(3):
		var span:=Vector2(facing*(18+10*i)*flash,-(7+9*i)*flash)
		var side:=Vector2(0,10+8*i)
		canvas.draw_line((tip-span-side).round(),(tip+span+side).round(),ink,3,false)

func _draw_boar(p: Vector2) -> void:
	_shadow(p,94)
	var clip := "idle"
	var step := fposmod(clock*6,6.0)
	if boar_hp<=0:
		clip="down"
		step=clampf(victory_timer*6.8,0,5.999)
	elif hit_flash>0:
		clip="hurt"
		step=character_frames.action_step(hit_flash,0.16)
	elif boar_state=="charge" or (phase==Phase.FIGHT and boar_state=="approach"):
		clip="run"
		step=boar_stride
	elif boar_state=="windup":
		clip="windup"
		step=character_frames.action_step(boar_timer,stage.windup)
	elif boar_state in ["recover","stagger"]:
		clip="recover"
	var boar_size := 1.32 if chapter_number == 1 else 1.0
	character_frames.pose(self,"boar",clip,step,p,boar_facing,Color.WHITE,0.0,boar_size)
	if boar_state == "windup" and phase == Phase.FIGHT:
		draw_line(p + Vector2(0,-218),p + Vector2(0,-196),Color("ffdc77"),6)
		draw_circle(p + Vector2(0,-186),4,Color("ffdc77"))
		draw_line(p+Vector2(boar_facing*40,0),p+Vector2(boar_facing*230,0),Color(1,0.4,0.2,0.45),4)

func _shadow(p: Vector2, width: float) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var a := TAU * i / 20
		points.append(p + Vector2(cos(a) * width, sin(a) * 7 + 3))
	draw_colored_polygon(points, Color(0.03, 0.05, 0.03, 0.24))
