extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1280, 720)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var map = load("res://scenes/campaign_map.tscn").instantiate()
 viewport.add_child(map)
 map.set_process(false)
 map.developer_mode = false
 map.completed.clear()
 for i in range(5): map.completed.append(false)
 map.unlocked_count = 1
 map._select(0)
 map._refresh_progress()
 var okay: bool = map.menu_button.size.x >= 180.0 and map.menu_button.size.y >= 56.0
 okay = okay and map.node_buttons.size() == 5
 for button in map.node_buttons:
  okay = okay and button.size.x >= 84.0
 map.node_buttons[1].pressed.emit()
 okay = okay and map.selected == 1 and map.detail_title.text != ""
 map._select(0)
 await process_frame
 await process_frame
 await process_frame
 var image := viewport.get_texture().get_image()
 var saved := image.save_png("res://docs/mobile-map-preview.png") == OK
 map.menu_button.pressed.emit()
 await process_frame
 await process_frame
 var returned: bool = current_scene != null and current_scene.scene_file_path == "res://scenes/main_menu.tscn"
 print("Mobile map: layout=", okay, " image=", saved, " menu=", returned)
 quit(0 if okay and saved and returned else 1)
