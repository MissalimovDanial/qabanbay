extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var game = load("res://scenes/level_two.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled = false
 game._restart(false)
 game.phase = game.Phase.EXPLORE
 game.hero = Vector2(1000, game.FLOOR_Y)
 game.facing = 1.0
 game.grounded = true
 game.guards.clear()
 game.attack_timer = 0.12
 game._resolve_attack()
 assert(game.super_charge_hits == 0, "A missed strike must not charge super")
 game.guards.append({"id": 0, "zone": Vector2(900, 1400), "x": 1100.0, "floor": game.FLOOR_Y, "hp": 7, "mounted": true, "bow": false, "facing": -1.0, "state": "patrol", "moving": false, "timer": 0.0, "down": 0.0, "hit": 0.0, "age": 0.0, "brace_until": 0.0})
 for hit in range(5):
  game.attack_timer = 0.12
  game.swing_hits.clear()
  game._resolve_attack()
  assert(game.super_charge_hits == hit + 1, "Only a confirmed enemy hit adds one charge")
  game._refresh_ui()
  assert(game.action_buttons.power.charge_ratio == (1.0 if hit == 4 else 0.0), "Power button changes only after fifth hit")
 game.attack_timer = 0.0
 game._attack(true)
 assert(game.super_charge_hits == 0, "Super consumes all charge")
 game.queue_free()
 await process_frame
 var training = load("res://scenes/main.tscn").instantiate()
 root.add_child(training)
 training.set_physics_process(false)
 training.audio.enabled = false
 training._restart(false)
 training.phase = training.Phase.EXPLORE
 training.hero = Vector2(1360, training.FLOOR_Y)
 training.grounded = true
 training.dummy_hp = 3
 training.attack_timer = 0.12
 training._resolve_attack()
 assert(training.super_charge_hits == 0, "Training dummy does not count as an enemy")
 print("Super charge: misses and dummy ignored; five enemy hits required")
 quit(0)
