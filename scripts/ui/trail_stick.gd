extends Control

const JOYSTICK_ICON := preload("res://art/ui/control_joystick.png")

var owner_id := -1
var displacement := Vector2.ZERO

func _ready() -> void:
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func release() -> void:
 owner_id = -1
 displacement = Vector2.ZERO
 queue_redraw()

func track(index: int, point: Vector2, pressed: bool, starting: bool) -> bool:
 var offset := point - get_global_rect().get_center()
 if starting and owner_id == -1 and offset.length() <= size.x * 0.52:
  owner_id = index
 if owner_id != index: return false
 if pressed:
  displacement = (offset / (size.x * 0.34)).limit_length(1.0)
  queue_redraw()
 else:
  release()
 return true

func _draw() -> void:
 var scale := minf(size.x, size.y) / 100.0
 draw_set_transform((size - Vector2(100, 100) * scale) * 0.5, 0.0, Vector2.ONE * scale)
 var p := Vector2(50, 50)
 draw_texture_rect(JOYSTICK_ICON, Rect2(0, 0, 100, 100), false)
 var thumb := p + displacement * 23.0
 draw_circle(thumb + Vector2(1, 2), 14, Color(0.01, 0.08, 0.1, 0.5))
 draw_circle(thumb, 14, Color("e9bd70"))
 draw_circle(thumb, 12, Color("0b6470") if owner_id != -1 else Color("134a53"))
 draw_colored_polygon(PackedVector2Array([thumb+Vector2(0,-6),thumb+Vector2(6,0),thumb+Vector2(0,6),thumb+Vector2(-6,0)]),Color("f7d791"))
 if owner_id != -1 and absf(displacement.x) >= 0.95:
  draw_arc(p, 46, 0, TAU, 64, Color("59d798"), 3.0, false)
 draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
