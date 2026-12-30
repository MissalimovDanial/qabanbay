extends SceneTree

const PATH := "user://steppe_sand_campaign.cfg"

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var save := ConfigFile.new()
 save.load(PATH)
 save.set_value("level1", "completed", false)
 save.set_value("level2", "completed", false)
 save.save(PATH)
 change_scene_to_file("res://scenes/main_menu.tscn")
 await process_frame
 await process_frame
 var menu := current_scene
 if menu == null or menu._training_unlocked():
  _fail("training opened before chapter II")
  return
 menu._training()
 if not menu.training_notice.visible:
  _fail("locked training did not explain the requirement")
  return
 var voice = root.get_node("VoiceCommands")
 voice.bindings.clear()
 voice._save()
 voice.set_enabled(true)
 if not voice.add_binding("алға", "jump", "level", 1):
  _fail("custom command rejected")
  return
 if voice.process_phrase("алға"):
  _fail("level-only command ran in menu")
  return
 save.set_value("level1", "completed", true)
 save.set_value("level2", "completed", true)
 save.save(PATH)
 change_scene_to_file("res://scenes/main_menu.tscn")
 await process_frame
 await process_frame
 menu = current_scene
 if menu == null or not menu._training_unlocked():
  _fail("training did not unlock after chapter II")
  return
 change_scene_to_file("res://scenes/training_ground.tscn")
 await process_frame
 await process_frame
 var training = current_scene
 if training == null or training.name != "TrainingGround":
  _fail("training scene did not load")
  return
 training.hero.x = 770.0
 training._do_action("attack")
 for i in range(35): await physics_frame
 if training.dummy_hits != 1:
  _fail("dummy did not receive one practice hit")
  return
 if not voice.process_phrase("Алға!") or training.velocity_y >= 0.0:
  _fail("saved phrase did not trigger the assigned jump")
  return
 change_scene_to_file("res://scenes/voice_settings.tscn")
 await process_frame
 await process_frame
 var voice_screen = current_scene
 if voice_screen == null or voice_screen.name != "VoiceSettings":
  _fail("voice settings did not load")
  return
 voice_screen._switch_tab(true)
 if not voice_screen.list_scroll.visible:
  _fail("saved command list did not open")
  return
 print("Training unlock, dummy attack, custom voice binding and screen scope passed")
 quit(0)

func _fail(message: String) -> void:
 push_error(message)
 quit(1)
