extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 DirAccess.make_dir_recursive_absolute("res://docs/screenshots")
 for spec in [["main", 180.0, 0.0, "living-home", 7.4], ["main", 180.0, 0.0, "living-home-later", 11.3], ["main", 950.0, 450.0, "living-home-aul", 1.2], ["main", 3800.0, 3400.0, "living-steppe", 7.4], ["main", 3800.0, 3400.0, "living-steppe-walk", 1.2], ["level_two", 8936.0, 8500.0, "living-road-aul", 7.4], ["level_three", 2500.0, 2100.0, "living-duel-road", 7.4], ["level_four", 2500.0, 2100.0, "living-battle", 7.4], ["level_five", 2500.0, 2100.0, "living-retreat", 7.4]]:
  var game = load("res://scenes/%s.tscn" % spec[0]).instantiate()
  root.add_child(game)
  game.set_physics_process(false)
  game.audio.enabled = false
  game._restart(false)
  game.phase = game.Phase.EXPLORE
  game.chapter_screen.hide()
  game.panel.hide()
  game.hero = Vector2(spec[1], 550.0)
  game.camera_x = spec[2]
  game.clock = spec[4]
  game.queue_redraw()
  await process_frame
  await process_frame
  var image: Image = root.get_texture().get_image()
  if image != null:
   var error := image.save_png("res://docs/screenshots/%s.png" % spec[3])
   print(spec[3], " saved=", error == OK, " pixels=", image.get_size())
  else:
   print(spec[3], " loaded without a render target")
  game.queue_free()
  await process_frame
 quit()
