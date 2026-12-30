extends "res://tools/zaisan_bake.gd"
## Offline raster preparation. All pages are stored in the project.
const DIR:="res://art/orda/"
const DEEP:=Color("170f1b")
const WARM:=Color("773820")
const BROWN:=Color("492028")
const EDGE:=Color("b46932")
const BLUE:=Color("0c353c")
const THREAD:=Color("239186")
const PALETTE:=[Color("157875"),Color("b53338"),Color("343447"),Color("e5e1cf"),Color("cc8025")]

func raw(file:String)->Image:
	var source:=Image.load_from_file(DIR+"source/"+file+".png")
	source.convert(Image.FORMAT_RGBA8)
	return source

func export_img(file:String)->void:
	if img.save_png(DIR+file+".png")!=OK:push_error(file)

func _initialize()->void:
	rng.seed=1725
	img=cut(raw("home"),Rect2i(0,0,1672,810),640,360)
	export_img("yurt")
	var landscapes:=raw("banners")
	for i in 3:
		img=cut(landscapes,Rect2i(8+512*i,80,496,760),180,208)
		export_img("banner"+str(i))
	var figures:=raw("ages")
	var bounds:=[Rect2i(83,45,195,827),Rect2i(392,6,224,866),Rect2i(727,0,283,872),Rect2i(1082,35,292,837),Rect2i(1433,5,309,867)]
	for id in 5:
		var man:=cut(figures,bounds[id],roundi(bounds[id].size.x*120.0/bounds[id].size.y),120)
		home(man,id)
		if id==2:
			img=cut(figures,bounds[id],72,224)
			export_img("portrait")
			portraits(img)
	for i in 4:plaque(i)
	weave()
	crest()
	symbols()
	sheet(26,28,6,5)
	for j in 5:
		for i in 6:
			origin=Vector2i(26*i+13,28*j+14)
			plate(i,j)
	export_img("armor")
	sheet(90,18,6,5)
	for j in 5:
		for i in 6:
			origin=Vector2i(90*i,18*j+8)
			lance(i,j)
	export_img("spears")
	# Steppe fighters for both arenas.
	for n in 2:
		var fighter:=cut(figures,bounds[n+1],23 if n==0 else 26,64)
		sheet(148,84,12,8)
		for j in 8:
			for i in 12:
				cell(i,j)
				person(fighter,0,Color("8f3430"),["idle","walk","run","jump","jab","sweep","finish","hurt"][j],i)
		for y in img.get_height():
			for x in img.get_width():
				var c:=img.get_pixel(x,y)
				if c.g>c.r*1.3 and c.b>c.r:dot_at(x,y,Color("ac3333" if n==0 else "4c3877")*(.45+c.g))
		export_img("guard"+str(n))
	print("Orda textures ready")

func dot_at(x:int,y:int,c:Color)->void:
	img.set_pixel(x,y,Color(c.r,c.g,c.b))

func portraits(base:Image)->void:
	# Keep the pose, facial pixels, fur, skin and engraved gold from the full plate.
	sheet(72,224,6,5)
	for style in 5:
		for rank in 6:
			var hue:Color=PALETTE[style]
			origin=Vector2i(72*rank,224*style)
			for y in 224:
				for x in 72:
					var c:=base.get_pixel(x,y)
					if c.a==0:continue
					if y>43 and y<186 and c.b>c.r*1.17 and c.g>c.r and c.g>.085:
						c=hue.darkened(clampf(.93-c.g*1.85,.0,.86)) if c.g<.5 else hue.lightened(c.g*.42)
					dot(x,y,c)
			if rank>=1:
				for j in range(4):
					for k in range(3):
						var x:=36+k*7
						var y:=79+j*5
						box(x,y,6,4,hue.darkened(.48))
						box(x,y,6,1,hue.lightened(.16))
						box(x+2,y+1,2,2,GOLD if rank>=3 else LIT)
			if rank>=2:
				for j in 4:
					box(12+2*j,81+j*4,19-2*j,4,DEEP)
					box(13+2*j,81+j*4,17-2*j,3,hue)
					box(13+2*j,84+j*4,17-2*j,1,GOLD)
					dot(16+2*j,82+j*4,LIT)
			if rank>=3:
				for j in 4:
					box(37,113+6*j,14,6,INK)
					box(38,113+6*j,12,5,hue.darkened(.37))
					box(38,117+6*j,12,1,GOLD)
					box(43,114+6*j,2,2,LIT)
			if rank>=4:
				for j in 14:
					box(10+j%2,143+j,3,1,GOLD)
					box(56-j%2,143+j,3,1,GOLD)
				box(12,178,43,2,LIT)
				box(12,180,43,3,GOLD)
			if rank>=5 or style==4:
				ram(25,66,1,LIT)
				ram(33,162,1,LIT)
				box(31,170,5,3,EDGE)
				box(32,170,3,2,LIT)
	export_img("fittings")

