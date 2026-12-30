extends SceneTree
const Motion = preload("res://scripts/youth_motion.gd")

class Preview extends Node2D:
 const Motion = preload("res://scripts/youth_motion.gd")
 func _draw() -> void:
  draw_rect(Rect2(0, 0, 1240, 920), Color("173039"))
  var clips := ["walk", "run", "jump", "attack", "super", "drink", "idle"]
  for row in range(clips.size()):
   var y := 130.0 + row * 125.0
   draw_line(Vector2(0, y), Vector2(1240, y), Color("648579"), 1.0)
   for frame in range(6):
    Motion.paint(self, clips[row], 0.0 if clips[row] == "idle" else float(frame), Vector2(90 + frame * 190, y), 1.0)

func _initialize() -> void:
 call_deferred("_render_preview")

func _render_preview() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1240, 920)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 viewport.add_child(Preview.new())
 await process_frame
 await process_frame
 await process_frame
 var image := viewport.get_texture().get_image()
 print("preview image: ", image.get_size())
 image.save_png("res://docs/first-level-animation-preview.png")
 quit()
