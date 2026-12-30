extends SceneTree

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 DirAccess.make_dir_recursive_absolute("res://docs/screenshots")
 var save := ConfigFile.new()
 save.load("user://steppe_sand_campaign.cfg")
 save.set_value("level2", "completed", true)
 save.save("user://steppe_sand_campaign.cfg")
 for name in ["training_ground", "voice_settings"]:
  var scene = load("res://scenes/%s.tscn" % name).instantiate()
  root.add_child(scene)
  await process_frame
  await process_frame
  var image := root.get_texture().get_image()
  var error := image.save_png("res://docs/screenshots/%s.png" % name)
  print(name, " saved=", error == OK)
  scene.queue_free()
  await process_frame
 var settings = root.get_node("GameSettings")
 for locale in ["kk", "en"]:
  settings.set_language(locale)
  var voice_scene = load("res://scenes/voice_settings.tscn").instantiate()
  root.add_child(voice_scene)
  await process_frame
  await process_frame
  var localized := root.get_texture().get_image()
  var result := localized.save_png("res://docs/screenshots/voice_settings_%s.png" % locale)
  print("voice_settings_", locale, " saved=", result == OK)
  voice_scene.queue_free()
  await process_frame
 settings.set_language("ru")
 quit()
