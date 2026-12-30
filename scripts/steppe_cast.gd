extends RefCounted
## Positions are local integer pixels. Phase is one complete stride or gesture.
const COMPANY=preload("res://art/animation/cast/companions.png")
const HERO_IDS:=[0,1,2,15,3]
const PEOPLE=preload("res://art/animation/cast/warriors.png")
const HORSES=preload("res://art/animation/cast/steppe-steed.png")
const BUSTS=[Rect2(125,54,201,380),Rect2(528,0,247,434),Rect2(968,0,265,434),Rect2(1358,0,342,434),Rect2(72,444,280,441),Rect2(526,448,274,437),Rect2(950,444,299,441),Rect2(1360,444,327,441),
	Rect2(109,48,226,390),Rect2(538,4,239,434),Rect2(968,12,272,426),Rect2(1423,42,253,396),
	Rect2(70,449,308,434),Rect2(478,449,345,434),Rect2(941,449,305,434),Rect2(1365,449,345,434)]
const HORSE_FRAMES=[Rect2(7,49,433,357),Rect2(449,47,438,359),Rect2(894,45,435,361),Rect2(1329,28,445,339),Rect2(2,500,446,293),Rect2(450,500,437,324),Rect2(890,500,439,314),Rect2(1329,497,445,335)]
const SEATS=[Vector2(208,231),Vector2(211,231),Vector2(216,231),Vector2(217,201),Vector2(222,166),Vector2(218,182),Vector2(217,177),Vector2(216,184)]
const BITS=[Vector2(389,250),Vector2(395,250),Vector2(394,250),Vector2(399,245),Vector2(404,196),Vector2(400,227),Vector2(392,220),Vector2(396,240)]
const COATS=["196269","16545c","145763","233658","583349","79352d","245254","822b3e","187677","a63532","ad672b","244975","7c2838","913d2b","236465","134651"]
const INK=Color("211823")
const BRASS=Color("dca354")
const STEEL=Color("c6ced2")
const BOOT=Color("573325")
const SKIN=Color("e4a365")
const LIFT=[0,1,3,4,3,1,0,1,3,4,3,1]

static func stroke(c:CanvasItem,a:Vector2,b:Vector2,w:int,ink:Color)->void:
	c.draw_line(a.round(),b.round(),ink,w,false)

static func link(c:CanvasItem,a:Vector2,b:Vector2,w:int,color:Color)->void:
	stroke(c,a,b,w+3,INK)
	stroke(c,a,b,w,color.darkened(.38))
	stroke(c,a+Vector2(-1,0),b+Vector2(-1,0),maxi(2,w-4),color)
	stroke(c,a+Vector2(-2,-1),b+Vector2(-2,-1),2,color.lightened(.18))

static func leg(c:CanvasItem,hip:Vector2,knee:Vector2,sole:Vector2,near:bool,coat:Color)->void:
	var leather:=BOOT if near else BOOT.darkened(.3)
	link(c,hip,knee,16,coat.darkened(.23))
	var ankle:=sole-Vector2(2,6)
	link(c,knee,ankle,11,leather)
	stroke(c,knee,knee.lerp(ankle,.18),14,INK)
	stroke(c,knee,knee.lerp(ankle,.13),12,leather.lightened(.14))
	var toe:=sole+Vector2(10,-5)
	link(c,ankle,toe,6,leather)
	stroke(c,sole+Vector2(-6,-1),sole+Vector2(12,-2),3,INK)
	stroke(c,toe-Vector2(2,1),toe+Vector2(3,-3),2,BRASS)

