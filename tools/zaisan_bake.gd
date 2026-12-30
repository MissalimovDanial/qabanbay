extends SceneTree
## Chapter I only. Bake native-pixel pages once, never during gameplay.
const ROOT:="res://art/zaisan/"
const INK:=Color("211824")
const GOLD:=Color("f0b44c")
const LIT:=Color("ffecab")
const SKIN:=Color("efa66a")
const BOOT:=Color("653223")
const TEAL:=Color("10555e")
const N:=12
var img:Image
var origin:Vector2i
var rng:=RandomNumberGenerator.new()
var frame:Vector2i

func _initialize()->void:
	rng.seed=1701
	people()
	animals()
	land()
	tiles()
	print("Zaisan bake complete")
	quit()

func src(name:String)->Image:
	var im:=Image.load_from_file(ProjectSettings.globalize_path(ROOT+"source/"+name+".png"))
	im.convert(Image.FORMAT_RGBA8)
	return im

func cut(im:Image,r:Rect2i,w:int,h:int)->Image:
	var p:=im.get_region(r)
	p.resize(w,h,Image.INTERPOLATE_NEAREST)
	for y in h:
		for x in w:
			var c:=p.get_pixel(x,y)
			if c.a<.59:p.set_pixel(x,y,Color.TRANSPARENT)
			else:p.set_pixel(x,y,Color(roundf(c.r*31)/31,roundf(c.g*31)/31,roundf(c.b*31)/31))
	return p

func sheet(w:int,h:int,cols:int,rows:int)->void:
	frame=Vector2i(w,h)
	img=Image.create(w*cols,h*rows,false,Image.FORMAT_RGBA8)

func cell(i:int,row:int)->void:
	origin=Vector2i(frame.x*i+frame.x/2,frame.y*(row+1)-1)

func save(name:String)->void:
	var result:=img.save_png(ProjectSettings.globalize_path(ROOT+name+".png"))
	if result!=OK:push_error(name)

func dot(x:int,y:int,c:Color)->void:
	img.set_pixelv(origin+Vector2i(x,y),c)

func box(x:int,y:int,w:int,h:int,c:Color)->void:
	img.fill_rect(Rect2i(origin+Vector2i(x,y),Vector2i(w,h)),c)

func stroke(a:Vector2,b:Vector2,w:int,c:Color)->void:
	var v:=b-a
	var count:=maxi(1,ceili(maxf(absf(v.x),absf(v.y))))
	for j in count+1:
		var p:=a.lerp(b,float(j)/count)
		box(roundi(p.x)-w/2,roundi(p.y)-w/2,w,w,c)

func limb(a:Vector2,b:Vector2,w:int,c:Color)->void:
	stroke(a,b,w+2,INK)
	stroke(a,b,w,c.darkened(.3))
	stroke(a+Vector2(-1,0),b+Vector2(-1,0),maxi(1,w-2),c)
	stroke(a+Vector2(-1,0),a.lerp(b,.55)+Vector2(-1,0),1,c.lightened(.19))

func leg(h:Vector2,knee:Vector2,toe:Vector2,near:bool)->void:
	var leather:=BOOT if near else Color("48272a")
	limb(h,knee,6,Color("343052") if near else INK)
	var ankle:=toe-Vector2(0,3)
	limb(knee,ankle,4,leather)
	stroke(knee,knee.lerp(ankle,.2),5,leather.lightened(.22))
	stroke(knee.lerp(ankle,.25)+Vector2(-2,0),knee.lerp(ankle,.24)+Vector2(1,0),1,GOLD if near else BOOT)
	var p:=Vector2i(toe.round())
	box(p.x-3,p.y-3,10,4,INK)
	box(p.x-2,p.y-3,8,3,leather)
	box(p.x+2,p.y-3,4,1,Color("b66a37"))
	dot(p.x+6,p.y-4,GOLD)

func arm(s:Vector2,e:Vector2,h:Vector2,cloth:Color)->void:
	limb(s,e,6,cloth)
	limb(e,h,5,cloth)
	stroke(e.lerp(h,.62),e.lerp(h,.78),5,Color("b46d30"))
	stroke(e.lerp(h,.68),e.lerp(h,.73),4,GOLD)
	stroke(h,h+Vector2(0,1),5,INK)
	stroke(h,h+Vector2(0,1),3,SKIN)
	box(roundi(h.x)-1,roundi(h.y)-1,3,1,Color("ffcf89"))

