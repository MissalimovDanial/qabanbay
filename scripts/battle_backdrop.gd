extends RefCounted
## Units in the rear ranks use the combatants' screen coordinates as anchors.
const Cast=preload("res://scripts/cast_motion.gd")
const Actors=preload("res://scripts/steppe_cast.gd")

func _plume(c:Node2D,at:Vector2,time:float,seed:int,strength:float)->void:
	for part in range(5):
		var t:=fposmod(time*1.07+seed*.53+part*.2,1.0)
		var p:Vector2=(at+Vector2(-32+56*t+19*sin(seed+part*2.4),-t*(24+part*7))).round()
		var color:=Color(.96,.73,.45,strength*.38*(1.0-t))
		c.draw_rect(Rect2(p-Vector2(23,3),Vector2(46,8)),color)
		c.draw_rect(Rect2(p-Vector2(12,7),Vector2(28,5)),color)
		c.draw_rect(Rect2(p-Vector2(6,10),Vector2(13,3)),color)
		c.draw_rect(Rect2(p+Vector2(25,-14),Vector2(6,3)),color)

func draw(c:Node2D,time:float,left:float,right:float,width:float,intensity:float)->void:
	if intensity<=0:return
	intensity=minf(1,intensity)
	for row in range(3):
		for side in range(2):
			var facing:=1.0 if side==0 else -1.0
			var lead:=left if side==0 else right
			for i in range(8):
				var key:=row*13+i+side*7
				var phase:=time*(1.09+.041*(key%4))+key*.61
				var x:=lead-facing*(65+row*13+i*(77+row*5)+180*(1-intensity))+sin(phase*3)*10
				if x< -125 or x>width+125:continue
				var foot:=Vector2(roundf(x),445+row*38+(key%3)*4)
				var tint:=Color(.72+row*.09,.75+row*.07,.82+row*.04,intensity*(.72+row*.12))
				if row==0:
					Cast.paint(c,"batyr-ride" if side==0 else "guard-ride",1 if sin(phase*3)>0 else 0,phase*5,foot,facing,.74,tint)
				elif row==1:
					Cast.paint(c,"infantry" if side else "adult",3 if sin(phase*4)>.0 else 1,phase*5,foot,facing,.72,tint)
				else:
					var beat:=fposmod(phase,1.6)
					var actor:int=2 if side==0 else 4
					Actors.pose(c,foot,facing,actor,"strike" if beat<.62 else "block" if beat<.9 else "walk",beat/.62,.76,time,{"cycle":phase,"tint":tint,"combo":key%3+1})
				_plume(c,foot,time,key,intensity)
	for n in range(2):
		_plume(c,Vector2(left-36 if n==0 else right+34,548),time,33+n,intensity)

func skirmish(c:Node2D,time:float,camera:float,width:float)->void:
	for i in range(5):
		var x:=fposmod(i*331.0-camera*.6+sin(time*.8+i)*36,width+300)-150
		var y:=468.0+(i%3)*18
		for side in range(2):
			var dir:=1.0 if side==0 else -1.0
			var phase:=time*(.87+.03*i)+i*.29+side*.53
			var step:=fposmod(phase,1.0)
			var foot:=Vector2(x-dir*(49+15*cos(TAU*step)),y)
			Cast.paint(c,"adult" if side==0 else "infantry",3 if step<.55 else 1,step*10,foot,dir,.72,Color(.82,.79,.76,.91))
			if step<.21:_plume(c,foot,time,i,.61)
		if sin(time*5+i*2.7)>.83:
			for j in range(4):
				var a:=Vector2(x,y-60)+Vector2.RIGHT.rotated(j*1.5+time)*10
				c.draw_rect(Rect2(a.round(),Vector2(4,3)),Color("ffdc89"))
