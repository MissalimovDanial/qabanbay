extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 DirAccess.make_dir_recursive_absolute("res://docs/screenshots")
 for spec in [["main",2200.0,"final-zaysan"],["level_two",9000.0,"final-aul-road"],["level_three",13000.0,"final-duel"],["level_four",14700.0,"final-slope"],["level_five",15600.0,"final-clash"]]:
  var game=load("res://scenes/%s.tscn" % spec[0]).instantiate()
  root.add_child(game)
  game.set_physics_process(false)
  game.audio.enabled=false
  game._restart(false)
  game.phase=game.Phase.EXPLORE
  game.chapter_screen.hide()
  game.panel.hide()
  game.hero=Vector2(spec[1],550.0)
  game.camera_x=maxf(0.0,game.hero.x-430.0)
  game.clock=15.0 if game.chapter_number==4 else 3.0
  game.weather.tick(1.0,game.clock,game.chapter_number,game.hero.x,game.ARENA_START)
  game.weather_tone.color=game.weather.light
  game.scenic_parallax.scroll_offset=Vector2(-game.camera_x*0.18+game.clock*6.0,0.0)
  if game.chapter_number==5:
   game.cover_time=6.0
   game.battle_dust.position=Vector2(640,456)
   game.battle_dust.emitting=true
  game._sync_layers()
  game.queue_redraw()
  for frame in range(70 if game.chapter_number==5 else 5):
   await process_frame
  var capture:Image=root.get_texture().get_image()
  var path:="res://docs/screenshots/%s.png" % spec[2]
  print(spec[2]," saved=",capture.save_png(path)==OK)
  game.queue_free()
  await process_frame
 quit()
