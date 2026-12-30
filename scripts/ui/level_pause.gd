extends Control

signal resume_requested
signal exit_requested

const GOLD := Color("e9c47d")
const PALE := Color("fff1d1")
const TURQUOISE := Color("77d4ca")
const RESUME_ICON := preload("res://art/ui/pause-resume.png")
const EXIT_ICON := preload("res://art/ui/pause-exit.png")

var progress := 0.0
var best := 0.0

func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_STOP
 focus_mode = Control.FOCUS_NONE
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func set_data(current_progress: float, best_progress: float) -> void:
 progress = clampf(current_progress,0.0,1.0)
 best = clampf(best_progress,0.0,1.0)
 queue_redraw()

func _resume_rect() -> Rect2:
 var s:=minf(size.x/1152.0,size.y/648.0)
 return Rect2(Vector2(size.x*0.5-160.0*s,size.y*0.64-65.0*s),Vector2(130,130)*s)

func _exit_rect() -> Rect2:
 var s:=minf(size.x/1152.0,size.y/648.0)
 return Rect2(Vector2(size.x*0.5+30.0*s,size.y*0.64-65.0*s),Vector2(130,130)*s)

func _gui_input(event: InputEvent) -> void:
 var point := Vector2.ZERO
 if event is InputEventScreenTouch:
  if not event.pressed:return
  point = event.position
 elif event is InputEventMouseButton:
  if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:return
  point = event.position
 else:return
 if handle_pointer(point):accept_event()

func handle_pointer(point: Vector2) -> bool:
 if _resume_rect().has_point(point):
  resume_requested.emit()
  return true
 if _exit_rect().has_point(point):
  exit_requested.emit()
  return true
 return false

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Color(0.01,0.035,0.055,0.73))
 _frame()
 _progress()
 draw_texture_rect(RESUME_ICON,_resume_rect(),false)
 draw_texture_rect(EXIT_ICON,_exit_rect(),false)
 draw_string(ThemeDB.fallback_font,Vector2(_resume_rect().get_center().x-85,size.y*0.64+100),tr("Продолжить"),HORIZONTAL_ALIGNMENT_CENTER,170,20,PALE)
 draw_string(ThemeDB.fallback_font,Vector2(_exit_rect().get_center().x-85,size.y*0.64+100),tr("Выйти"),HORIZONTAL_ALIGNMENT_CENTER,170,20,PALE)

func _frame() -> void:
 var border:=Rect2(Vector2(size.x*0.10,size.y*0.11),Vector2(size.x*0.80,size.y*0.78))
 draw_rect(border.grow(6),Color(0.0,0.01,0.015,0.4))
 draw_rect(border,Color(0.025,0.095,0.12,0.52))
 draw_rect(border,GOLD,false,3)
 draw_rect(border.grow(-8),TURQUOISE.darkened(0.5),false,1)
 var header_y:=size.y*0.29
 draw_line(Vector2(border.position.x+35,header_y),Vector2(border.end.x-35,header_y),GOLD.darkened(0.35),2,false)
 for x in [border.position.x+19,border.end.x-19]:
  for y in [border.position.y+19,border.end.y-19]:
   draw_rect(Rect2(Vector2(x-3,y-3),Vector2(6,6)),GOLD)

func _progress() -> void:
 var length:=size.x*0.58
 var start:=Vector2((size.x-length)*0.5,size.y*0.38)
 draw_string(ThemeDB.fallback_font,Vector2(size.x*0.25,size.y*0.19),tr("Пауза"),HORIZONTAL_ALIGNMENT_CENTER,size.x*0.5,32,GOLD)
 var record:=tr("Лучший результат: %d%%") % roundi(best*100.0)
 draw_string(ThemeDB.fallback_font,start+Vector2(0,-23),record,HORIZONTAL_ALIGNMENT_CENTER,length,23,PALE)
 var bar:=Rect2(start,Vector2(length,34))
 draw_rect(bar.grow(5),Color(0,0.015,0.02,0.5))
 draw_rect(bar,Color("18252d"))
 if progress>0.0:
  var fill:=Rect2(start+Vector2(4,4),Vector2((length-8)*progress,26))
  draw_rect(fill,Color("a37841"))
  draw_rect(Rect2(fill.position,Vector2(fill.size.x,5)),GOLD)
 draw_rect(bar,GOLD,false,2)
 draw_string(ThemeDB.fallback_font,start+Vector2(0,25),"%d%%" % roundi(progress*100.0),HORIZONTAL_ALIGNMENT_CENTER,length,25,PALE)
