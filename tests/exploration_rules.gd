extends SceneTree
func _initialize()->void:
 call_deferred("run")
func make_scene(name:String):
 var g=load("res://scenes/"+name+".tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 g.audio.enabled=false
 g._restart(false)
 return g
func run()->void:
 var g=make_scene("main")
 g.elder_intro=0.0
 g.training_stage=6
 g.lesson_open=false
 g.touch_actions.clear()
 assert(g.sectors.is_empty(),"The first chapter contains no Dzungar troops")
 var secret:Dictionary=g.stage.doors.filter(func(d):return d.kind=="secret")[0]
 var shaft: Dictionary = g.route_depths.filter(func(r): return r.span.x < secret.at.x and r.span.y > secret.at.x)[0]
 assert(shaft.span.y - shaft.span.x >= 550 and shaft.depth >= 210,"The cave entrance is a broad shaft")
 for i in range(30):
  var x:=lerpf(shaft.span.x,shaft.span.y,i/29.0)
  assert(is_equal_approx(g._floor_at(x),g.FLOOR_Y),"Intact trail completely covers the hidden shaft")
 g.hero=Vector2(shaft.span.x-12,g.FLOOR_Y)
 g.hp=1
 g.camera_x=secret.at.x-500
 g.camera_y=175
 var tap:=InputEventScreenTouch.new()
 tap.pressed=true
 g.touch_actions = {"right":true,"run":true,"jump":true}
 var cracked:=false
 var fell_outdoors:=false
 for i in range(240):
  g._tick(1.0/60)
  cracked=cracked or (g.exploration.collapsing and shaft.covered)
  fell_outdoors=fell_outdoors or (g.exploration.collapsing and not shaft.covered and g.hero.y>g.FLOOR_Y+35)
  g.touch_actions.jump=false
  if g.exploration.inside:
   break
 g.touch_actions.clear()
 assert(cracked and fell_outdoors and not shaft.covered,"The surface cracks underfoot, then gives way before the room transition")
 assert(g.exploration.inside and not g.exploration.room_grounded,"The sinkhole drops the player into the cave")
 assert(g.exploration.cave_guards.is_empty(),"The boar is the only enemy in chapter one")
 var world_position:Vector2=g.hero
 assert(g.exploration.entry_fall)
 for i in range(90):
  g.exploration.step(1.0/60)
  if g.exploration.room_grounded:break
 assert(not g.exploration.entry_fall and g.exploration.landing_left>0)
 assert(is_equal_approx(g.exploration.room_y,g.exploration.ROOM_FLOOR))
 for i in range(960):
  g.touch_actions={"right":true,"run":true}
  g.exploration.step(1.0/60)
  if g.exploration.drunk: break
 assert(g.exploration.room_camera_x>500 and g.hero==world_position)
 g._advance_drink(1.0)
 assert(g.exploration.drunk and g.hp==g.MAX_HP)
 g.exploration.room_x=g.exploration.CAVE_EXIT-10.0
 g.exploration.room_camera_x=g.exploration.CAVE_WIDTH-1280.0
 tap.position=Vector2(g.exploration.CAVE_EXIT-g.exploration.room_camera_x,500)
 g.touch_actions.right=true
 g._tick(0.05)
 assert(not g.exploration.inside and absf(g.hero.y-g._floor_at(g.hero.x))<0.01)
 g.touch_actions.clear()
 g.checkpoint_x=180
 g.hero=Vector2(1055,550)
 g._tick(0.01)
 assert(g.checkpoint and g.checkpoint_x==1050)
 g.hp=0
 g.phase=g.Phase.LOST
 g._retry()
 assert(g.hp==g.MAX_HP and g.hero.x==1050,"Death returns to activated checkpoint")
 var lake: Rect2 = g.stage.scenic_lakes[0]
 assert(g.stage.lakes.is_empty() and g.route_platforms.is_empty(),"The lake is behind the trail")
 for i in range(100):
  var trail_x := lerpf(lake.position.x, lake.end.x, i/99.0)
  assert(is_equal_approx(g._floor_at(trail_x), g.FLOOR_Y),"The shore is passable on foot")
 g.checkpoint_x=g.ARENA_START+80
 g.hp=0
 g.phase=g.Phase.LOST
 g._retry()
 assert(g.phase==g.Phase.FIGHT and g.boar_hp==g.boss_max_hp,"Boss checkpoint resumes the actual fight")
 g.free()
 var mounted=make_scene("level_two")
 var later_cave:Dictionary=mounted.stage.doors.filter(func(d):return d.kind=="secret")[0]
 mounted.exploration.enter(later_cave, true)
 assert(mounted.exploration.cave_guards[1].bow,"An archer guards a cave in the war chapters")
 mounted.exploration.leave(false)
 mounted.hero=Vector2(2000,550)
 mounted.touch_actions.jump=true
 mounted._tick(0.01)
 assert(absf(mounted.vertical_speed)<720,"Mounted jump has a limited impulse")
 var door:Dictionary=mounted.stage.doors.filter(func(d):return d.kind=="passage")[0]
 mounted.hero=door.at-Vector2(100,0)
 mounted.exploration.enter(door)
 mounted.exploration.cleared[str(door.at.x)]=true
 mounted.exploration.leave(true)
 assert(mounted.hero.x>door.at.x+200,"Pass-through yurt exits on the far side")
 mounted.free()
 await create_timer(0.25).timeout
 print("Exploration passed: unavoidable drop, peaceful training cave, archer, level cave floor, kumys, checkpoints, lakeside trail and yurt passage")
 quit()