static func steed(c:CanvasItem,phase:float,clip:String,foe:bool)->Array:
	var f:=posmod(floori(phase*12),12)
	var idx:int=0
	if clip=="jump":idx=3
	elif clip=="walk": idx=[0,1,1,1,1,0,0,2,2,2,2,0][f]
	elif clip=="run": idx=[4,4,4,5,5,5,6,6,6,7,7,7][f]
	var src:Rect2=HORSE_FRAMES[idx]
	var anchor:Vector2=SEATS[idx]
	var bit:Vector2=BITS[idx]
	var size:Vector2=(src.size*.43).round()
	var p:=Vector2(-roundf(anchor.x*.43),-size.y)
	if idx==4: p.y-=15
	if idx==6: p.y-=6
	if idx==3: p.y+=5
	var saddle:=Vector2(0,p.y+size.y-roundf(anchor.y*.43))
	var mouth:=Vector2(p.x+roundf(bit.x*.43),p.y+size.y-roundf(bit.y*.43))
	c.draw_texture_rect_region(HORSES,Rect2(p,size),src,Color("948da2") if foe else Color.WHITE)
	# A braided breast strap that follows the sewn saddle and moving bit.
	var chest:=saddle.lerp(mouth,.61)+Vector2(0,25)
	var knot:=chest+Vector2(4,6)
	stroke(c,saddle+Vector2(13,1),chest,4,INK)
	stroke(c,saddle+Vector2(13,1),chest,2,BRASS)
	stroke(c,mouth+Vector2(-4,4),chest,4,INK)
	stroke(c,mouth+Vector2(-4,4),chest,2,BRASS)
	c.draw_rect(Rect2(chest-Vector2(4,4),Vector2(9,9)),INK)
	c.draw_rect(Rect2(chest-Vector2(3,3),Vector2(7,7)),BRASS)
	c.draw_rect(Rect2(chest-Vector2(1,1),Vector2(3,3)),Color("df4936") if foe else Color("33bbc1"))
	for j in range(3):
		var d:=Vector2(-5+j*4+roundf(3*sin(TAU*phase)),10+2*(j%2))
		stroke(c,knot-Vector2(4,1),knot+d,2,Color("ac3433") if foe else Color("197176"))
	return [saddle,mouth]

static func body(c:CanvasItem,id:int,belt:Vector2,tint:Color,wear:int)->void:
	var src:Rect2=BUSTS[id]
	var sheet:=COMPANY if id>=8 else PEOPLE
	var h:=94.0 if id in [3,12,13,15] else 89.0
	var w:=roundf(src.size.x*h/src.size.y)
	var left:=belt.x-roundf(w*(.60 if id in [3,12,13,14,15] else .53))
	var dest:=Rect2(left,belt.y-h,w,h)
	# Keep the shoulder plates, leave the lower sleeve to the animated arm.
	var trim:=0.23 if id in [1,2,4,5,8,9,10,11,12,13,14,15] else 0.0
	var cut:=roundf(h*.75)
	c.draw_texture_rect_region(sheet,Rect2(dest.position,Vector2(w,cut)),Rect2(src.position,Vector2(src.size.x,src.size.y*cut/h)),tint)
	c.draw_texture_rect_region(sheet,Rect2(left+roundf(w*trim),belt.y-h+cut,w-roundf(w*trim),h-cut),Rect2(src.position+src.size*Vector2(trim,cut/h),src.size*Vector2(1.0-trim,1.0-cut/h)),tint)
	if id in [2,3,4,5,12,13,14,15] and wear>=2:
		var dent:=belt+Vector2(6,-27)
		c.draw_rect(Rect2(dent,Vector2(9,6)),Color("352839"))
		c.draw_rect(Rect2(dent+Vector2(2,1),Vector2(6,3)),Color("655869"))
		stroke(c,dent+Vector2(1,6),dent+Vector2(8,5),2,STEEL)
	for n in range(mini(5,wear)):
		var s:=belt+Vector2(4+(n*7)%12,-12-(n*11)%21)
		stroke(c,s,s+Vector2(5,-4),3,INK)
		stroke(c,s+Vector2(1,1),s+Vector2(5,-2),1,STEEL)

static func banner(c:CanvasItem,belt:Vector2,time:float)->void:
	var top:=belt+Vector2(-39,-120)
	link(c,top,belt+Vector2(-16,17),3,BOOT)
	stroke(c,top-Vector2(2,8),top,4,BRASS)
	for i in range(36):
		var p:=top+Vector2(-2*i,5+roundf(sin(time*5.0-i*.23)*3+i*.21))
		var h:=32-floori(i*.25) if i<24 else 26-(i-24)*2
		c.draw_rect(Rect2(p,Vector2(2,h)),Color("0c525c") if i%17<9 else Color("156677"))
		c.draw_rect(Rect2(p,Vector2(2,2)),BRASS)
		c.draw_rect(Rect2(p+Vector2(0,h-2),Vector2(2,2)),BRASS)
		if absi(i-11)<=5:
			for sign_y in [-1,1]:
				c.draw_rect(Rect2(p+Vector2(0,14+(5-absi(i-11))*sign_y*2),Vector2(2,3)),Color("ffce70"))

