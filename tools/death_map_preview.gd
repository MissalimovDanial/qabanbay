extends SceneTree

const Land = preload("res://scripts/landform.gd")
const SCENES := [
 "res://scenes/main.tscn",
 "res://scenes/level_two.tscn",
 "res://scenes/level_three.tscn",
 "res://scenes/level_four.tscn",
 "res://scenes/level_five.tscn"
]

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var viewport := SubViewport.new()
 viewport.size = Vector2i(1280,720)
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var overlay = load("res://scripts/ui/level_pause.gd").new()
 overlay.size = Vector2(1280,720)
 viewport.add_child(overlay)
 var okay := true
 for chapter in range(1,6):
  var scene:Node = load(SCENES[chapter-1]).instantiate()
  var layout:Node = scene.get_node("Layout")
  var stage:Dictionary = layout.data()
  var route:Array = Land.covered_trail(stage.ravines,stage.doors)
  var points:Array = [0.125,0.270,0.276,0.510]
  overlay.set_data(0.47,0.72,[0,1,0,2,0,0,1,0,0,0,0,0])
  overlay.set_route_map(chapter,points,route,stage.hero_spawn.x,stage.world_end)
  overlay.graph_open = true
  overlay.queue_redraw()
  await process_frame
  await process_frame
  await process_frame
  var path := "res://docs/death-map-chapter-%d.png" % chapter
  okay = viewport.get_texture().get_image().save_png(path) == OK and okay
  scene.free()
 print("DEATH_MAP_PREVIEW_OK=",okay)
 quit(0 if okay else 1)
