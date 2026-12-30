extends SceneTree

func _init() -> void:
 print("Settings smoke started")

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var settings = root.get_node_or_null("GameSettings")
 if settings == null:
  push_error("GameSettings autoload is missing")
  quit(1)
  return
 var scene = load("res://scenes/settings.tscn")
 if scene == null:
  push_error("Settings scene cannot be loaded")
  quit(1)
  return
 var screen = scene.instantiate()
 root.add_child(screen)
 var original_volume: float = settings.volume
 screen.volume_slider._set_from_position(screen.volume_slider._track_end())
 if screen.volume_slider.value != 100.0 or absf(settings.volume - 1.0) > 0.001:
  push_error("Volume slider does not reach 100% at the visible track end")
  quit(1)
  return
 screen.volume_slider.set_value(original_volume * 100.0)
 if screen.language_picker.get_item_text(0) != "Русский":
  push_error("Russian language entry must keep its native name")
  quit(1)
  return
 if screen.find_children("*", "CheckButton", true, false).size() != 0:
  push_error("Removed settings are still present")
  quit(1)
  return
 if screen.preview_nodes.size() != 4:
  push_error("Control editor must contain four movable controls")
  quit(1)
  return
 screen._show_controls()
 var preview = screen.preview_panel
 var jump = screen.preview_nodes["jump"]
 var start: Vector2 = preview.get_global_rect().position + jump.position + jump.size * 0.5
 screen._begin_drag(-2, start)
 if screen.dragged_control != "jump":
  push_error("Jump control cannot be selected for dragging")
  quit(1)
  return
 var destination: Vector2 = preview.get_global_rect().position + Vector2(0.4 * preview.size.x, 35.0 + (0.7 - 0.16) / 0.76 * 220.0)
 screen._end_drag(destination)
 if settings.control_center("jump").distance_to(Vector2(0.4, 0.7)) > 0.001:
  push_error("Changed control position was not applied")
  quit(1)
  return
 var saved := ConfigFile.new()
 if saved.load(settings.SAVE_PATH) != OK:
  push_error("Settings were not saved")
  quit(1)
  return
 var saved_layout: Dictionary = saved.get_value("settings", "control_layout", {})
 if not saved_layout.has("jump") or saved_layout["jump"].distance_to(Vector2(0.4, 0.7)) > 0.001:
  push_error("Changed control position was not persisted")
  quit(1)
  return
 settings.reset_controls()
 if settings.control_center("jump").distance_to(settings.DEFAULT_CONTROLS["jump"]) > 0.001:
  push_error("Reset did not restore the control position")
  quit(1)
  return
 print("Settings and control layout smoke test passed")
 quit()
