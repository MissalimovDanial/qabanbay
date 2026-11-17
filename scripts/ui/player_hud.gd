extends Control

const GOLD := Color("#d7b374")
const INK := Color("#102b34")
const BOLT := [Vector2(12,0),Vector2(26,0),Vector2(18,11),Vector2(26,11),Vector2(7,32),Vector2(12,18),Vector2(3,18)]

var portrait: Texture2D
var portrait_region: Rect2
var heart: Texture2D
var empty_heart: Texture2D
var health := 6
var stamina_percent := 100
var exhausted := false
var chapter_age := 1

func configure(frames: SpriteFrames, age: int, full_heart: Texture2D, lost_heart: Texture2D) -> void:
 chapter_age = age
 portrait = frames.get_frame_texture("idle", 0)
 if age == 1:
  portrait_region = Rect2(166, 63, 63, 63)
 elif age <= 3:
  portrait_region = Rect2(156, 24, 65, 65)
 else:
  portrait_region = Rect2(154, 18, 82, 82)
 heart = full_heart
 empty_heart = lost_heart

func update_status(new_health: int, new_stamina: float, is_exhausted: bool) -> void:
 var percent := clampi(roundi(new_stamina), 0, 100)
 if health == new_health and stamina_percent == percent and exhausted == is_exhausted:
  return
 health = new_health
 stamina_percent = percent
 exhausted = is_exhausted
 queue_redraw()

func _draw() -> void:
 if portrait == null:
  return
 # All values are aligned to the pixel grid, so this HUD stays sharp on phones.
 draw_rect(Rect2(3, 5, 315, 103), Color(0.03, 0.05, 0.06, 0.42))
 draw_rect(Rect2(0, 0, 315, 103), INK)
 draw_rect(Rect2(0, 0, 315, 103), GOLD, false, 2)
 draw_rect(Rect2(8, 8, 78, 78), Color("#31585b"))
 draw_texture_rect_region(portrait, Rect2(10, 10, 74, 74), portrait_region)
 draw_rect(Rect2(8, 8, 78, 78), GOLD, false, 1)
 _ornament(Vector2(92, 13), 1.0)
 _ornament(Vector2(300, 13), -1.0)
 var hero_name := "ЕРАСЫЛ" if chapter_age == 1 else "КАБАНБАЙ"
 var rank := "ЮНЫЙ ВОИН" if chapter_age == 1 else "БАТЫР" if chapter_age <= 3 else "ОПЫТНЫЙ БАТЫР"
 draw_string(ThemeDB.fallback_font, Vector2(97, 23), hero_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("fff0cb"))
 draw_string(ThemeDB.fallback_font, Vector2(97, 37), rank, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("a6d7cb"))
 draw_line(Vector2(94, 42), Vector2(304, 42), Color("628384"), 1)
 for index in range(6):
  var icon := heart if index < health else empty_heart
  draw_texture_rect(icon, Rect2(97 + index * 34, 49, 27, 25), false)
 for index in range(5):
  var fill := clampf((stamina_percent - index * 20) / 20.0, 0.0, 1.0)
  var origin := Vector2(98 + index * 39, 77)
  var points := PackedVector2Array()
  for point in BOLT:
   points.append(origin + point)
  draw_colored_polygon(points, Color("#183742").lerp(Color("#68ccff"), fill))
  points.append(points[0])
  draw_polyline(points, Color("#427184").lerp(Color("#b4e9ff"), fill), 1.5)

func _ornament(at: Vector2, direction: float) -> void:
 var ink := Color("d7b374")
 draw_line(at, at + Vector2(10 * direction, 0), ink, 1)
 draw_line(at + Vector2(5 * direction, -4), at + Vector2(9 * direction, 0), ink, 1)
 draw_line(at + Vector2(5 * direction, 4), at + Vector2(9 * direction, 0), ink, 1)
