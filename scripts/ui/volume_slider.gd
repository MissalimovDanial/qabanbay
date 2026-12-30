extends Control

signal value_changed(value: float)

const GOLD := Color("e9c781")
const BRONZE := Color("b68b53")
const TRACK := Color("102a2d")

var value := 80.0
var mouse_dragging := false
var touch_index := -1

func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_STOP
 focus_mode = Control.FOCUS_ALL
 mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 queue_redraw()

func set_value(new_value: float) -> void:
 var next := clampf(roundf(new_value), 0.0, 100.0)
 if is_equal_approx(next, value):
  return
 value = next
 queue_redraw()
 value_changed.emit(value)

func _track_start() -> float:
 return 8.0

func _track_end() -> float:
 return size.x - 8.0

func _set_from_position(x: float) -> void:
 set_value((x - _track_start()) / (_track_end() - _track_start()) * 100.0)

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
  mouse_dragging = event.pressed
  if event.pressed:
   _set_from_position(event.position.x)
  accept_event()
 elif event is InputEventMouseMotion and mouse_dragging:
  _set_from_position(event.position.x)
  accept_event()
 elif event is InputEventScreenTouch:
  if event.pressed and touch_index == -1:
   touch_index = event.index
   _set_from_position(event.position.x)
   accept_event()
  elif not event.pressed and touch_index == event.index:
   touch_index = -1
   accept_event()
 elif event is InputEventScreenDrag and touch_index == event.index:
  _set_from_position(event.position.x)
  accept_event()
 elif event is InputEventKey and event.pressed:
  if event.keycode in [KEY_LEFT, KEY_A]:
   set_value(value - 5.0)
   accept_event()
  elif event.keycode in [KEY_RIGHT, KEY_D]:
   set_value(value + 5.0)
   accept_event()

func _draw() -> void:
 var left := _track_start()
 var right := _track_end()
 var width := right - left
 var y := size.y * 0.5
 draw_rect(Rect2(left, y - 7, width, 14), TRACK)
 draw_rect(Rect2(left, y - 7, width, 14), BRONZE, false, 1.0)
 var filled := width * value / 100.0
 if filled > 0.0:
  draw_rect(Rect2(left, y - 6, filled, 12), BRONZE)
 var grip_x := left + filled
 draw_rect(Rect2(grip_x - 5, y - 16, 10, 32), Color("2d3530"))
 draw_rect(Rect2(grip_x - 4, y - 15, 8, 30), GOLD)
 draw_rect(Rect2(grip_x - 4, y - 15, 8, 30), Color("fff1bf"), false, 1.0)