func segment(tex:Image,a:Vector2,b:Vector2,sx:int,sy:int,rows:int,width:int,cloth:Color)->void:
	var v:=b-a
	var d:=v.normalized()
	var across:=Vector2(d.y,-d.x)
	var half:=width/2
	for y in range(floori(minf(a.y,b.y))-half,ceili(maxf(a.y,b.y))+half+1):
		for x in range(floori(minf(a.x,b.x))-half,ceili(maxf(a.x,b.x))+half+1):
			var p:=Vector2(x,y)-a
			var along:=p.dot(d)
			var u:=roundi(p.dot(across))
			var q:=along/v.length()
			var radius:=half-int(q>.74)
			var dist:=Vector2(u,along-clampf(along,0,v.length())).length()
			if dist>radius:continue
			var c:=tex.get_pixel(clampi(sx+u,0,tex.get_width()-1),sy+roundi(clampf(q,0,1)*rows))
			if c.a<.5:c=cloth.darkened(.28)
			if dist>radius-1:c=INK
			elif u< -half+3:c=c.lightened(.12)
			elif u>half-3:c=c.darkened(.32)
			dot(x,y,c)

func boot(foot:Vector2,near:bool)->void:
	var x:=roundi(foot.x)
	var y:=roundi(foot.y)
	for j in 16:
		var w:=10+maxi(0,j-10)
		box(x-5,y+j-15,w,1,INK)
		if j==15:continue
		box(x-4,y+j-15,w-2,1,BOOT if near else BROWN)
		if near:box(x-2,y+j-15,3,1,EDGE if j<3 or j==9 else WARM)
		dot(x+2,y+j-15,GOLD if j in [1,9] else EDGE)
	box(x-4,y-14,9,1,GOLD if near else EDGE)
	box(x+5,y-4,4,1,EDGE)
	box(x+7,y-5,3,1,GOLD if near else EDGE)
	box(x-5,y-1,15,1,DEEP)

func palm(at:Vector2)->void:
	var p:=Vector2i(at.round())
	for j in 8:
		var w:=3 if j in [0,7] else 4
		box(p.x-w,p.y-4+j,w*2,1,INK)
		if j>0 and j<7:box(p.x-w+1,p.y-4+j,w*2-2,1,SKIN if j<5 else EDGE)
	box(p.x-2,p.y-2,5,1,Color("ffce90"))
	box(p.x+1,p.y,3,1,EDGE)
	dot(p.x+1,p.y+1,WARM)