func spear(h:Vector2,angle:float,style:int,u:float)->void:
	var d:=Vector2.from_angle(angle)
	var v:=d.orthogonal()
	var tip:=h+d*44
	stroke(h-d*22,tip,3,INK)
	stroke(h-d*22,tip,1,Color("d18b46"))
	stroke(tip-d*12,tip-d*10,3,GOLD)
	for n in 11:
		var t:=tip-d*n
		var w:=roundi(2.5*sin(PI*n/11))
		stroke(t-v*w,t+v*w,2,INK)
		stroke(t-v*(w*.68),t+v*(w*.68),1,Color("abcee2"))
		stroke(t,t+v*(w*.55),1,Color("f9fbdf"))
	for i in 3:
		var root:=tip-d*13
		stroke(root,root+Vector2(-12+i*3,3+i+sin(u*TAU)*3),1,[Color("ab272d"),Color("e15032"),GOLD][i])
	if u>.38 and u<.72:
		for i in 3:
			var p:=tip-d*(19+i*4)+v*(5+i*2)*(1 if style==1 else -1)
			stroke(p,p-d*(11-i*3),1,LIT if i==0 else GOLD)

func people()->void:
	var art:=src("people")
	var camp:=src("camp")
	# A larger, separate full-length portrait retains the embroidered cuffs and boots.
	var full:=cut(art,Rect2i(190,0,245,724),84,248)
	sheet(92,256,N,1)
	for i in N:
		var rise:=roundi(1.5*sin(i*TAU/N))
		for y in 248:
			var lift:=roundi(rise*(1.0-smoothstep(115,194,y)))
			for x in 84:
				var c:=full.get_pixel(x,y)
				if c.a==0:continue
				if i==9 and x>=55 and x<=65 and y>=50 and y<=54:c=SKIN if y<54 else INK
				img.set_pixel(i*92+4+x,7+y+lift,c)
	save("briefing")
	img=cut(camp,Rect2i(125,0,636,420),209,138)
	save("red")
	img=cut(camp,Rect2i(1015,0,630,420),210,140)
	save("jade")
	img=cut(camp,Rect2i(1020,438,602,440),153,113)
	save("willow")
	var faces:=[Rect2i(190,0,245,724),Rect2i(680,0,278,724),Rect2i(1180,0,283,724),Rect2i(1724,0,256,724)]
	var widths:=[22,25,25,23,24,25,24]
	var colors:=[TEAL,Color("393566"),Color("f9dea6"),Color("b04c20"),Color("276746"),Color("b72a24"),Color("195588")]
	for id in 7:
		var rect:Rect2i=faces[mini(id,3)]
		if id==4:rect=Rect2i(193,468,180,411)
		if id==5:rect=Rect2i(482,430,198,451)
		var sprite:=cut(camp if id in [4,5] else art,rect,widths[id],64)
		var moves:=["idle","walk","run","talk","throw","catch","turn"] if id else ["idle","walk","run","jump","jab","sweep","finish","hurt","cheer","bow","turn","drink","down","kick","land"]
		sheet(148 if id==0 else 64,84,N,moves.size())
		for row in moves.size():
			for i in N:
				cell(i,row)
				person(sprite,id,colors[id],moves[row],i)
		save("person"+str(id))

