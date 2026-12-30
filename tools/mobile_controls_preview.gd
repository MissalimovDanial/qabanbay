extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1280, 720)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var settings = root.get_node("GameSettings")
 settings.control_layout = settings.DEFAULT_CONTROLS.duplicate()
 var game = load("res://scenes/main.tscn").instantiate()
 viewport.add_child(game)
 game.audio.enabled = false
 game._restart(false)
 game.training_stage = 6
 game.lesson_open = false
 game.countdown = 0.0
 game.elder_intro = 0.0
 game._refresh_ui()
 game._apply_control_layout()
 var buttons := [game.action_buttons.jump, game.action_buttons.attack, game.action_buttons.power]
 var okay: bool = game.stick.size.x >= 200.0
 for button in buttons:
  okay = okay and button.size.x >= 140.0
  okay = okay and Rect2(Vector2.ZERO, viewport.size).encloses(button.get_rect())
 for i in range(buttons.size()):
  for j in range(i + 1, buttons.size()):
   okay = okay and not buttons[i].get_rect().intersects(buttons[j].get_rect())
 var center: Vector2 = game.stick.get_global_rect().get_center()
 okay = okay and game.stick.track(123, center + Vector2(40, 0), true, true)
 okay = okay and game.stick.displacement.x > 0.1
 game.stick.track(123, center, false, false)
 okay = okay and game.stick.displacement == Vector2.ZERO
 await process_frame
 await process_frame
 await process_frame
 var image := viewport.get_texture().get_image()
 var saved := image.save_png("res://docs/mobile-controls-preview.png") == OK
 print("Mobile controls: layout=", okay, " image=", saved)
 quit(0 if okay and saved else 1)
