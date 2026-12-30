extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for scene in ["level_four","level_five"]:
		var g=load("res://scenes/%s.tscn"%scene).instantiate()
		root.add_child(g)
		g.set_physics_process(false)
		g.audio.enabled=false
		g.chapter_screen.start_requested.emit()
		while g.phase==g.Phase.INTRO:g._advance()
		var start:float=g.hero.x
		for n in range(82):
			g.keys[KEY_D]=true
			g.keys[KEY_K]=n>=38
			g._physics_process(1.0/60)
			if n in [0,1,16,39,58,81]:
				await process_frame
				await process_frame
		if g.hero.x<=start+50 or g.ground_marks.size()<2 or g._is_mounted() or not g.stride_moving:
			push_error("%s did not walk. x=%s, phase=%s marks=%s"%[scene,g.hero.x,g.phase,g.ground_marks.size()])
			quit(1)
			return
		print("PASS ",scene," walk + sprint ",g.hero.x-start,"px, ",g.ground_marks.size()," steps")
		g.queue_free()
		await process_frame
	quit()
