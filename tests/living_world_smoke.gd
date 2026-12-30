extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled = false
 game._restart(false)
 game.phase = game.Phase.EXPLORE
 game.chapter_screen.hide()
 game.panel.hide()
 game.lesson_open = false
 game.npc_passed = true
 var starting_x: float = game.hero.x
 for i in range(180):
  game._physics_process(1.0 / 60.0)
 assert(is_equal_approx(game.hero.x, starting_x), "Ambient life does not move the hero")
 assert(game.clock >= 2.9, "The environment clock advances while the hero stands")
 assert(game.living_world._last_sound_tick >= 0, "Ambient timing remains active")
 print("Living world: stationary hero and advancing environment passed")
 game.queue_free()
 await process_frame
 quit()