func person(tex:Image,id:int,cloth:Color,act:String,i:int)->void:
	var f:=float(i)/N
	var u:=float(i)/(N-1)
	var breath:=sin(f*TAU)
	var swing:=sin(PI*u)
	var walking:=act in ["walk","run"]
	var run:=act=="run"
	var leap:=act in ["jump","cheer","kick"]
	var attack:=["jab","sweep","finish"].find(act)
	var thrust:=0.0
	if attack>=0:thrust=-.28*smoothstep(0,.24,u)+1.28*smoothstep(.24,.52,u)-smoothstep(.68,1,u)
	var shock:=swing if act=="hurt" else 0.0
	var salute:=minf(1,swing*1.6) if act=="cheer" else 0.0
	var nod:=smoothstep(0,.26,u)*(1-smoothstep(.83,1,u)) if act=="bow" else 0.0
	var crouch:=smoothstep(.1,.8,u) if act=="down" else 0.0
	var turn:=swing if act=="turn" else 0.0
	var lean:=roundi(thrust*6-shock*4+nod*2)+(2 if run else 0)
	var rise:=roundi(-absf(breath)*(3 if run else 1)) if walking else roundi(.73*breath) if act in ["idle","talk"] else roundi(5*swing if act=="land" else 2*shock)
	rise+=roundi(crouch*18)
	var waist:=Vector2(lean,rise-30)
	var shoulder:=waist+Vector2(-4,-11)
	var hand:=waist+Vector2(-5,6)
	var far_hand:=waist+Vector2(8,5)
	if walking:
		hand+=Vector2(-breath*14,-6-6*absf(breath))
		far_hand+=Vector2(breath*14,-5-6*absf(breath))
	if leap:
		hand+=Vector2(-11,-9)*swing
		far_hand+=Vector2(7,-13)*swing
	if act=="cheer":
		hand=hand.lerp(waist+Vector2(-20,-36),salute)
		far_hand=far_hand.lerp(waist+Vector2(20,-36),salute)
	if act=="idle":
		hand+=Vector2(sin(f*TAU+.6)*1.45,cos(f*TAU))
		far_hand+=Vector2(0,-breath)
	if act=="talk":hand=waist+Vector2(12,-6+breath*4)
	if act in ["throw","catch"]:
		var reach:=u if act=="throw" else 1-u
		hand=waist+Vector2(9+reach*8,-4-reach*9)
		far_hand=hand+Vector2(3,-2)
	if act=="drink": hand=waist+Vector2(10,-2-14*swing)
	if attack>=0:
		hand=waist+Vector2(6+thrust*15,-5+thrust*[-1,-9,4][attack])
		far_hand=hand-Vector2(9,0)
	if shock>0:hand+=Vector2(15,-15)*shock
	for side in [-1,1]:
		var lift:=maxf(0.0,cos(f*TAU)*side) if walking else 0.0
		var x:float=breath*side*(15 if run else 11) if walking else side*(4.0+thrust*3)
		var foot:=Vector2(x,-lift*(12 if run else 6))
		var knee:=Vector2(x*.54+2+lift*7,-13-lift*6)
		if leap:
			foot=foot.lerp(Vector2(side*9,-6-4*side),swing)
			knee=knee.lerp(Vector2(8+side*6,-21),swing)
		if act=="kick" and side==1:foot=Vector2(13,-1)
		if crouch>0:
			knee=knee.lerp(Vector2(8*side,-4),crouch)
			foot=foot.lerp(Vector2(9*side-10,-1),crouch)
		leg(Vector2(lean*.5,-26+rise),knee,foot,side==1)
	var elbow:=waist+Vector2(6,-3)
	if salute>0:elbow=elbow.lerp(waist+Vector2(16,-21),salute)
	arm(waist+Vector2(3,-11),elbow,far_hand,cloth.darkened(.27))
	var left:=-tex.get_width()/2
	var hem:int=[47,56,60,51,47,51,52][id]
	var angle:=nod*.39+shock*-.16+(.12 if run else 0.0)
	for y in hem:
		for x in tex.get_width():
			var color:=tex.get_pixel(x,y)
			if color.a==0:continue
			var v:=Vector2(left+x,y-63)
			if y<19:
				if id==0 and y<6 and v.x< -4:v.x+=roundf(sin(f*TAU+.7)*1.3)
				if i==10 and act=="idle" and y==13 and v.x>=3 and v.x<=6:color=Color("6e3926")
				v=(v-Vector2(0,-44)).rotated(angle)+Vector2(0,-44)
			elif y>=25 and y<44:
				if v.x< -7 or v.x>7:continue
				if v.x< -2 and y>=32 and y<=43 and id==0:color=GOLD if y==34 else TEAL.darkened(.12)
				if v.x< -3 and y>=37 and y<=43 and id!=0:color=cloth.darkened(.18)
			if y>35:v.x-=lean*.58+maxf(0,(y-35)*.19)*(1+breath*.45) if walking else lean*.46
			dot(roundi(v.x*(1-turn*.28))+lean,roundi(v.y)+rise,color)
	var elbow2:=shoulder.lerp(hand,.5)+Vector2(-4,3)
	if walking:elbow2.x-=3
	if salute>0:elbow2=elbow2.lerp(waist+Vector2(-15,-21),salute)
	if attack>=0:
		var angle0:float=[.06,lerpf(.45,-.32,smoothstep(.22,.64,u)),lerpf(-.72,.21,smoothstep(.21,.56,u))][attack]
		spear(hand,angle0,attack,u)
		elbow2.y-=thrust*2
	if act=="drink":limb(hand-Vector2(3,3),hand+Vector2(3,-2),3,GOLD)
	arm(shoulder,elbow2,hand,cloth)