func home(persona:Image,id:int)->void:
	sheet(100,128,12,6)
	var robe:Color=[Color("12525a"),Color("21535a"),Color("22525a"),Color("203f7b"),Color("184c4b")][id]
	for a in 6:
		for i in 12:
			cell(i,a)
			var t:=i/11.0
			var gait:=sin(TAU*i/12)
			var reach:=smoothstep(.04,.32,t)*(1-smoothstep(.68,.98,t)) if a>=2 else 0.0
			var rise:=roundi(-absf(gait)*3) if a==1 else roundi(-gait)+roundi(reach*4 if a==4 else 0.0)
			var lean:=roundi(reach*5) if a!=3 else 0
			if a==1:
				for side in [-1,1]:
					var foot:=Vector2(roundf(side*gait*15),-roundf(maxf(0,side*cos(TAU*i/12))*8))
					var knee:=foot*.55+Vector2(4,-18)
					limb(Vector2(side*5,-35+rise),knee,11,robe)
					limb(knee,foot-Vector2(0,6),10,BOOT if side==1 else BROWN)
					boot(foot,side==1)
			for y in 120:
				if a==1 and y>=int([90,96,96,106,109][id]):continue
				var dx:=roundi(lean*(1-smoothstep(40,90,y)))
				for x in persona.get_width():
					var c:=persona.get_pixel(x,y)
					if a>0 and y>=37 and y<81 and x-persona.get_width()/2<4 and c.a>0:
						var local:=x-persona.get_width()/2
						c=robe.darkened(.12+.06*absf(local%4))
						if local< -10:c=INK if local< -14 else robe.darkened(.37)
						if id in [1,2] and y<78 and (y%6==0 or x%6==0):c=GOLD if y%6==0 else INK
						if y in [56,57,58,59]:c=EDGE if y==56 else BOOT
					if c.a>0:dot(x-persona.get_width()/2+dx,y-119+roundi(rise*(1-smoothstep(65,116,y))),c)
			if a<1:continue
			var joint:=Vector2(-5+lean,-81+rise)
			var wrist:=Vector2(-3,-46+rise)
			if a==1:wrist+=Vector2(-gait*16,-5*absf(gait))
			if a==2:wrist=wrist.lerp(Vector2(38,-69),reach)
			if a==3:wrist=wrist.lerp(Vector2(15,-88),reach)
			if a==4:wrist=wrist.lerp(Vector2(32,-52+gait*2),reach)
			if a==5:wrist=wrist.lerp(Vector2(32,-96+gait*6),reach)
			if a==4 and reach>.15:
				limb(joint+Vector2(10,0),wrist+Vector2(4,-8),8,robe.darkened(.2))
				limb(wrist+Vector2(4,-8),wrist+Vector2(9,-10),5,SKIN)
			var elbow:=joint.lerp(wrist,.5)+Vector2(-2,4+reach*12)
			var sample:int=persona.get_width()/2-[5,6,6,6,7][id]
			segment(persona,joint,elbow,sample,36,18,12,robe)
			segment(persona,elbow,wrist,sample,54,14,10,robe)
			stroke(wrist.lerp(elbow,.30),wrist.lerp(elbow,.24),8,GOLD)
			stroke(wrist.lerp(elbow,.23),wrist.lerp(elbow,.18),8,EDGE)
			palm(wrist+Vector2(2,1))
			if a==3 and reach>.04:
				var at:=Vector2i(wrist.round())
				for j in 7:
					box(at.x-7+j/2,at.y-9+j,17-j,1,[INK,LIT,Color.WHITE,THREAD,GOLD,LIT,INK][j])
	export_img("age"+str(id))

func ram(x:int,y:int,k:int,c:Color)->void:
	for side in [-1,1]:
		for p in [Vector2i(0,4),Vector2i(1,3),Vector2i(2,2),Vector2i(3,1),Vector2i(4,0),Vector2i(5,0),Vector2i(6,0),Vector2i(7,1),Vector2i(8,2),Vector2i(8,3),Vector2i(8,4),Vector2i(7,5),Vector2i(6,5),Vector2i(5,4),Vector2i(5,3)]:
			box(x+side*p.x*k,y+p.y*k,k,k,c)
	box(x,y+4*k,k,3*k,c)

func weave()->void:
	sheet(640,360,1,1)
	origin=Vector2i.ZERO
	img.fill(Color("09262b"))
	for y in range(0,360,2):
		for x in range(y%4,640,4):
			box(x,y,2,1,Color("103338" if rng.randf()>.2 else "153839"))
	for edge in [0,1]:
		var x:int=edge*606
		box(x,0,34,360,DEEP)
		box(x+2,0,30,360,BROWN)
		for u in [3,6,27,30]:box(x+u,0,1,360,GOLD if u in [6,27] else EDGE)
		for i in 15:
			ram(x+16,i*24+3,1,GOLD)
			ram(x+16,i*24+11,1,EDGE)
		for y in [0,349]:
			box(0,y,640,11,DEEP)
			box(0,y+2,640,7,WARM)
			box(0,y+3,640,1,GOLD)
			box(0,y+7,640,1,EDGE)
			for j in 80:box(j*8,y+5,5,1,EDGE)
	export_img("felt")

