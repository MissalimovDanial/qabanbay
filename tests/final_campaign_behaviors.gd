extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var first=load("res://scenes/main.tscn").instantiate()
 root.add_child(first)
 first.set_physics_process(false)
 first.audio.enabled=false
 first._restart(false)
 first.phase=first.Phase.EXPLORE
 first.panel.hide()
 first.hero=Vector2(1340.0,550.0)
 for step in range(3):
  first.clock+=0.35
  first.attack_timer=0.0
  first.attack_buffer=0.25
  first._attack()
  assert(first.combo_step==step+1,"Tap sequence lost its combo step")
  first.attack_timer=0.12
  first._resolve_attack()
  assert(first.dummy_hp==2-step,"Training target did not receive a hit")
 assert(first._strike_damage()==2,"Third attack lacks the finisher")
 assert(first.hitstop_left>0.0,"Impact has no brief hit pause")
 first.queue_free()
 await process_frame

 var second=load("res://scenes/level_two.tscn").instantiate()
 root.add_child(second)
 second.set_physics_process(false)
 second.audio.enabled=false
 second._restart(false)
 second.phase=second.Phase.EXPLORE
 second.panel.hide()
 second.hero.x=1100.0
 assert(second._try_prebattle(),"Chapter II dialogue trigger missing")
 second._advance()
 assert(second.phase==second.Phase.ENCOUNTER and second.prebattle_index==1,"Chapter II reply missing")
 second._advance()
 assert(second.phase==second.Phase.EXPLORE,"Chapter II dialogue blocks play")
 second.recent_attacks.assign([1,2,3,1,2])
 second.combo_step=3
 assert(second._predicts_next(),"Enemies cannot recognize a repeated sequence")
 second.hero=Vector2(1100.0,550.0)
 second.facing=1.0
 second.attack_timer=0.13
 second.guards.clear()
 second.guards.append({"id":0,"zone":Vector2(900.0,1600.0),"x":1190.0,"floor":550.0,"hp":5,"state":"patrol","age":4.0,"mounted":true,"bow":false,"facing":-1.0,"hit":0.0,"timer":0.0,"moving":false,"down":0.0,"stride":0.0})
 second.combo_step=1
 second.recent_attacks.assign([1,1,1,1,1])
 second._resolve_attack()
 assert(second.guards[0].hp==5 and float(second.guards[0].get("brace_until",0.0))>4.0,"Predicted strike was not guarded")
 second.combo_step=3
 second.recent_attacks.assign([1,2,3,1,2])
 second.swing_hits.clear()
 second.attack_timer=0.13
 second.guards[0].state="patrol"
 second.guards[0].x=1190.0
 second._resolve_attack()
 assert(second.guards[0].hp==3,"Varied finisher should land")
 second.queue_free()
 await process_frame

 var fifth=load("res://scenes/level_five.tscn").instantiate()
 root.add_child(fifth)
 fifth.set_physics_process(false)
 fifth.audio.enabled=false
 fifth._restart(false)
 fifth.phase=fifth.Phase.EXPLORE
 fifth.panel.hide()
 fifth.hero.x=fifth.ARENA_START-3400.0
 assert(fifth._try_prebattle(),"Chapter V dialogue trigger missing")
 fifth._advance()
 fifth._advance()
 assert(fifth.phase==fifth.Phase.EXPLORE,"Chapter V dialogue blocks play")
 fifth.weather.tick(0.25,12.0,5,fifth.ARENA_START-2800.0,fifth.ARENA_START)
 assert(fifth.weather.dust_strength>0.0,"Battle storm never begins")
 fifth.queue_free()
 await process_frame
 print("PASS combo, impacts, adaptive guard memory, chapter II/V dialogue and battle weather")
 quit()