func animals()->void:
	var art:=src("wild")
	var boss:=cut(art,Rect2i(47,9,770,420),124,68)
	var young:=cut(art,Rect2i(971,198,396,230),58,34)
	var horse:=cut(art,Rect2i(40,448,659,544),96,80)
	var grass:=cut(art,Rect2i(781,448,670,544),96,80)
	for id in 3:
		var animal:Image=[boss,young,horse][id]
		sheet(172,98,N,7)
		for row in 7:
			for i in N:
				cell(i,row)
				beast(grass if id==2 and row==6 else animal,id,row,i)
		if id==2:
			for i in N:
				cell(i,2)
				graze(horse,grass,smoothstep(.0,1.0,float(i)/(N-1)))
		save(["tusker","piglet","bay"][id])

func beast(tex:Image,id:int,row:int,i:int)->void:
	var size:=tex.get_size()
	var mid:=size.x/2
	var horse:=id==2
	var u:=float(i)/(N-1)
	var t:=i*TAU/N
	var running:=row in [1,3]
	var gather:=smoothstep(0,.9,u) if row==2 else 0.0
	var recoil:=sin(PI*u) if row==4 else 0.0
	var down:=smoothstep(0,.85,u) if row==5 else 0.0
	var sway:=sin(t)
	var rise:=(-absf(sway)*.045 if running else -.012*sway)+gather*.04+down*.215
	var hip:float=[.73,.70,.62][id]
	var joints:Array=[.19,.237,.49,.663] if horse else [.13,.228,.455,.641] if id==0 else [.14,.245,.444,.64]
	# Four independently phased contacts. Hooves stay planted on the support row.
	for y in range(size.y-1,-1,-1):
		var depth:=float(y)/size.y
		for x in size.x:
			var color:=tex.get_pixel(x,y)
			if color.a==0:continue
			var px:=float(x)/size.x
			var tail:=px<(.16 if horse else .075)
			var head:=px>(.77 if horse else .78)
			var p:=Vector2(x-mid,y-size.y+1)
			var lift:=minf(rise*size.y, -p.y)
			if depth>hip and not (horse and ((row==6 and px>.81) or tail)):
				var j:=0 if px<joints[1] else 1 if px<joints[2] else 2 if px<joints[3] else 3
				var phase:float=t+[0.0,PI,PI*.68,PI*1.68][j]
				var bend:=smoothstep(hip,1.0,depth)
				lift*=1.0-bend
				if running:
					p.x+=sin(phase)*size.x*(.125 if row==3 else .075)*bend
					lift-=maxf(0,cos(phase))*size.y*.12*bend
				if j>1:p.x-=gather*bend*4
			elif tail:
				p.x+=sway*(1.5 if horse else 1.0)*depth
			elif head and row==6:
				lift-=absf(sway)*2
				p.x+=cos(t)*.8
			elif not horse:
				var head_weight:=smoothstep(.57,.95,px)
				lift+=head_weight*size.y*(gather*.13+down*.067-recoil*.09+(.06 if row==3 else 0))
				p.x-=recoil*size.x*.05
			p.y+=lift
			if down>0:
				var leg_fold:=smoothstep(hip-.1,1.0,depth)
				p.x+=down*leg_fold*size.x*(.14 if px>.48 else -.06)
				p.y=minf(0,p.y*(1-.10*down)-leg_fold*down*2)
			var at:=Vector2i(p.round())
			dot(at.x,mini(0,at.y),color)
			if depth>hip and running and absf(p.x-x+mid)>1:
				dot(at.x+signi(roundi(p.x-x+mid)),mini(0,at.y),color)
	# Fill one-pixel seams between adjacent samples where joints flex.
	for y in range(-90,0):
		for x in range(-79,79):
			var v:=origin+Vector2i(x,y)
			if img.get_pixelv(v).a>0:continue
			for dir in [Vector2i.RIGHT,Vector2i.DOWN]:
				var a:=img.get_pixelv(v-dir)
				var b:=img.get_pixelv(v+dir)
				if a.a*b.a>0:
					img.set_pixelv(v,a)
					break

