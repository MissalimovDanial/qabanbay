extends Node

signal language_changed

const SAVE_PATH := "user://steppe_sand_campaign.cfg"
const STRINGS = preload("res://scripts/i18n.gd")
const LANGUAGES := ["ru", "en", "kk"]
const DEFAULT_CONTROLS := {
 "stick": Vector2(0.105, 0.835),
 "jump": Vector2(0.665, 0.855),
 "attack": Vector2(0.800, 0.855),
 "power": Vector2(0.930, 0.855),
}
const LEGACY_CONTROLS := {
 "stick": Vector2(0.079, 0.862),
 "power": Vector2(0.859, 0.792),
 "jump": Vector2(0.852, 0.930),
 "attack": Vector2(0.943, 0.885),
}

var language := "ru"
var volume := 0.8
var previous_volume := 0.8
var show_hints := true
var control_layout: Dictionary = DEFAULT_CONTROLS.duplicate()

func _ready() -> void:
 for code in LANGUAGES:
  var translation := Translation.new()
  translation.locale = code
  var entries: Dictionary = STRINGS.messages(LANGUAGES.find(code))
  for source in entries:
   translation.add_message(StringName(source), StringName(entries[source]))
  TranslationServer.add_translation(translation)
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 language = str(save.get_value("settings", "language", "ru"))
 if language not in LANGUAGES:
  language = "ru"
 var old_muted: bool = bool(save.get_value("settings", "muted", false))
 volume = clampf(float(save.get_value("settings", "volume", 0.0 if old_muted else 0.8)), 0.0, 1.0)
 previous_volume = clampf(float(save.get_value("settings", "previous_volume", 0.8)), 0.01, 1.0)
 if old_muted:
  volume = 0.0
 show_hints = bool(save.get_value("settings", "show_hints", true))
 var saved_layout: Variant = save.get_value("settings", "control_layout", {})
 if saved_layout is Dictionary:
  var legacy_default := true
  for key in LEGACY_CONTROLS:
   if not (saved_layout.get(key) is Vector2) or saved_layout[key].distance_to(LEGACY_CONTROLS[key]) > 0.005:
    legacy_default = false
  if not legacy_default:
   for key in DEFAULT_CONTROLS:
    if saved_layout.get(key) is Vector2:
     var point: Vector2 = saved_layout[key]
     control_layout[key] = Vector2(clampf(point.x, 0.07, 0.93), clampf(point.y, 0.16, 0.92))
 TranslationServer.set_locale(language)
 _apply_volume()

func set_language(code: String) -> void:
 if code not in LANGUAGES or code == language:
  return
 language = code
 TranslationServer.set_locale(language)
 _save()
 language_changed.emit()

func set_volume(value: float) -> void:
 volume = clampf(value, 0.0, 1.0)
 if volume > 0.0:
  previous_volume = volume
 _apply_volume()
 _save()

func set_muted(value: bool) -> void:
 set_volume(0.0 if value else previous_volume)

func set_show_hints(value: bool) -> void:
 show_hints = value
 _save()

func control_center(action: String) -> Vector2:
 return control_layout.get(action, DEFAULT_CONTROLS.get(action, Vector2(0.5, 0.5)))

func set_control_center(action: String, point: Vector2, persist := true) -> void:
 if not DEFAULT_CONTROLS.has(action):
  return
 control_layout[action] = Vector2(clampf(point.x, 0.07, 0.93), clampf(point.y, 0.16, 0.92))
 if persist:
  _save()

func reset_controls() -> void:
 control_layout = DEFAULT_CONTROLS.duplicate()
 _save()

func _apply_volume() -> void:
 var bus: int = AudioServer.get_bus_index("Master")
 if bus < 0:
  return
 AudioServer.set_bus_mute(bus, volume <= 0.0)
 AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.001)))

func _save() -> void:
 var save := ConfigFile.new()
 save.load(SAVE_PATH)
 save.set_value("settings", "language", language)
 save.set_value("settings", "volume", volume)
 save.set_value("settings", "previous_volume", previous_volume)
 save.set_value("settings", "muted", volume <= 0.0)
 save.set_value("settings", "show_hints", show_hints)
 save.set_value("settings", "control_layout", control_layout)
 save.save(SAVE_PATH)
