extends Node2D
## Each prop is anchored by its last opaque row, in world coordinates.
const YURT=preload("res://art/animation/chapter2/aul-props.png")
const LIFE=preload("res://art/animation/chapter2/aul-distant.png")
var hearth:=Vector2.ZERO
var time:=0.0

func prop(label:String,tex:Texture2D,crop:Rect2,x:float,y:float,factor:float)->void:
 var s:=Sprite2D.new()
 s.name=label
 s.texture=tex
 s.region_enabled=true
 s.region_rect=crop
 s.region_filter_clip_enabled=true
 s.centered=false
 s.scale=Vector2.ONE*factor
 s.position=Vector2(x,y-crop.size.y*factor).round()
 add_child(s)

# A thin tiled turf layer follows the same flat y=550 support as physics.
func _terrace(start:int,end:int)->void:
 var turf:=TileMapLayer.new()
 turf.name="AulGround"
 turf.position=Vector2(start,550)
 var tiles:=TileSet.new()
 tiles.tile_size=Vector2i(32,10)
 var atlas:=TileSetAtlasSource.new()
 var image:=Image.create(128,10,false,Image.FORMAT_RGBA8)
 var palette:=[Color("94943d"),Color("746832"),Color("63502c"),Color("514528")]
 for x in range(128):
  for y in range(10):
   var depth:=clampi(floori((y+(x*7+x/4)%3)*.36),0,3)
   var col:Color=palette[depth]
   if y>5:col.a=(10-y)*.2
   image.set_pixel(x,y,col.lightened(.08 if (x*11+y*3)%17<4 else 0))
 atlas.texture=ImageTexture.create_from_image(image)
 atlas.texture_region_size=tiles.tile_size
 tiles.add_source(atlas,0)
 for i in range(4):atlas.create_tile(Vector2i(i,0))
 turf.tile_set=tiles
 for n in range(ceili((end-start)/32.0)):
  turf.set_cell(Vector2i(n,0),0,Vector2i((n*7+n/5)%4,0))
 add_child(turf)

func tea(x:float,k:float)->void:
 prop("Dastarkhan",LIFE,Rect2(1354,487,719,140),x,550,k)
 prop("TeaGuests",LIFE,Rect2(1444,263,629,224),x+roundf(90*k),550-roundf(140*k),k)

func build(chapter:int,doors:Array)->void:
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 z_as_relative=false
 z_index=-1
 if chapter==1:
  _terrace(96,2016)
  for x in [390,1710]:
   prop("Yurt",YURT,Rect2(770,109,695,446),x-204,550,.58)
  tea(729,.29)
  hearth=Vector2(1480,550)
 elif chapter==2:
  for door in doors:
   if door.kind!="passage":continue
   var x:float=door.at.x
   _terrace(int(x)-1024,int(x)+1024)
   prop("Paddock",LIFE,Rect2(165,90,904,537),x-655,550,.42)
   prop("Lantern",LIFE,Rect2(1153,94,254,429),x+255,506,.42)
   prop("LanternFoot",LIFE,Rect2(1153,523,129,106),x+255,550,.42)
   tea(x+415,.31)
   var k:=.69
   prop("Yurt",YURT,Rect2(770,109,695,446),x-247,550,k)
   prop("Chest",YURT,Rect2(790,488,189,94),x-233,550,k)
   prop("Jugs",YURT,Rect2(1287,448,150,129),x+110,550,k)
   hearth=Vector2(x+758,550)

func _draw()->void:
 if hearth==Vector2.ZERO:return
 draw_set_transform(hearth)
 for i in range(9):
  var h:=roundf(10+5*sin(time*9+i*2.4))
  draw_rect(Rect2(i*3-12,-h,3,h),Color("dc5124"))
  draw_rect(Rect2(i*3-12,-h*.5,3,h*.5),Color("ffc548"))
 for i in [-1,1]:
  draw_line(Vector2(0,-48),Vector2(22*i,0),Color("462d20"),4)
 draw_rect(Rect2(-15,-25,30,11),Color("282431"))
 draw_rect(Rect2(-11,-14,22,4),Color("302d35"))
 draw_rect(Rect2(-16,-26,32,3),Color("b47841"))
 for i in range(6):
  var rise:=fposmod(time*18+i*9,52)
  draw_rect(Rect2(roundf(sin(time*2+i)*4),-30-roundf(rise),4,4),Color(1,.91,.75,.38*(1-rise/52)))
 draw_set_transform(Vector2.ZERO)