static func pose(c:CanvasItem,foot:Vector2,dir:float,id:int,clip:String,t:float,scale:float,time:float,options:Dictionary={})->void:
	if not is_instance_valid(c) or not foot.is_finite() or not is_finite(t): return
	if id < 0 or id >= BUSTS.size():return
	var mounted:bool=options.get("mounted",false)
	var foe:=id in [4,5,12,13]
	var civilian:bool=options.get("civilian",false)
	var attack:=clip in ["attack","aim","strike"]
	var bow:bool=options.get("bow",false)
	var combo:int=options.get("combo",1)
	var gait:String=options.get("gait",clip)
	var cycle:float=options.get("cycle",t)
	if not is_finite(cycle):return
	var coat:=Color(COATS[id])
	var kit=c.get("gear") if id in HERO_IDS else null
	var tint:Color=options.get("tint",Color.WHITE)
	var frame:=posmod(floori(cycle*12.0),12)
	var progress:=roundf(clampf(t,0,1)*16.0)/16.0
	var cheer:=progress if clip=="cheer" else 0.0
	var bow_head:float=options.get("bow_head",0.0)
	var turning:float=options.get("turn",0.0)
	var crossing:bool=options.get("cross",false)
	var swing:=sin(TAU*frame/12.0)
	var moving:=gait in ["walk","run"]
	var kneel:=smoothstep(.04,.65,progress) if clip=="down" else 0.0
	var tuck:=sin(PI*clampf(cycle,0,1)) if gait=="jump" else 0.0
	var sip:=smoothstep(.05,.40,progress)*(1.0-smoothstep(.66,.97,progress)) if clip=="drink" else 0.0
	var thrust:=0.0
	if attack:
		thrust=-.22*smoothstep(0,.26,progress)+1.22*smoothstep(.26,.52,progress)-smoothstep(.68,1.0,progress)
	var hurt:=sin(PI*progress) if clip=="hurt" else 0.0
	var block:=sin(PI*progress) if clip=="block" else 0.0
	var lean:=roundf(thrust*(14 if combo==3 else 9)-hurt*8+block*3)
	var base:=foot.round()
	c.draw_set_transform(base,0,Vector2(dir*scale*(1.0-turning*.31),scale))
	var belt:=Vector2(roundf(-12*kneel),-65+roundf(43*kneel))
	var knee:=Vector2(9,-32)
	var sole:=Vector2(9,0)
	var mouth:=Vector2.ZERO
	if mounted:
		var anchors:=steed(c,cycle,gait,foe)
		belt=anchors[0]+Vector2(0,-9+roundf(2*sin(TAU*cycle*2)) if moving else -9+roundf(sin(time*2.5)))
		mouth=anchors[1]
		knee=belt+Vector2(23,20)
		sole=belt+Vector2(14,49)
	else:
		if moving: belt.y+=float(LIFT[frame])
		else: belt.y+=roundf(sin(time*2.9+id))
		for side in [-1.0,1.0]:
			var stride:float=swing*side if moving else 0.0
			var lift:=maxf(0,cos(TAU*cycle)*side) if moving else 0.0
			var reach:=32 if gait=="run" else 22
			var ankle:=Vector2(roundf(stride*reach) if moving else side*14,-roundf(lift*(23 if gait=="run" else 12)))
			var joint:=Vector2(roundf(ankle.x*.5+6+lift*13),-32+roundf(ankle.y*.75))
			if gait=="jump":
				ankle=ankle.lerp(Vector2(16*side,-13-8*side),tuck)
				joint=joint.lerp(Vector2(19+12*side,-48),tuck)
			if kneel>0:
				joint=joint.lerp(Vector2(19*side,-9),kneel)
				ankle=ankle.lerp(Vector2(19*side-21,-3),kneel)
			if side<0: leg(c,belt,joint,ankle,false,coat)
			else:
				knee=joint
				sole=ankle
	belt.x+=lean
	if id in [3,13,15] and not civilian:
		# Wind catches the lining in bands, while the upper clasp stays anchored.
		var wool:=Color("15636a") if id==15 else Color("902e32")
		for strip in range(15):
			var flow:=roundf(strip*.55*sin(time*4.5-strip*.25))
			var tail:=belt+Vector2(-15-strip*(4 if moving else 2),-44+strip*4+flow)
			stroke(c,tail,tail+Vector2(-9,25-strip),10,INK)
			stroke(c,tail,tail+Vector2(-9,25-strip),7,wool.lightened(float(strip%4)*.042))
			c.draw_rect(Rect2(tail+Vector2(-11,22-strip),Vector2(6,3)),BRASS)
	if id==3 and not mounted and clip!="down" and options.get("banner",true): banner(c,belt,time)
	var far_hand:=belt+Vector2(26,-8)
	if mounted:
		far_hand+=Vector2(-8,-7) if gait=="run" else Vector2(5,1)
		var sag:=Vector2(2,3 if gait=="run" else 12)
		var midpoint:=far_hand.lerp(mouth,.5)+sag
		for edge in [0,1]:
			var col:=INK if edge==0 else Color("b57746")
			stroke(c,far_hand,midpoint,4-edge*2,col)
			stroke(c,midpoint,mouth,4-edge*2,col)
	elif moving: far_hand.x+=roundf(swing*16)
	if bow and attack: far_hand=belt+Vector2(49,-33)
	if cheer>0:far_hand=far_hand.lerp(belt+Vector2(47,-83),cheer)
	if clip in ["catch","throw"]:far_hand=belt+Vector2(40,-20)
	var far_shoulder:=belt+Vector2(11,-31)
	var far_elbow:=far_shoulder.lerp(far_hand,.5)+Vector2(5,8)
	link(c,far_shoulder,far_elbow,12,coat.darkened(.24))
	link(c,far_elbow,far_hand,10,coat.darkened(.24))
	link(c,far_hand,far_hand+Vector2(1,5),7,SKIN)
	var hem:=belt+Vector2(-4,17 if not civilian else 31)
	link(c,belt+Vector2(0,-4),hem,34,coat)
	stroke(c,hem+Vector2(-18,-3),hem+Vector2(16,-3),2,BRASS)
	leg(c,belt+Vector2(-3,2),knee,sole,true,coat)
	if mounted:
		stroke(c,sole+Vector2(-8,1),sole+Vector2(10,1),2,BRASS)
	if bow_head>0:
		c.draw_set_transform(base+Vector2(dir*belt.x,belt.y)*scale,dir*.24*bow_head,Vector2(dir*scale,scale))
		body(c,id,Vector2.ZERO,tint,0)
		c.draw_set_transform(base,0,Vector2(dir*scale,scale))
	else:
		body(c,id,belt,tint,int(options.get("wear",0)))
	if kit!=null and kit.custom_armor and clip!="down":
		c.draw_texture_rect(kit.armor,Rect2(belt-Vector2(26,47),Vector2(52,56)),false)
	if not mounted:
		for j in range(3):
			var tab:=belt+Vector2(-17+j*12,0)
			var end:=tab+Vector2(-5+roundf(swing*3) if moving else -1,20+j%2*3)
			stroke(c,tab,end,12,INK)
			stroke(c,tab,end,10,coat.darkened(.18*j))
			if id in [2,3,4,5,12,13,14,15]:
				for k in range(3):
					var plate:=tab.lerp(end,.16+k*.28).round()
					c.draw_rect(Rect2(plate-Vector2(4,0),Vector2(9,5)),Color("374053"))
					c.draw_rect(Rect2(plate-Vector2(4,0),Vector2(9,1)),STEEL)
					c.draw_rect(Rect2(plate-Vector2(3,-1),Vector2(2,2)),BRASS)
			else:
				var gem:=tab.lerp(end,.57).round()
				stroke(c,gem-Vector2(3,0),gem+Vector2(3,0),2,BRASS)
				stroke(c,gem-Vector2(0,3),gem+Vector2(0,3),2,BRASS)
			stroke(c,end-Vector2(5,2),end+Vector2(5,-2),2,BRASS)
	var shoulder:=belt+Vector2(-12,-31)
	var hand:=belt+Vector2(11,-5)
	if mounted: hand=far_hand+Vector2(-7,4)
	elif moving: hand.x-=roundf(swing*17)
	elif civilian: hand+=Vector2(-13+roundf(sin(time*2.0)*4),9)
	if attack:
		var path:=sin(PI*progress)
		var draw_back:=smoothstep(.5,1,progress)
		hand=belt+Vector2(roundf(10+thrust*36),-20+roundf(thrust*(-11 if combo==2 else 6 if combo==3 else -3)))
		if combo==2:hand.y+=roundf(path*(19-40*progress))
		if combo==3:hand.y+=roundf(path*(-34+47*progress)+draw_back*4)
	elif clip=="block": hand=belt+Vector2(19,-32)
	elif clip=="hurt": hand=belt+Vector2(4,-4)
	if clip=="talk":hand=belt+Vector2(20,-22+roundf(sin(time*4)*7))
	if clip in ["catch","throw"]:hand=belt+Vector2(33,-17)
	if cheer>0:hand=hand.lerp(belt+Vector2(-50,-82),cheer)
	if clip=="drink":
		hand=belt+Vector2(22,-22-roundf(sip*26))
		var bowl:=hand+Vector2(0,-8)
		stroke(c,bowl-Vector2(7,0),bowl+Vector2(7,0),8,INK)
		stroke(c,bowl-Vector2(7,1),bowl+Vector2(7,-1),5,Color("e9d3ae"))
		stroke(c,bowl-Vector2(10,4),bowl+Vector2(10,-4),2,BRASS)
	if bow and attack:
		hand=belt+Vector2(roundf(7+thrust*30),-33)
		for side in [-1,1]:
			var end:=far_hand+Vector2(-12,side*39)
			stroke(c,far_hand,end,4,BOOT)
			stroke(c,end,hand,1,Color("f6d695"))
		stroke(c,hand,far_hand+Vector2(25,0),2,BRASS)
	elif attack or clip=="block" or crossing or (id in [4,12,13] and clip not in ["down","hurt"]):
		var axis:=Vector2(.21,-.98) if clip=="block" else Vector2(1, -.13 if combo==2 else .09 if combo==3 else 0)
		if attack and not crossing:
			if combo==2:axis.y=lerpf(.23,-.32,smoothstep(.13,.74,progress))
			if combo==3:axis.y=lerpf(-.67,.26,smoothstep(.13,.68,progress))
		if crossing:
			hand=belt+Vector2(34,-24)
			axis=Vector2(1,-.24)
		elif not attack and clip!="block":
			axis=Vector2(.78,-.62)
		var tip:=hand+axis*(143 if mounted else 104)
		var start:=hand-axis*53
		if kit!=null and kit.custom_spear:
			c.draw_set_transform(base+Vector2(start.x*dir,start.y)*scale,axis.angle()*dir,Vector2(scale*dir,scale))
			c.draw_texture_rect(kit.spear,Rect2(0,-14,start.distance_to(tip),28),false)
			c.draw_set_transform(base,0,Vector2(dir*scale,scale))
		else:
			stroke(c,start,tip,5,INK)
			stroke(c,start,tip,3,Color("ae6a34"))
			stroke(c,start-Vector2(0,1),tip-Vector2(0,1),1,Color("e8b563"))
			for j in range(8):
				var a:=tip-axis*float(j*3)
				stroke(c,a,a-axis*3,2+mini(j,8-j)*2,INK)
				stroke(c,a,a-axis*3,1+mini(j,8-j),STEEL)
			stroke(c,tip-axis*26,tip-axis*31,7,BRASS)
			var knot:=tip-axis*31
			for strand in range(3):
				var end:=knot+Vector2(-19+strand*4,roundf(sin(time*8+strand)*3)+8+strand*2)
				stroke(c,knot,end,3,Color("c0342d") if foe else Color("1da397"))
	var elbow:=shoulder.lerp(hand,.5)+Vector2(-6,roundf(13*(1-maxf(thrust,0))))
	if sip>0: elbow+=Vector2(-4,sip*10)
	if cheer>0:elbow+=Vector2(-7,-13)*cheer
	link(c,shoulder,elbow,13,coat)
	if id in [2,3,4,5,12,13,14,15]:
		for p in range(3):
			var v:=shoulder.lerp(elbow,p*.18)
			stroke(c,v,v.lerp(elbow,.16),16-p,INK)
			stroke(c,v,v.lerp(elbow,.13),13-p,Color("667186"))
			stroke(c,v,v.lerp(elbow,.05),13-p,BRASS if p==0 else STEEL)
	else:
		stroke(c,shoulder.lerp(elbow,.2),shoulder.lerp(elbow,.31),13,BRASS)
	link(c,elbow,hand,10,BOOT if not civilian else coat)
	stroke(c,hand.lerp(elbow,.26),hand.lerp(elbow,.4),12,BRASS)
	link(c,hand-Vector2(1,3),hand+Vector2(1,4),8,SKIN)
	stroke(c,hand+Vector2(-2,0),hand+Vector2(3,0),1,BOOT)
	c.draw_set_transform(Vector2.ZERO)
