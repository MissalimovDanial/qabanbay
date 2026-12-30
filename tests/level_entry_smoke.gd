extends SceneTree
## Checks that the chapter cover can hand off to playable chapters.

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 if root.get_node_or_null("GameSettings") == null:
  var settings = preload("res://scripts/settings_state.gd").new()
  settings.name = "GameSettings"
  root.add_child(settings)
 for path in ["res://scenes/main.tscn", "res://scenes/level_two.tscn", "res://scenes/level_three.tscn", "res://scenes/level_four.tscn", "res://scenes/level_five.tscn"]:
  change_scene_to_file(path)
  await process_frame
  await process_frame
  var game = current_scene
  if game == null or not game.chapter_screen.visible:
   push_error("Chapter cover did not open: " + path)
   quit(1)
   return
  game.set_physics_process(false)
  game.chapter_screen.start_requested.emit()
  if game.chapter_screen.visible or game.phase != game.Phase.INTRO:
   push_error("Start button did not enter the chapter: " + path)
   quit(1)
   return
  for i in range(game.INTRO.size()):
   game._advance()
  if game.phase != game.Phase.EXPLORE or game.get_viewport() == null:
   push_error("Chapter did not reach play: " + path)
   quit(1)
   return
  if path == "res://scenes/main.tscn":
   game.phase = game.Phase.CINEMATIC
   game.victory_timer = -1.0
   game.horse_fled = true
   game.horse_event = 4.0
   game.herd_contact_at = 0.0
   game.hero.x = game.ARENA_START + 40.0
   game.stride_moving = false
   game._tick_cinematic(0.016)
   if game.phase != game.Phase.ENCOUNTER or not game.panel.visible or game.countdown > 0.0:
    push_error("Boar dialogue did not appear before the countdown")
    quit(1)
    return
   game._advance()
   if game.phase != game.Phase.FIGHT or game.countdown <= 0.0:
    push_error("Boar dialogue did not lead into the countdown")
    quit(1)
    return
   game._finish_level()
   if game.story_portrait.speaker != "ерасыл":
    push_error("Erasyl's victory dialogue lost its portrait")
    quit(1)
    return
  else:
   game._finish_level()
   if game.story_portrait.speaker != "кабанбай":
    push_error("Kabanbay's victory dialogue lost its portrait: " + path)
    quit(1)
    return
  print("PLAYABLE:",path)
  game.audio.enabled=false
  game.queue_free()
  await process_frame
  await process_frame
 # Allow the audio mixer to release its last playback before the engine exits.
 await create_timer(.25).timeout
 print("PASS chapter covers enter gameplay")
 quit()
