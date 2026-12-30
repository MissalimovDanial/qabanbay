extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled = false
 game._restart(false)
 game.training_stage = 6
 game.lesson_open = false
 game.stick.owner_id = 7
 game.stick.displacement = Vector2(0.65, 0)
 assert(game._movement_axis() > 0.0 and not game._wants_to_sprint(game._movement_axis()), "Partial tilt should walk")
 game.stick.displacement = Vector2(1, 0)
 assert(game._wants_to_sprint(game._movement_axis()), "Full tilt should run")
 game.stick.release()
 assert(game.SUPER_REQUIRED_HITS == 5, "Super should require five hits")
 for hit in range(4):
  game._register_normal_hit()
 game._refresh_ui()
 assert(game.action_buttons.power.charge_ratio == 0.0, "Super stays gray before fifth hit")
 game._register_normal_hit()
 game._refresh_ui()
 assert(game.action_buttons.power.charge_ratio == 1.0, "Super lights after fifth hit")
 print("Mobile controls: joystick and five-hit super passed")
 quit(0)