func plaque(kind:int)->void:
	sheet(88,40,1,1)
	origin=Vector2i.ZERO
	var base:Color=[Color("42202a"),BLUE,Color("126659"),Color("743124")][kind]
	for y in 40:
		for x in 88:
			var dx:=mini(x,87-x)
			var dy:=mini(y,39-y)
			var d:=mini(mini(dx,dy),floori((dx+dy-7)*.7))
			if d<0:continue
			var c:=base if y%3 else base.lightened(.034)
			if kind in [0,3] and rng.randf()<.14:c=base.lightened(.06)
			if d<7:c=[DEEP,EDGE,LIT if y<20 else GOLD,WARM,BROWN,EDGE,DEEP][d]
			dot(x,y,c)
	for x in [8,79]:
		for y in [8,31]:
			for n in range(4,-1,-1):
				for j in range(-n,n+1):
					box(x-j if j>0 else x+j,y+n-absi(j),2*absi(j)+1,1,[LIT,GOLD,EDGE,WARM,DEEP][n])
					box(x-absi(j),y-n+absi(j),2*absi(j)+1,1,[LIT,GOLD,EDGE,WARM,DEEP][n])
		dot(x,7,LIT)
	export_img("wood"+str(kind))

func crest()->void:
	sheet(320,98,1,1)
	origin=Vector2i.ZERO
	for x in 320:
		var d:=absi(x-160)
		var top:=maxi(3,mini(25,3+floori(d*.49)))+maxi(0,d-142)
		var bottom:=94-mini(d/3,10)-maxi(0,d-129)
		for y in range(top,bottom):
			var rim:=mini(y-top,bottom-1-y)
			var c:Color=[Color("452029"),Color("4d2326"),Color("592925"),Color("632f25")][(y/7)%4]
			if rng.randf()>.85:c=c.lightened(.054)
			if y%9==0:c=c.darkened(.22)
			if rim<9:c=[DEEP,DEEP,EDGE,LIT,GOLD,WARM,DEEP,EDGE,WARM][rim]
			dot(x,y,c)
	for side in [-1,1]:
		var x:int=160+side*125
		ram(x,41,2,WARM)
		ram(x,40,2,GOLD)
		ram(x,57,1,LIT)
		for i in 5:
			box(160+side*(20+6*i)-1,17+i,4,2,GOLD)
	for y in range(-17,18):
		for x in range(-17,18):
			var d:=roundi(Vector2(x,y).length())
			if d<=17:dot(160+x,20+y,[DEEP,EDGE,LIT,GOLD,WARM,DEEP][17-d] if d>=12 else BLUE)
	ram(160,16,1,LIT)
	box(159,24,3,3,GOLD)
	export_img("crest")

func symbols()->void:
	sheet(22,22,12,1)
	for id in 12:
		origin=Vector2i(id*22+11,11)
		match id:
			0: # Asyk, the two lobes and a recessed saddle
				for y in 16:
					var x:int=[1,-2,-5,-6,-6,-5,-4,-5,-7,-8,-8,-8,-7,-5,-4,-3][y]
					var w:int=[4,9,13,15,15,13,11,11,13,14,14,14,13,10,8,5][y]
					box(x,y-8,w,1,DEEP)
					if y>0 and y<15:
						box(x+1,y-8,w-2,1,EDGE)
						box(x+1,y-8,w-4,1,GOLD)
						box(x+2,y-8,w/2,1,LIT)
				box(-1,-3,5,4,WARM)
				box(-3,1,5,2,EDGE)
				box(-4,-6,6,1,Color.WHITE)
			1:
				for n in 8:
					var d:=Vector2.from_angle(n*PI/4)
					stroke(d*7,d*9,2,GOLD)
				for j in range(-5,6):
					var w:=mini(5,7-absi(j))
					box(-w,j,2*w,1,GOLD if j>0 else LIT)
			2:
				for j in range(-7,8):box(-5,j,14-2*absi(j)+1,1,LIT if j<=0 else GOLD)
			3:
				for j in range(-7,9):
					var w:=mini(8,9-j)
					box(-w,j,2*w,1,GOLD)
					if w>3 and j>-6:box(2-w,j,2*w-4,1,BLUE)
				ram(0,-3,1,LIT)
			4:
				for i in 8:
					var d:=Vector2.from_angle(i*PI/4)
					stroke(d*6,d*8,4,GOLD)
				for j in range(-6,7):
					var w:=mini(7,9-absi(j))
					box(-w,j,w*2,1,LIT)
				box(-3,-3,6,6,BROWN)
			5,6:
				var c:=Color("83ffd9") if id==5 else Color("ff966d")
				box(-3,-9,7,11,c)
				box(-2,-10,5,13,c)
				for x in [-6,6]:box(x,-2,2,7,c)
				box(-5,4,12,2,c)
				box(0,6,2,3,c)
				box(-4,9,10,1,c)
				for y in [-7,-4,-1]:box(-3,y,3,1,BLUE)
				if id==6:stroke(Vector2(-9,8),Vector2(9,-9),2,Color("df3a29"))
			7,8:
				var side:=1 if id==7 else -1
				for y in range(-8,9):box(side*(absi(y)-5)-2,y,5,1,LIT if y<=0 else GOLD)
			9:
				stroke(Vector2(-8,8),Vector2(6,-6),3,GOLD)
				stroke(Vector2(3,-3),Vector2(8,-8),5,LIT)
				stroke(Vector2(9,-9),Vector2(10,-10),1,LIT)
				box(-1,-3,3,5,Color("bf3534"))
			10:
				for x in [-5,2]:box(x,-6,4,13,LIT)
			11:ram(0,-4,1,GOLD)
	export_img("icons")

