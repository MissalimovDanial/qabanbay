@tool
extends Control
## The same profiles appear in the field, in briefings and in dialogue.
const Cast=preload("res://scripts/steppe_cast.gd")
const Style=preload("res://scripts/ui/steppe_style.gd")
const COVERS=preload("res://art/animation/batyr-chapters.png")
var speaker:=""
var chapter:=1
var breath:=0.0
var exposure:=0

func _ready()->void:
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 custom_minimum_size=Vector2(304,315)

func set_speaker(value:String,chapter_number:int)->void:
 speaker=value.to_lower()
 chapter=clampi(chapter_number,1,5)
 queue_redraw()

func is_opponent()->bool:
 return speaker=="кабан" or "арслан" in speaker or "джунгар" in speaker

func profile()->int:
 if "арслан" in speaker:return 12
 if "разведчик" in speaker:return 5
 if "джунгар" in speaker:return 13 if chapter==5 else 4
 if "жанибек" in speaker or speaker=="отступление":return 14
 if "пастух" in speaker:return 10
 if speaker in ["бата","аксакал"]:return 6
 return Cast.HERO_IDS[chapter-1]

func _process(delta:float)->void:
 if not is_visible_in_tree():return
 breath+=delta
 var frame:=roundi(3*sin(breath*2.35))
 if frame!=exposure:
  exposure=frame
  queue_redraw()

static func paint(c:CanvasItem,actor:int,box:Rect2,enemy:bool,lift:int)->void:
 var region:Rect2=Cast.BUSTS[actor]
 var h:=minf(box.size.y,box.size.x*region.size.y/region.size.x)
 var extent:=Vector2(roundf(h*region.size.x/region.size.y),roundf(h)+lift)
 c.draw_set_transform(Vector2(box.get_center().x,box.end.y).round(),0,Vector2(1 if enemy else -1,1))
 c.draw_texture_rect_region(Cast.COMPANY if actor>=8 else Cast.PEOPLE,Rect2(Vector2(-roundf(extent.x*.5),-extent.y),extent),region)
 c.draw_set_transform(Vector2.ZERO)

func _draw()->void:
 var box:=Rect2(Vector2.ZERO,size)
 var enemy:=is_opponent()
 Style.rim(self,box,Color("502c2c") if enemy else Color("114949"))
 for i in range(8):
  var d:=i*14+35
  draw_rect(Rect2(17,d,box.size.x-34,2),Color("efd48f18"))
 Style.horns(self,Vector2(46,39),2,Color("dfa556"))
 Style.horns(self,Vector2(size.x-48,39),2,Color("dfa556"))
 if speaker=="кабан":
  draw_texture_rect_region(COVERS,box.grow(-14),Rect2(4,6,397,399))
 else:
  paint(self,profile(),box.grow(-14),enemy,exposure)
