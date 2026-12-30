extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled = false
 game.phase = game.Phase.EXPLORE
 game.lesson_open = false
 game.paused = true
 game.chapter_screen.hide()
 game.pause_overlay.set_data(0.25,0.5,[])
 game.pause_overlay.show()
 game._refresh_ui()
 await process_frame
 var overlay:Control=game.pause_overlay
 var center:Vector2=overlay.get_global_rect().position+overlay._skull_rect().get_center()
 print("PAUSE_INPUT_LAYOUT=",overlay.visible," size=",overlay.size," rect=",overlay.get_global_rect()," skull=",center," panel=",game.panel.visible," screen=",game.chapter_screen.visible," controls=",game.controls.visible)
 var mouse:=InputEventMouseButton.new()
 mouse.button_index=MOUSE_BUTTON_LEFT
 mouse.pressed=true
 mouse.position=center
 root.push_input(mouse,true)
 await process_frame
 print("PAUSE_INPUT_MOUSE_OPEN=",overlay.graph_open)
 var okay:bool=overlay.graph_open
 overlay.graph_open=false
 game.chapter_screen.show()
 var touch:=InputEventScreenTouch.new()
 touch.index=0
 touch.pressed=true
 touch.position=center
 root.push_input(touch,true)
 await process_frame
 print("PAUSE_INPUT_TOUCH_OPEN=",overlay.graph_open)
 okay=okay and overlay.graph_open
 print("PAUSE_INPUT_OK=",okay)
 quit(0 if okay else 1)
