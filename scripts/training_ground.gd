extends Node2D

const Art = preload("res://scripts/level_art.gd")
const Motion = preload("res://scripts/chapter_two_motion.gd")
const Stick = preload("res://scripts/ui/trail_stick.gd")
const ActionButton = preload("res://scripts/ui/round_action_button.gd")
const FONT = preload("res://art/fonts/NotoSans.ttf")
const SAVE_PATH := "user://steppe_sand_campaign.cfg"
const FLOOR := 550.0
const DUMMY_X := 860.0

var art = Art.new()
var hero := Vector2(360.0, FLOOR)
var velocity_y := 0.0
var facing := 1.0
var moving := false
var gait := 0.0
var clock := 0.0
var attack_time := 0.0
var attack_applied := false
var power_attack := false
var hit_count := 0
var dummy_hits := 0
var dummy_reset := 0.0
var paused := false
var stick: Control
var pause_button: Button
var actions: Dictionary = {}
var held_keys: Dictionary = {}

func _ready() -> void:
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 if not bool(save.get_value("level2", "completed", false)):
  get_tree().call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")
  return
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 get_node("/root/VoiceCommands").action_requested.connect(_voice_action)
 _build_ui()

func _voice_action(action: String) -> void:
 if action == "pause": _toggle_pause()
 elif action in ["jump", "attack", "power"]: _do_action(action)

func _build_ui() -> void:
 var layer := CanvasLayer.new()
 layer.layer = 10
 add_child(layer)
 var root := Control.new()
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter = Control.MOUSE_FILTER_IGNORE
 layer.add_child(root)
 stick = Stick.new()
 stick.size = Vector2(148, 148)
 stick.position = Vector2(44, 548)
 root.add_child(stick)
 var settings = get_node("/root/GameSettings")
 stick.position = settings.control_center("stick") * Vector2(1280, 720) - stick.size * 0.5
 for action in ["jump", "attack", "power"]:
  var button: Button = ActionButton.new()
  button.action = action
  button.size = Vector2(112, 112)
  button.position = settings.control_center(action) * Vector2(1280, 720) - button.size * 0.5
  for state in ["normal", "hover", "pressed", "focus"]:
   button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
  button.pressed.connect(_do_action.bind(action))
  root.add_child(button)
  actions[action] = button
 var back := Button.new()
 back.text = tr("В МЕНЮ")
 back.position = Vector2(1060, 24)
 back.size = Vector2(184, 54)
 back.add_theme_font_override("font", FONT)
 back.add_theme_font_size_override("font_size", 22)
 back.add_theme_color_override("font_color", Color("f7e9c7"))
 var style := StyleBoxFlat.new()
 style.bg_color = Color("12383cdb")
 style.border_color = Color("e9c781")
 style.set_border_width_all(2)
 back.add_theme_stylebox_override("normal", style)
 back.pressed.connect(_go_back)
 root.add_child(back)
 pause_button = Button.new()
 pause_button.text = tr("ПАУЗА")
 pause_button.position = Vector2(862, 24)
 pause_button.size = Vector2(180, 54)
 pause_button.add_theme_font_override("font", FONT)
 pause_button.add_theme_font_size_override("font_size", 20)
 pause_button.add_theme_color_override("font_color", Color("f7e9c7"))
 pause_button.add_theme_stylebox_override("normal", style)
 pause_button.pressed.connect(_toggle_pause)
 root.add_child(pause_button)

func _input(event: InputEvent) -> void:
 if not is_instance_valid(stick):
  return
 if event is InputEventScreenTouch or event is InputEventScreenDrag:
  var starting: bool = event is InputEventScreenTouch and event.pressed
  var down: bool = not (event is InputEventScreenTouch and not event.pressed)
  if stick.track(event.index, event.position, down, starting):
   get_viewport().set_input_as_handled()
 elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
  stick.track(-2, event.position, event.pressed, event.pressed)
 elif event is InputEventMouseMotion and stick.owner_id == -2:
  stick.track(-2, event.position, true, false)
 elif event is InputEventKey and not event.echo:
  var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
  held_keys[code] = event.pressed
  if event.pressed:
   if code == KEY_ESCAPE: _toggle_pause()
   elif code == KEY_SPACE: _do_action("jump")
   elif code in [KEY_J, KEY_G]: _do_action("attack")
   elif code == KEY_L: _do_action("power")

