extends SceneTree
## Regression check for chapter I -> pause -> campaign map -> chapter II.

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 if root.get_node_or_null("GameSettings") == null:
  var settings = preload("res://scripts/settings_state.gd").new()
  settings.name = "GameSettings"
  root.add_child(settings)
 change_scene_to_file("res://scenes/main.tscn")
 await process_frame
 await process_frame
 var first = current_scene
 if first == null:
  push_error("Chapter I did not open")
  quit(1)
  return
 first.set_physics_process(false)
 first._restart(false)
 first.phase = first.Phase.EXPLORE
 first.lesson_open = false
 first._toggle_pause()
 assert(first.paused and first.pause_overlay.visible)
 assert(not first.pause_overlay.handle_pointer(Vector2(150,120)))
 first.pause_overlay.handle_pointer(first.pause_overlay._exit_rect().get_center())
 for i in range(40):
  await process_frame
  if current_scene != first and current_scene != null: break
 if current_scene == first or current_scene == null:
  push_error("Could not leave chapter I from the pause menu")
  quit(1)
  return
 var map = current_scene
 assert(map.scene_file_path == "res://scenes/campaign_map.tscn")
 map.developer_mode = true
 map.selected = 1
 map._launch.call_deferred()
 for i in range(600):
  await process_frame
  if current_scene != map and current_scene != null:
   if current_scene.scene_file_path == "res://scenes/level_two.tscn":
    print("PASS pause -> map -> chapter II")
    quit()
    return
   break
 push_error("Chapter II did not open after leaving the pause menu")
 quit(1)
