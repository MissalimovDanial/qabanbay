@tool
extends RefCounted
## A 5 × 7 display alphabet. Each hex pair is a row, top to bottom.
const LETTERS:={
	"+":"0004041f040400","%":"19190204081313","<":"01020408040201",">":"10080402040810",
	";":"00040000040408","(":"02040808080402",")":"08040202020408","=":"00001f001f0000",
	"Қ":"12141814121e01","AА":"0e11111f111111","BВ":"1e11111e11111e","CС":"0f10101010100f","D":"1e11111111111e",
	"EЕ":"1f10101e10101f","F":"1f10101e101010","G":"0f10101711110f","HН":"1111111f111111",
	"IІ":"0e04040404040e","J":"0702020212120c","KК":"11121418141211","L":"1010101010101f",
	"MМ":"111b1515111111","N":"11191515131111","OО":"0e11111111110e","PР":"1e11111e101010",
	"Q":"0e11111115120d","R":"1e11111e141211","S":"0f10100e01011e","TТ":"1f040404040404",
	"U":"1111111111110e","V":"111111110a0a04","W":"11111115151b11","XХ":"11110a040a1111",
	"YҮ":"11110a04040404","Z":"1f01020408101f","Б":"1f10101e11111e","Г":"1f101010101010",
	"Д":"0f090909091f11","Ё":"0a001f101e101f","Ж":"1515150e151515","З":"1e01010e01011e",
	"И":"11111315151911","Й":"0a041113151911","Л":"07090909111111","П":"1f111111111111",
	"У":"1111110f01010e","Ф":"040e1515150e04","Ц":"12121212121f01","Ч":"1111110f010101",
	"Ш":"1515151515151f","Щ":"15151515151f01","Ъ":"1818181e19191e","Ы":"1111111d15151d",
	"Ь":"1010101e11111e","Э":"1e01010f01011e","Ю":"1215151d151512","Я":"0f11110f050911",
	"Ә":"0e11011f11110e","Ғ":"1f08081e080808","Ң":"12121e12121301",
	"Ө":"0e11111f11110e","Ұ":"11110a040e0404","Һ":"1010101e111111",
	"0":"0e11131519110e","1":"040c040404040e","2":"0e11010204081f","3":"1e01010e01011e",
	"4":"02060a121f0202","5":"1f10101e01011e","6":"0e10101e11110e","7":"1f010204080808",
	"8":"0e11110e11110e","9":"0e11110f01010e"," ":"00000000000000","/":"01010204081010",
	":":"00040000040000","·":"00000004000000","!":"04040404040004","?":"0e110102040004",
	"–—-":"0000001f000000","'’":"04040800000000",",":"00000000040408",".":"00000000000404"
}
const GOLD:=Color("f3c775")
const DARK:=Color("291a1b")
const LIT:=Color("ffe6a4")
const EDGE:=Color("976237")
static var fonts:Dictionary={}

static func face(pixels:int=2)->FontFile:
	if fonts.has(pixels):return fonts[pixels]
	var f:=FontFile.new()
	var height:=pixels*10
	var key:=Vector2i(height,0)
	f.fixed_size=height
	f.multichannel_signed_distance_field=false
	f.antialiasing=TextServer.FONT_ANTIALIASING_NONE
	f.set_cache_ascent(0,height,8*pixels)
	f.set_cache_descent(0,height,2*pixels)
	var image:=Image.create(16*6*pixels,7*8*pixels,false,Image.FORMAT_RGBA8)
	var n:=0
	for symbols:String in LETTERS:
		var origin:=Vector2i(n%16*6*pixels,(n/16)*8*pixels)
		for y in range(7):
			var row:=str(LETTERS[symbols]).substr(y*2,2).hex_to_int()
			for x in range(5):
				if row&(16>>x):image.fill_rect(Rect2i(origin+Vector2i(x,y)*pixels,Vector2i.ONE*pixels),Color.WHITE)
		for glyph in symbols+symbols.to_lower():
			var code:=glyph.unicode_at(0)
			f.set_glyph_advance(0,height,code,Vector2((4 if glyph==" " else 6)*pixels,0))
			f.set_glyph_offset(0,key,code,Vector2(0,-7*pixels))
			f.set_glyph_size(0,key,code,Vector2(5,7)*pixels)
			f.set_glyph_uv_rect(0,key,code,Rect2(Vector2(origin),Vector2(5,7)*pixels))
			f.set_glyph_texture_idx(0,key,code,0)
		n+=1
	f.set_texture_image(0,key,0,image)
	f.fallbacks=[preload("res://art/fonts/NotoSans.ttf")]
	fonts[pixels]=f
	return f

static func type(c:Control,k:int=2)->void:
	c.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	c.add_theme_font_override("font",face(k))
	c.add_theme_font_size_override("font_size",10*k)

static func horns(c:CanvasItem,p:Vector2,k:int,ink:Color)->void:
	var shape:=[Vector2i(0,4),Vector2i(1,3),Vector2i(2,2),Vector2i(3,1),Vector2i(4,0),Vector2i(5,0),Vector2i(6,0),Vector2i(7,1),Vector2i(8,2),Vector2i(8,3),Vector2i(7,4),Vector2i(6,4),Vector2i(5,3),Vector2i(5,2),Vector2i(6,2)]
	for v:Vector2i in shape:
		for sign_x in [-1,1]:
			for sign_y in [-1,1]:
				c.draw_rect(Rect2(p+Vector2(v.x*sign_x,(v.y-4)*sign_y)*k,Vector2.ONE*k),ink)

static func rim(c:CanvasItem,box:Rect2,fill:Color)->void:
	c.draw_rect(box.grow(3),DARK)
	c.draw_rect(box,EDGE)
	c.draw_rect(box.grow(-2),GOLD)
	c.draw_rect(box.grow(-5),DARK)
	c.draw_rect(box.grow(-8),fill)
	c.draw_rect(box.grow(-12),Color("bf985d"),false,1)
	for corner in [box.position,box.end,Vector2(box.end.x,box.position.y),Vector2(box.position.x,box.end.y)]:
		var p:Vector2=corner+(box.get_center()-corner).sign()*9
		c.draw_rect(Rect2(p-Vector2(7,7),Vector2(14,14)),EDGE)
		c.draw_rect(Rect2(p-Vector2(5,5),Vector2(10,10)),GOLD)
		c.draw_rect(Rect2(p-Vector2(3,3),Vector2(6,6)),Color("156360"))

static func button(fill:Color,edge:Color)->StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=edge
	box.set_border_width_all(3)
	box.border_width_bottom=6
	box.anti_aliasing=false
	box.shadow_size=0
	return box
