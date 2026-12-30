extends SceneTree

# Bake the horse and the rider into one texture cell for each animation frame.
const Motion = preload("res://scripts/chapter_two_motion.gd")
const CELL := Vector2i(320,280)
const FOOT := Vector2(125,220)
const CLIPS := ["ride_idle","ride_idle_grip","ride_idle_tight","ride_walk","ride_run_calm","ride_accel","ride_run","ride_walk_tight","ride_release","ride_jump","ride_strike","ride_move_strike","ride_hurt","ride_drink","ride_super","ride_move_super","ride_victory"]

class MountedFrame extends Node2D:
 var clip:String="ride_idle"
 var phase:float=0.0
 var gait_phase:float=0.0
 func _draw() -> void:
  if clip=="ride_victory":
   Motion.paint_victory_rear_source(self,FOOT,1.0,phase/7.0)
  elif clip=="ride_super":
   Motion.paint_source(self,"ride_strike",phase,FOOT,1.0,Color.WHITE,true)
  elif clip=="ride_move_super":
   Motion.paint_source(self,"ride_move_strike",phase,FOOT,1.0,Color.WHITE,true,gait_phase)
  elif clip=="ride_move_strike":
   Motion.paint_source(self,clip,phase,FOOT,1.0,Color.WHITE,false,gait_phase)
  else:
   Motion.paint_source(self,clip,phase,FOOT,1.0)

func _initialize() -> void:
 call_deferred("build")

func build() -> void:
 var output_dir:=ProjectSettings.globalize_path("res://art/animation/chapter2/combined")
 DirAccess.make_dir_recursive_absolute(output_dir)
 var viewport:=SubViewport.new()
 viewport.size=CELL
 viewport.transparent_bg=true
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var actor:=MountedFrame.new()
 viewport.add_child(actor)
 for clip in CLIPS:
  var moving_attack:bool=clip in ["ride_move_strike","ride_move_super"]
  var atlas:=Image.create(CELL.x*(6 if moving_attack else 3),CELL.y*(6 if moving_attack else 2),false,Image.FORMAT_RGBA8)
  atlas.fill(Color.TRANSPARENT)
  for action_frame in range(6):
   for gait_frame in range(6 if moving_attack else 1):
    actor.clip=clip
    actor.phase=float(action_frame)
    actor.gait_phase=float(gait_frame)
    actor.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var rendered:=viewport.get_texture().get_image()
    var cell:=Vector2i(gait_frame*CELL.x,action_frame*CELL.y) if moving_attack else Vector2i((action_frame%3)*CELL.x,floori(float(action_frame)/3.0)*CELL.y)
    atlas.blit_rect(rendered,Rect2i(Vector2i.ZERO,CELL),cell)
  var path:=output_dir.path_join(clip+".png")
  var error:=atlas.save_png(path)
  if error!=OK:
   push_error("Could not bake %s: %s" % [clip,error])
   quit(1)
   return
  print("BAKED ",clip," ",path)
 viewport.queue_free()
 await process_frame
 quit()
