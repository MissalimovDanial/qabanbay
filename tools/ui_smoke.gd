extends SceneTree

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.set_physics_process(false)
 game.audio.enabled = false
 game._restart(false)
 game.phase = game.Phase.EXPLORE
 game._lesson(5,"power","Сильный удар","Для тренировки удар готов. Нажми светящуюся кнопку с копьём. В бою она заряжается от попаданий.")
 var okay: bool = game.pause_button != null and game.action_buttons.size() == 3
 okay = okay and game.super_charge_hits == game.SUPER_REQUIRED_HITS
 okay = okay and game.heading.text == "Сильный удар"
 okay = okay and not game.body.text.contains("клавиатур")
 okay = okay and game.pause_overlay != null and not game.pause_overlay.visible
 game.hero = Vector2(game.boar.x-140.0,game.FLOOR_Y)
 game.facing = 1.0
 okay = okay and game._weapon_rect().intersects(Rect2(game.boar.x-48.0,game.FLOOR_Y-105.0,96.0,105.0))
 var before_run:float=game.hero.x
 game._win()
 for i in range(140):game._physics_process(0.016)
 okay = okay and game.hero.x<before_run and game.facing<0.0
 var locked_camera:float=game.camera_x
 var running_x:float=game.hero.x
 for i in range(25):game._physics_process(0.016)
 okay = okay and absf(game.camera_x-locked_camera)<0.01 and game.hero.x<running_x
 var touch_overlay = load("res://scripts/ui/level_pause.gd").new()
 touch_overlay.size = Vector2(1280,720)
 root.add_child(touch_overlay)
 var taps := [0,0]
 touch_overlay.resume_requested.connect(func():taps[0]+=1)
 touch_overlay.exit_requested.connect(func():taps[1]+=1)
 var touch:=InputEventScreenTouch.new()
 touch.pressed=true
 touch.position=touch_overlay._resume_rect().get_center()
 touch_overlay._gui_input(touch)
 touch.position=touch_overlay._exit_rect().get_center()
 touch_overlay._gui_input(touch)
 okay = okay and taps == [1,1]
 touch.position=touch_overlay._skull_rect().get_center()
 touch_overlay._gui_input(touch)
 okay = okay and touch_overlay.graph_open
 touch.position=touch_overlay._resume_rect().get_center()
 touch_overlay._gui_input(touch)
 okay = okay and taps == [1,1]
 touch.position=touch_overlay._skull_rect().get_center()
 touch_overlay._gui_input(touch)
 okay = okay and not touch_overlay.graph_open
 touch_overlay.set_data(0.47,0.72,[0,1,0,2,0,0,1,0,0,0,0,0])
 touch_overlay.set_route_map(2,[0.125,0.270,0.276,0.510],[],180.0,17872.0)
 touch.position=touch_overlay._skull_rect().get_center()
 touch_overlay._gui_input(touch)
 var chart:Rect2=touch_overlay._chart_rect()
 touch.position=Vector2(chart.position.x+chart.size.x*0.510,chart.get_center().y)
 touch_overlay._gui_input(touch)
 okay = okay and touch_overlay.map_chapter==2 and absf(touch_overlay.selected_death-0.510)<0.001
 print("UI_SMOKE_OK=",okay)
 quit(0 if okay else 1)