func land()->void:
	var lake:=src("lake")
	img=cut(lake,Rect2i(0,0,1983,793),800,280)
	save("shore")
	img=cut(lake,Rect2i(0,654,1983,139),800,51)
	save("meadow")
	var sky:=cut(lake,Rect2i(0,0,858,277),280,88)
	for y in 88:
		for x in 280:
			var c:=sky.get_pixel(x,y)
			if c.r<.4:sky.set_pixel(x,y,Color.TRANSPARENT)
	img=sky
	save("cloud")
	var cave:=Image.load_from_file(ProjectSettings.globalize_path("res://art/animation/limestone-gallery.png"))
	img=cut(cave,Rect2i(Vector2i.ZERO,cave.get_size()),1620,383)
	save("gallery")
	for name in ["rock","grass_tuft","kumys","reeds"]:
		var a:Texture2D=load("res://art/props-baked/"+name+".res")
		var part:=a.get_image()
		if part.is_compressed():part.decompress()
		img=cut(part,part.get_used_rect(),48,roundi(48.0*part.get_used_rect().size.y/part.get_used_rect().size.x))
		save(name)

func tiles()->void:
	# 8 interchangeable trail sections above 16 earth and shale variations.
	sheet(32,32,8,3)
	var palette:=[Color("58322b"),Color("70412c"),Color("89512f"),Color("a86435"),Color("c38b4d"),Color("e2aa5f"),Color("ffcf7a")]
	for row in 3:
		for i in 8:
			origin=Vector2i(i*32,row*32)
			box(0,0,32,32,palette[3-row])
			for j in 24:
				var x:=rng.randi_range(0,29)
				var y:=rng.randi_range(2,29)
				var w:=mini(32-x,rng.randi_range(3,14))
				var c:=rng.randi_range(0,3)
				box(x,y,w,2,palette[c])
				box(x,y-1,w-1,1,palette[c+1])
				if w>6:box(x+1,y+2,w-2,1,palette[0])
			if row==0:
				box(0,0,32,7,palette[5])
				box(0,0,32,1,palette[6])
				for j in 20:
					var x:=rng.randi_range(0,29)
					box(x,rng.randi_range(1,5),mini(32-x,rng.randi_range(1,6)),1,palette[rng.randi_range(4,6)])
				for x in 32:
					var a:=7+roundi(2*sin(.39*x+i))+rng.randi_range(0,2)
					box(x,6,1,a-2,Color("462a21"))
					box(x,5,1,a-3,Color("646124"))
					box(x,5,1,a-5,Color("97982a"))
					if x%3:box(x,5,1,2,Color("c6c54a"))
	save("trail")
	sheet(64,64,12,2)
	for i in N:
		cell(i,0)
		for j in range(34):
			var x:=rng.randi_range(-26,20)
			var length:=rng.randi_range(4,16+(i%4)*3)
			var a:=Vector2(x,0)
			var b:=a+Vector2(length*.28,-length)
			stroke(a,b,1,[Color("526321"),Color("b2b733"),Color("848f27")][j%3])
			if j%4==0:
				stroke(b,b+Vector2(3,-4),2,Color("ebc762"))
				stroke(b-Vector2(0,1),b+Vector2(2,-4),1,Color("ffefaf"))
			if j%8==1 and i%3==0:
				box(x,-length,4,3,Color("c43a24"))
				box(x+1,-length-1,2,2,Color("ff8051"))
		cell(i,1)
		if i<3:shield(i)
		elif i==3:
			for y in 6:box(-25+absi(y-3)*3,-y,50-absi(y-3)*6,1,Color("37202075"))
		elif i==4:
			for y in 8:box(-5+absi(4-y)/2,-y,10-absi(4-y),1,INK)
			box(-3,-7,6,6,Color("bf4525"))
			box(-1,-7,2,6,GOLD)
			box(-3,-6,3,2,LIT)
		elif i==5:
			box(-2,-16,5,11,INK)
			box(-1,-15,3,9,LIT)
			box(-2,-4,5,5,INK)
			box(-1,-3,3,3,GOLD)
		elif i==6:
			box(-4,-1,8,2,Color("633322"))
			box(-4,-4,2,3,Color("633322"))
			box(2,-4,2,3,Color("633322"))
		elif i==7:
			box(-2,-1,4,2,Color.WHITE)
		elif i==8:
			for j in 9:box(-4+absi(j-4),-j,9-2*absi(j-4),1,LIT)
		elif i==9:
			for j in 14:box(-7+absi(j-7)/2,-j,14-absi(j-7),1,Color("81512f"))
			box(-4,-12,6,4,Color("b68855"))
		elif i==10:
			box(-28,-3,56,3,Color("601e23"))
			box(-26,-5,52,3,Color("bf442b"))
			for j in range(-22,23,5):box(j,-4,3,2,GOLD)
			for j in [-14,0,14]:
				box(j-5,-8,10,3,INK)
				box(j-6,-10,12,3,LIT)
				box(j-4,-9,8,1,TEAL)
		else:
			box(-24,-3,48,3,INK)
			for n in range(-19,22,7):
				box(n,-7,6,5,Color("ac7543"))
				box(n+1,-6,4,3,BOOT)
			for n in range(-12,13,3):
				stroke(Vector2(n,-8),Vector2(n+3,-17-abs(n%7)),3,Color("f05a1a"))
				stroke(Vector2(n,-8),Vector2(n+2,-14),2,GOLD)
	save("details")