func plate(rank:int,style:int)->void:
	var hue:Color=PALETTE[style]
	var trim:=GOLD if rank>2 or style==4 else Color("abb8bf")
	var w:=8+rank/2
	for y in range(-9,10):
		var width:=w-maxi(0,-y-6)-maxi(0,y-6)/2
		box(-width,y,width*2,1,DEEP)
		box(-width+1,y,width*2-2,1,hue.darkened(.28 if y%4==0 else 0))
		box(-width+1,y,3,1,hue.darkened(.4))
		box(width-3,y,2,1,hue.lightened(.16))
		if rank>0 and y%4!=0 and y<6:
			for x in range(-width+1,width-1,4):
				dot(x,y,DEEP)
				dot(x+1,y,hue.lightened(.13))
		if rank>=1 and y%4==0:
			for x in range(-width+1,width-2,4):
				box(x,y,3,1,trim.darkened(.2))
				dot(x+1,y+1,DEEP)
	box(-w+1,7,w*2-2,2,WARM)
	box(-1,7,4,2,trim)
	if rank>=2:
		for y in 7:
			box(-12,-10+y,10-y/3,1,DEEP)
			box(-11,-10+y,8-y/3,1,trim if y%3==0 else hue)
	if rank>=3:
		box(-4,-7,9,13,hue.darkened(.33))
		box(-4,-7,9,1,GOLD)
		box(-4,5,9,1,EDGE)
		for x in [-5,5]:box(x,-7,1,13,GOLD)
	if rank>=4:
		for x in [-7,-2,3]:
			box(x,9,5,4,DEEP)
			box(x+1,9,4,3,hue)
			box(x+1,12,4,1,GOLD)
	if rank>=5 or style==4:
		ram(0,-5,1,LIT)
		box(-2,3,5,1,GOLD)
		dot(0,2,Color.WHITE)
	else:
		for y in range(-3,4):box(-3+absi(y),y,7-absi(y)*2,1,trim)
		box(-1,-1,3,3,hue.darkened(.3))

func lance(rank:int,style:int)->void:
	var c:Color=PALETTE[style]
	box(0,-2,79,5,DEEP)
	box(1,-1,77,3,c.darkened(.35))
	box(1,-1,77,1,c.lightened(.38))
	box(2,-2,4,5,GOLD)
	for j in rank+1:
		box(52-7*j,-2,2,5,GOLD)
		box(52-7*j,-1,1,2,LIT)
	if rank>=2 or style==4:
		for i in range(8,54,6):
			dot(i,0,LIT)
			dot(i+1,-1,GOLD)
			dot(i+2,0,LIT)
			dot(i+1,1,GOLD)
	for i in range(13+rank):
		var w:=1+roundi(sin(PI*i/(13+rank))*(2+rank*.55))
		box(89-i,-w,1,w*2+1,DEEP)
		box(89-i,-w+1,1,w,Color("fff4ce") if rank>=4 else Color("e4f3ff"))
		box(89-i,1,1,w-1,GOLD if rank>=4 else Color("658096"))
	box(69,-3,4,7,GOLD)
	if rank>0:
		for j in rank:
			stroke(Vector2(69,0),Vector2(58-j,3+j),2,c.lightened(j*.09))
	if rank>=3:
		for side in [-1,1]:stroke(Vector2(74,0),Vector2(68,side*(rank+1)),2,LIT)

