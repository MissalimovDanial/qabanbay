extends Control

const IVORY := Color("f4ebcf")
const BRONZE := Color("c5a76b")
const INK := Color("141a20ec")
const Portrait=preload("res://scripts/ui/story_portrait.gd")
const Actors=preload("res://scripts/steppe_cast.gd")
var age := 1
var mirrored := false
var fighter := ""
var health := 7
var maximum := 7
var trail := 1.0
var last_ratio := 1.0

func setup(chapter: int, enemy := false) -> void:
 age = chapter
 mirrored = enemy
 fighter = ("КАБАН" if age == 1 else "АРСЛАН") if enemy else ("ЕРАСЫЛ" if age == 1 else "КАБАНБАЙ")
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 queue_redraw()

func update_status(value: int, limit: int) -> void:
 if value==health and limit==maximum: return
 health=value
 maximum=maxi(limit,1)
 last_ratio=clampf(float(health)/maximum,0.0,1.0)
 trail=maxf(trail,last_ratio)
 queue_redraw()

func _process(delta: float) -> void:
 if trail>last_ratio:
  trail=move_toward(trail,last_ratio,delta*0.6)
  queue_redraw()

func _draw() -> void:
 var start := 61.0 if not mirrored else 6.0
 var length := size.x-71.0
 var bar := Vector2(start,16)
 var end := bar+Vector2(length,0)
 draw_rect(Rect2(bar+Vector2(0,2),Vector2(length,13)),INK)
 draw_line(bar,end,BRONZE,2)
 draw_line(bar+Vector2(0,14),end+Vector2(0,14),Color("937d58"),1)
 var segment_count := maximum if mirrored else 7
 var gap := 3.0
 var segment_width := (length-4.0-gap*float(segment_count-1))/float(segment_count)
 for i in range(segment_count):
  var segment_x := start+2.0+float(i)*(segment_width+gap)
  var slot := Rect2(segment_x,19,segment_width,8)
  draw_rect(slot,Color("302b2b"))
  if i < health:
   draw_rect(slot,Color("d95245"))
   draw_rect(Rect2(segment_x,19,segment_width,2),Color("ffb18a"))
  elif float(i) < trail*float(segment_count):
   draw_rect(slot,Color("9b6c5d"))
 var fin:=bar if mirrored else end
 var side:=1 if mirrored else -1
 draw_colored_polygon(PackedVector2Array([fin+Vector2(side*22,15),fin+Vector2(0,15),fin+Vector2(side*6,21),fin+Vector2(side*25,21)]),BRONZE)
 var align:=HORIZONTAL_ALIGNMENT_RIGHT if mirrored else HORIZONTAL_ALIGNMENT_LEFT
 draw_string(ThemeDB.fallback_font,Vector2(start,53)+Vector2(1,2),tr(fighter),align,length,19,Color("12171b"))
 draw_string(ThemeDB.fallback_font,Vector2(start,53),tr(fighter),align,length,19,IVORY)
 var origin:=Vector2(size.x-57,4) if mirrored else Vector2(0,4)
 draw_rect(Rect2(origin,Vector2(55,55)),Color("5b2824") if mirrored else Color("134845"))
 if mirrored and age==1:
  draw_texture_rect_region(Portrait.COVERS,Rect2(origin+Vector2(2,2),Vector2(51,51)),Rect2(2,5,397,399))
 else:
  Portrait.paint(self,12 if mirrored else Actors.HERO_IDS[age-1],Rect2(origin+Vector2(2,2),Vector2(51,51)),not mirrored,0)
 draw_rect(Rect2(origin,Vector2(55,55)),BRONZE,false,2)