func shield(damage:int)->void:
	box(-4,-48,8,49,INK)
	box(-3,-48,6,48,BOOT)
	box(-2,-23,1,22,Color("ba7242"))
	for y in range(-22,23):
		for x in range(-22,23):
			var r:=x*x+y*y
			if r>484:continue
			var c:=INK
			if r<446:c=GOLD if y<1 else Color("b47536")
			if r<368:c=INK
			if r<328:c=[Color("9f532a"),Color("b96835"),Color("7e3b20"),Color("d38d4e")][posmod(x/5,4)]
			if r<328 and x%5==0:c=BOOT
			if absi(x)+absi(y) in [14,15]:c=Color("f1cc7f")
			if r<95:c=INK
			if r<75:c=TEAL
			if r<28:c=GOLD if y<0 else Color("bd7638")
			if r<16 and y<0:c=LIT
			dot(x,y-33,c)
	for i in 8:
		var at:=Vector2.RIGHT.rotated(i*PI/4)*20
		box(roundi(at.x)-1,roundi(at.y)-34,2,2,INK)
		dot(roundi(at.x),roundi(at.y)-34,LIT)
	for i in damage:
		var p:=Vector2(20*i-8,-54+41*i)
		for j in 6:
			var end:=p+Vector2(3 if j%2 else -2,3-6*i)
			stroke(p,end,2,INK)
			p=end


func graze(standing:Image,eating:Image,t:float)->void:
	# Match the two neck silhouettes at the withers. Rotate the neck and
	# poll as separate joints, advance one hoof while the muzzle drops.
	var pivot:=Vector2(60,35)
	var bend:=Vector2(79,12)
	var a:=1.65*t
	var skull:=bend-pivot
	img.fill_rect(Rect2i(origin-Vector2i(86,97),frame),Color.TRANSPARENT)
	for y in 80:
		for x in 96:
			var ground:=Vector2i(x-48,y-79)
			var body:=standing.get_pixel(x,y)
			if x<45 or (y>=27 and x<71) or (y>=46 and x<82):
				if y>=48 and x>33:
					var step:=roundi(5*t*smoothstep(48,75,y))
					body=standing.get_pixel(x+step if x<65 else maxi(0,x-step),y)
				if body.a>0:dot(ground.x,ground.y,body)
	for y in range(0,80):
		for x in range(38,115):
			var q:=Vector2(x,y)
			var v:=pivot+(q-pivot).rotated(-a)
			if v.x>=78:
				v=bend+(q-(pivot+skull.rotated(a))).rotated(-a*.48)
				if v.x<73 or v.y>27:continue
			var u:=Vector2i(v.round())
			if u.x<42 or u.x>=96 or u.y<0 or u.y>=42 or (u.y>=27 and u.x<60):continue
			var c:=standing.get_pixelv(u)
			if c.a>0:dot(x-48,y-79,c)
	if t>.92:
		# Settle into the authored low head pose before entering the feeding loop.
		img.fill_rect(Rect2i(origin-Vector2i(86,97),frame),Color.TRANSPARENT)
		img.blit_rect(eating,Rect2i(0,0,96,80),origin-Vector2i(48,79))
