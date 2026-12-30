extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func capture(viewport: SubViewport,game,file_name:String) -> bool:
 game.queue_redraw()
 await process_frame
 await process_frame
 return viewport.get_texture().get_image().save_png("res://docs/"+file_name)==OK

func advance(game,seconds:float) -> void:
 for i in range(ceili(seconds*60.0)):
  game._physics_process(1.0/60.0)

func run() -> void:
 var viewport:=SubViewport.new()
 viewport.size=Vector2i(1280,720)
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var game=load("res://scenes/main.tscn").instantiate()
 viewport.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled=false
 game._restart(false)
 game.training_stage=6
 game.lesson_open=false
 game.npc_passed=true
 game.phase=game.Phase.FIGHT
 game.hero=Vector2(game.boar.x-140.0,game.FLOOR_Y)
 game.camera_x=game.hero.x-500.0
 game.boar_hp=0
 game._win()
 advance(game,0.5)
 var okay:bool=await capture(viewport,game,"level1-return-start.png")
 advance(game,1.4)
 okay=okay and await capture(viewport,game,"level1-return-follow.png")
 advance(game,0.4)
 okay=okay and await capture(viewport,game,"level1-return-camera-stop.png")
 print("FINISH_PREVIEW_OK=",okay)
 quit(0 if okay else 1)
