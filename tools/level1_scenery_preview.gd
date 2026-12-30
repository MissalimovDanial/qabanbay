extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func capture(viewport: SubViewport, game, world_x: float, camera_x: float, file_name: String) -> bool:
 game.hero = Vector2(world_x, 550)
 game.camera_x = camera_x
 game._refresh_ui()
 game.queue_redraw()
 await process_frame
 await process_frame
 await process_frame
 return viewport.get_texture().get_image().save_png("res://docs/" + file_name) == OK

func run() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1280, 720)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var game = load("res://scenes/main.tscn").instantiate()
 viewport.add_child(game)
 game.set_process(false)
 game.audio.enabled = false
 game._restart(false)
 game.training_stage = 6
 game.lesson_open = false
 game.npc_passed = true
 game.elder_intro = 0.0
 game.countdown = 0.0
 var okay: bool = game.route_charms.is_empty()
 var saved: bool = await capture(viewport, game, 260.0, 0.0, "level1-scenery-opening.png")
 okay = okay and saved
 saved = await capture(viewport, game, 2260.0, 1750.0, "level1-scenery-grove.png")
 okay = okay and saved
 saved = await capture(viewport, game, 9210.0, 8750.0, "level1-scenery-shore.png")
 okay = okay and saved
 game.paused = true
 game.pause_overlay.set_data(0.47,0.72,[0,1,0,2,0,0,1,0,0,0,0,0])
 game.pause_overlay.set_route_map(1,[0.125,0.270,0.276,0.510],game.route_depths,game.stage.hero_spawn.x,game.WORLD_END)
 game.pause_overlay.show()
 saved = await capture(viewport,game,9210.0,8750.0,"level1-pause-preview.png")
 okay = okay and saved
 game.pause_overlay.graph_open = true
 game.pause_overlay.queue_redraw()
 saved = await capture(viewport,game,9210.0,8750.0,"level1-deaths-preview.png")
 okay = okay and saved
 game.paused = false
 game.pause_overlay.hide()
 if not game.stage.get("doors",[]).is_empty():
  game.exploration.enter(game.stage.doors[0],false)
  game.exploration.room_x = 740.0
  game.exploration.room_camera_x = 0.0
  game.exploration.queue_redraw()
  saved = await capture(viewport,game,740.0,0.0,"level1-cave-preview.png")
  okay = okay and saved
 print("First-level scenery: no asyks=", game.route_charms.is_empty(), " screenshots=", okay)
 quit(0 if okay else 1)
