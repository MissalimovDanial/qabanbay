@tool
extends Button

@export var action := "attack"
@export var super_symbol := false
@export_range(0.0, 1.0) var charge_ratio := 1.0:
 set(value):
  var next := clampf(value, 0.0, 1.0)
  if is_equal_approx(charge_ratio, next): return
  charge_ratio = next
  if action == "power" and material is ShaderMaterial:
   (material as ShaderMaterial).set_shader_parameter("charged", 1.0 if next >= 1.0 else 0.0)
  queue_redraw()

const GOLD := Color("e9bd70")
const LIGHT := Color("ffe0a0")
const IVORY := Color("fff1ca")
const JUMP_ICON := preload("res://art/ui/control_jump.png")
const ATTACK_ICON := preload("res://art/ui/control_attack.png")
const POWER_ICON := preload("res://art/ui/control_power.png")

func _ready() -> void:
 mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 tooltip_text = {"jump":"Прыжок", "attack":"Удар копьём", "power":"Сильный удар", "pause":"Пауза"}.get(action, "")
 if action == "power":
  var shader := Shader.new()
  shader.code = "shader_type canvas_item; uniform float charged = 0.0; void fragment() { float gray = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114)); COLOR.rgb = mix(vec3(gray * 0.78), COLOR.rgb, charged); }"
  var shader_material := ShaderMaterial.new()
  shader_material.shader = shader
  shader_material.set_shader_parameter("charged", 1.0 if charge_ratio >= 1.0 else 0.0)
  material = shader_material

func _draw() -> void:
 var scale := minf(size.x, size.y) / 100.0
 draw_set_transform((size - Vector2(100, 100) * scale) * 0.5, 0.0, Vector2.ONE * scale)
 var c := Vector2(50, 50)
 if action != "pause":
  var icon: Texture2D = JUMP_ICON if action == "jump" else POWER_ICON if action == "power" else ATTACK_ICON
  draw_texture_rect(icon, Rect2(0, 0, 100, 100), false)
  if is_pressed():
   draw_arc(c, 47, 0, TAU, 64, IVORY, 3.0, false)
  draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
  return
 draw_circle(c + Vector2(1, 3), 48, Color(0.02, 0.06, 0.08, 0.4))
 draw_circle(c, 47, Color("35271f"))
 draw_circle(c, 44, GOLD)
 draw_circle(c, 40, Color("642e2a"))
 draw_circle(c, 37, Color("f7d791"))
 draw_circle(c, 34, Color("123f46"))
 draw_circle(c, 31, Color("0a5360") if action == "power" and charge_ratio >= 1.0 else Color("103b43"))
 if action == "power":
  if charge_ratio >= 1.0:
   draw_arc(c, 33, 0, TAU, 48, Color("ffe2a0"), 2.0, false)
  if charge_ratio > 0.0 and charge_ratio < 1.0:
   draw_arc(c, 33, PI * 0.5, PI * (0.5 + charge_ratio * 2.0), 48, GOLD, 3.0, false)
 for axis in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
  var p: Vector2 = c + axis * 40.0
  var tangent: Vector2 = Vector2(-axis.y, axis.x)
  draw_colored_polygon(PackedVector2Array([p-axis*5.0,p+tangent*4.0,p+axis*5.0,p-tangent*4.0]),IVORY)
 for sign_x in [-1.0,1.0]:
  for sign_y in [-1.0,1.0]:
   var ornament := c + Vector2(sign_x*25.0,sign_y*25.0)
   draw_line(ornament,ornament+Vector2(-sign_x*5.0,0),GOLD,2.0,false)
   draw_line(ornament+Vector2(-sign_x*5.0,0),ornament+Vector2(-sign_x*5.0,-sign_y*5.0),GOLD,2.0,false)
 match action:
  "jump": _draw_jump(c)
  "attack", "power": _draw_spear(c, action == "power")
  "pause":
   draw_rect(Rect2(34, 31, 11, 38), IVORY)
   draw_rect(Rect2(55, 31, 11, 38), IVORY)
   draw_rect(Rect2(34, 31, 11, 4), GOLD)
   draw_rect(Rect2(55, 31, 11, 4), GOLD)
 if is_pressed(): draw_arc(c, 46, 0, TAU, 48, IVORY, 3.0, false)
 draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_jump(c: Vector2) -> void:
 draw_line(c + Vector2(-20, 21), c + Vector2(17, 21), IVORY, 2.5, false)
 draw_colored_polygon(PackedVector2Array([c + Vector2(-18, 6), c + Vector2(-15, -11), c + Vector2(0, -9), c + Vector2(2, 4), c + Vector2(18, 6), c + Vector2(20, 14), c + Vector2(1, 16), c + Vector2(-18, 13)]), IVORY)
 draw_colored_polygon(PackedVector2Array([c + Vector2(-12, 9), c + Vector2(15, 9), c + Vector2(17, 14), c + Vector2(-12, 14)]), LIGHT)
 draw_line(c + Vector2(19, -12), c + Vector2(19, -26), IVORY, 3, false)
 draw_colored_polygon(PackedVector2Array([c + Vector2(12, -20), c + Vector2(19, -29), c + Vector2(26, -20)]), IVORY)

func _draw_spear(c: Vector2, powerful: bool) -> void:
 var tail := c + Vector2(-23, 22)
 var neck := c + Vector2(9, -10)
 draw_line(tail, neck, Color("7b4a2c"), 7, false)
 draw_line(tail, neck, LIGHT, 2, false)
 draw_circle(tail, 4, LIGHT)
 draw_line(c + Vector2(2, -3), c + Vector2(11, 6), GOLD, 3, false)
 draw_colored_polygon(PackedVector2Array([c + Vector2(7, -9), c + Vector2(13, -18), c + Vector2(28, -27), c + Vector2(19, -12), c + Vector2(10, -6)]), IVORY)
 draw_line(c + Vector2(13, -16), c + Vector2(23, -23), Color("8bd9dc"), 2, false)
 if powerful:
  var tip := c + Vector2(27, -28)
  draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -10), tip + Vector2(3, -3), tip + Vector2(10, 0), tip + Vector2(3, 3), tip + Vector2(0, 10), tip + Vector2(-3, 3), tip + Vector2(-10, 0), tip + Vector2(-3, -3)]), Color("ffc86b"))
  draw_circle(tip, 3, IVORY)
  for offset in [-12.0,0.0,12.0]:
   draw_line(c+Vector2(-28,offset-3),c+Vector2(-20,offset-8),GOLD,3.0,false)
