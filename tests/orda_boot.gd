extends SceneTree
func _initialize()->void:call_deferred("test")
func test()->void:
	for key in ["main_menu","modes","armory","settings","voice_settings","arena"]:
		var pack=load("res://scenes/"+key+".tscn")
		var node=pack.instantiate()
		root.add_child(node)
		await process_frame
		await process_frame
		print("OPEN ",key," ",node.get_child_count())
		node.queue_free()
		await process_frame
	quit()
