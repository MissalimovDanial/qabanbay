extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var failed:=false
 for level in ["level_four","level_five","level_two","level_three","main"]:
  var game=load("res://scenes/%s.tscn"%level).instantiate()
  root.add_child(game)
  game.set_physics_process(false)
  await process_frame
  game.audio.enabled=false
  game.chapter_screen.start_requested.emit()
  while game.phase==game.Phase.INTRO: game._advance()
  var start:float=game.hero.x
  var walked:=false
  var ran:=false
  var jumped:=false
  for i in range(300):
   if game.lesson_open: game._advance()
   if game.phase==game.Phase.ENCOUNTER: game._advance()
   game.touch_actions.right=true
   game.touch_actions.run=i>=160
   game.touch_actions.jump=i==208
   game._physics_process(1.0/60)
   walked=walked or (game.stride_moving and not game.stride_sprinting)
   ran=ran or (game.stride_moving and game.stride_sprinting)
   jumped=jumped or game.vertical_speed < -100
   if i%4==0:
    await process_frame
  print(level," walk=",walked," run=",ran," jump=",jumped," landed=",game.grounded," dx=",game.hero.x-start," marks=",game.ground_marks.size()," phase=",game.phase," paused=",game.paused)
  if not walked or (game.chapter_number>1 and not (ran and jumped and game.grounded)) or game.ground_marks.is_empty(): failed=true
  game.queue_free()
  await process_frame
 quit(int(failed))