func _do_action(action: String) -> void:
 if paused: return
 if action == "jump":
  if is_zero_approx(hero.y - FLOOR) and attack_time <= 0.0:
   velocity_y = -470.0
 elif action == "attack" or action == "power" and hit_count >= 5:
  if attack_time <= 0.0 and is_zero_approx(hero.y - FLOOR):
   attack_time = 0.48
   attack_applied = false
   power_attack = action == "power"
   if power_attack: hit_count = 0

func _physics_process(delta: float) -> void:
 if not is_instance_valid(stick): return
 if paused: return
 clock += delta
 var axis: float = stick.displacement.x
 if held_keys.get(KEY_A, false) or held_keys.get(KEY_LEFT, false): axis -= 1.0
 if held_keys.get(KEY_D, false) or held_keys.get(KEY_RIGHT, false): axis += 1.0
 axis = clampf(axis, -1.0, 1.0)
 moving = absf(axis) > 0.18 and attack_time <= 0.0
 if moving:
  facing = signf(axis)
  hero.x = clampf(hero.x + axis * 255.0 * delta, 85.0, 1170.0)
  gait += absf(axis) * delta * 9.0
 if velocity_y != 0.0 or hero.y < FLOOR:
  velocity_y += 1130.0 * delta
  hero.y = minf(FLOOR, hero.y + velocity_y * delta)
  if hero.y >= FLOOR: velocity_y = 0.0
 if attack_time > 0.0:
  attack_time = maxf(0.0, attack_time - delta)
  if not attack_applied and attack_time < 0.22:
   attack_applied = true
   if absf(hero.x - DUMMY_X) < (145.0 if power_attack else 115.0):
    dummy_hits += 1
    if not power_attack: hit_count = mini(5, hit_count + 1)
    if dummy_hits >= 3: dummy_reset = 1.1
 if dummy_reset > 0.0:
  dummy_reset -= delta
  if dummy_reset <= 0.0: dummy_hits = 0
 var power: Button = actions.get("power")
 if is_instance_valid(power): power.charge_ratio = 1.0 if hit_count >= 5 else 0.0
 queue_redraw()

func _draw() -> void:
 var screen := get_viewport_rect().size
 art.background(self, 0.0, screen, 2, 1280.0)
 art.ground(self, 0.0, screen.x, FLOOR)
 art.prop(self, "yurt", Vector2(155, FLOOR), Vector2(220, 140), Color("ced6bc"))
 art.prop(self, "tree", Vector2(1120, FLOOR), Vector2(190, 215))
 art.prop(self, "grass_tuft", Vector2(685, FLOOR), Vector2(42, 29))
 art.prop(self, "rock", Vector2(1050, FLOOR), Vector2(72, 42))
 art.prop(self, "practice_dummy", Vector2(DUMMY_X, FLOOR), Vector2(105, 145), Color("eacba0") if dummy_hits == 0 else Color("ffcb99"))
 var clip := "foot_strike" if attack_time > 0.0 else "foot_jump" if hero.y < FLOOR else "foot_walk"
 var phase := (1.0 - attack_time / 0.48) * 5.9 if attack_time > 0.0 else clampf((FLOOR - hero.y) / 80.0, 0.0, 5.0) if hero.y < FLOOR else gait if moving else 0.0
 Motion.paint(self, clip, phase, hero, facing)
 if power_attack and attack_time > 0.0:
  draw_line(hero + Vector2(facing * 28.0, -117.0), hero + Vector2(facing * 150.0, -125.0), Color("f2c66c", 0.67), 5.0)
 draw_rect(Rect2(22, 16, 730, 88), Color("123238c9"))
 draw_rect(Rect2(22, 16, 730, 88), Color("e9c781"), false, 2.0)
 draw_string(FONT, Vector2(42, 55), tr("ТРЕНИРОВКА"), HORIZONTAL_ALIGNMENT_LEFT, 600, 32, Color("ffe3a4"))
 draw_string(FONT, Vector2(42, 86), tr("Ударь чучело и отработай движение"), HORIZONTAL_ALIGNMENT_LEFT, 760, 20, Color("f8e6c7"))
 if paused:
  draw_rect(Rect2(Vector2.ZERO, screen), Color(0.02, 0.08, 0.09, 0.42))
  draw_string(FONT, Vector2(500, 270), tr("ПАУЗА"), HORIZONTAL_ALIGNMENT_CENTER, 280, 38, Color("ffe3a4"))

func _toggle_pause() -> void:
 paused = not paused
 if is_instance_valid(stick): stick.release()
 if is_instance_valid(pause_button): pause_button.text = tr("ПРОДОЛЖИТЬ") if paused else tr("ПАУЗА")
 queue_redraw()

func _go_back() -> void:
 get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
