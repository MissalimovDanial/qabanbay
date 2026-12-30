extends Parallax2D
## Transparent detail above the authored panorama; the gameplay camera stays unchanged.

var chapter := 1
var exposure:=-1
var herd:=preload("res://art/animation/steppe-horse-life-v1.png")

func animate(time:float)->void:
 var frame:=floori(time*7)
 if chapter<=3 and frame!=exposure:
  exposure=frame
  queue_redraw()

func _ready() -> void:
 ignore_camera_scroll=true
 repeat_size=Vector2(1280.0,0.0)
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 z_as_relative=false
 z_index=-2
 queue_redraw()

func _draw() -> void:
 var mist:=Color(0.86,0.82,0.75,0.16) if chapter<=2 else Color(0.68,0.68,0.65,0.13)
 for i in range(5):
  var x:=float(i*277+37)
  var y:=105.0+float(i%3)*30.0
  draw_rect(Rect2(x,y,79.0,3.0),mist)
  draw_rect(Rect2(x+11.0,y-5.0,45.0,5.0),mist)
  draw_rect(Rect2(x+24.0,y-9.0,20.0,4.0),mist)
 if chapter<4:
  for i in range(5):
   var n:=maxi(0,exposure)+i*7
   var walking:=posmod(n,62)<23
   var col:=1 if walking else 2
   var src:=Rect2(20+724*col,20+362*(n%2 if walking else 0),704,310)
   var dx:=floori(n/62.0)*46+mini(23,n%62)*2
   var x:=posmod(153+i*82+dx,1280)
   draw_texture_rect_region(herd,Rect2(x-49,420+(i%3)*6,98,56),src,Color(.79,.77,.64,.83))
  return
 # Campaign standards belong to a marching army, not to a settlement.
 for i in range(7):
  var x:=float(i*199+110)
  var y:=450.0+float(i%3)*7.0
  draw_rect(Rect2(x,y-27.0,2.0,27.0),Color(0.22,0.22,0.20,0.36))
  var cloth:=Color(0.37,0.32,0.24,0.45) if chapter==5 else Color(0.41,0.32,0.24,0.35)
  draw_rect(Rect2(x+2.0,y-26.0,13.0,4.0),cloth)
  draw_rect(Rect2(x+2.0,y-22.0,10.0,4.0),cloth)
  draw_rect(Rect2(x+2.0,y-18.0,7.0,3.0),cloth)
