extends Node2D
## Chapter I. The actor pages have twelve exposures per motion. Every layer
## snaps to whole screen pixels. The camera and AI keep floating point positions.
const DIR:="res://art/zaisan/"
const DETAIL:=preload("res://art/zaisan/details.png")
const BAY:=preload("res://art/zaisan/bay.png")
const HOG:=preload("res://art/zaisan/piglet.png")
const KING:=preload("res://art/zaisan/tusker.png")
var game
var land:Node2D
var terrain:TileMapLayer
var sky:Parallax2D
var cloud:Parallax2D
var meadow:Parallax2D
var distance:Parallax2D
var cave:Node2D
var cave_jar:Sprite2D
var hero:Sprite2D
var shade:Sprite2D
var shield:Sprite2D
var boss:Sprite2D
var alert:Sprite2D
var ball:Sprite2D
var dust:Array[Sprite2D]=[]
var marks:Array[Sprite2D]=[]
var track_icons:Array[Sprite2D]=[]
var jars:Array[Sprite2D]=[]
var herd:Array[Sprite2D]=[]
var distant:Array[Sprite2D]=[]
var villagers:Array[Sprite2D]=[]
var horses:Array[Sprite2D]=[]
var small:Array[Sprite2D]=[]
var warnings:Array[Sprite2D]=[]
var yurts:Array[Sprite2D]=[]
var stones:Array[Sprite2D]=[]
var broken:Array[Sprite2D]=[]
var tracks:Node2D
var hole:Sprite2D
var fire:Sprite2D

func node(label:String,parent:Node)->Node2D:
	var n:=Node2D.new()
	n.name=label
	parent.add_child(n)
	return n

func sprite(parent:Node,tex:Texture2D,x:float,y:float,z:int,k:=2.0,cols:=1,rows:=1)->Sprite2D:
	var s:=Sprite2D.new()
	s.texture=tex
	s.hframes=cols
	s.vframes=rows
	s.centered=true
	s.offset.y=-tex.get_height()*.5/rows
	s.position=Vector2(x,y).round()
	s.scale=Vector2.ONE*k
	s.z_as_relative=false
	s.z_index=z
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(s)
	return s

func item(parent:Node,id:int,x:float,y:float,z:int,k:=2.0)->Sprite2D:
	var s:=sprite(parent,DETAIL,x,y,z,k,12,2)
	s.frame=id
	return s

func actor(parent:Node,id:int,x:float,y:float,k:=2.0)->Sprite2D:
	return sprite(parent,load(DIR+"person"+str(id)+".png"),x,y,1,k,12,15 if id==0 else 7)

func frame(s:Sprite2D,row:int,u:float,dir:float,loop:=true)->void:
	var idx:=posmod(floori(u*12),12) if loop else clampi(floori(u*12),0,11)
	s.frame=row*12+idx
	s.flip_h=dir<0

func layer(label:String,z:int)->Parallax2D:
	var p:=Parallax2D.new()
	p.ignore_camera_scroll=true
	p.name=label
	p.z_as_relative=false
	p.z_index=z
	p.repeat_size=Vector2(3200,0)
	p.repeat_times=2
	add_child(p)
	return p

func backdrop()->void:
	# Extra sky above the initial view keeps the triumph camera inside the art.
	var air:=sprite(self,preload("res://art/zaisan/shore.png"),640,0,-10)
	air.region_enabled=true
	air.region_rect=Rect2(368,4,64,8)
	air.offset.y=-4
	air.scale=Vector2(21,12)
	sky=layer("Mountains",-9)
	cloud=layer("Clouds",-8)
	meadow=layer("FeatherGrass",-7)
	distance=layer("DistantHerd",-6)
	for i in 2:
		var x:=800+i*1600
		sprite(sky,preload("res://art/zaisan/shore.png"),x,560,-9).flip_h=i==1
		sprite(meadow,preload("res://art/zaisan/meadow.png"),x,561,-7).flip_h=i==1
		sprite(cloud,preload("res://art/zaisan/cloud.png"),x+58,134,-8,1.0).flip_h=i==0
	for i in 14:
		var pos:=i*225+227
		var s:=sprite(distance,BAY,pos,489+(i%3)*9,-6,.80,12,7)
		distant.append(s)

func ground()->void:
	terrain=TileMapLayer.new()
	terrain.name="AulGround"
	terrain.z_as_relative=false
	terrain.z_index=-2
	terrain.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	terrain.position=Vector2(0,550)
	terrain.scale=Vector2(2,2)
	var set_tiles:=TileSet.new()
	set_tiles.tile_size=Vector2i(32,32)
	var a:=TileSetAtlasSource.new()
	a.texture=preload("res://art/zaisan/trail.png")
	a.texture_region_size=Vector2i(32,32)
	for j in 3:
		for i in 8:a.create_tile(Vector2i(i,j))
	set_tiles.add_source(a,0)
	terrain.tile_set=set_tiles
	for i in range(-2,ceili(game.WORLD_END/64.0)+2):
		for row in 7:
			terrain.set_cell(Vector2i(i,row),0,Vector2i(posmod(i*7+i/3+row*5,8),mini(row,2)))
	land.add_child(terrain)

func scenery()->void:
	for x in [313,1725]:
		var tent:=sprite(land,preload("res://art/zaisan/red.png") if x==313 else preload("res://art/zaisan/jade.png"),x,550,-1)
		tent.name="Yurt"+str(x)
		yurts.append(tent)
	item(land,22,677,550,-1,2.0)
	fire=item(land,23,1307,550,-1,1.45)
	for x in [926,3265,3870,4690,5970,6600,7950,9170,9605,11600,13170,13720,14562]:
		sprite(land,preload("res://art/zaisan/willow.png"),x,550,-2,2.0 if x!=926 else 1.6)
	for x in [26,730,1025,1352,1996]:
		item(land,x%12,x,550,-1,1.45)
	for i in range(61,game.WORLD_END-70,117):
		if i<2060 or (i>2240 and i<3140):continue
		item(land,(i/13)%12,i+(i%43),550,-1,1.0+(i%5)*.25)
	for x in [2125,3520,4140,5755,6260,7040,8020,9380,10070,11240,12740,13310,14180,14830]:
		stones.append(sprite(land,preload("res://art/zaisan/rock.png"),x,550,-1,1.5+x%3*.5))
	for x in [3540,6920,8110,9570,9980,11260,13270,14240]:
		sprite(land,preload("res://art/zaisan/reeds.png"),x+82,550,-1,1.4)
	for door in game.stage.doors:
		if door.kind=="secret":
			for n in range(-3,4):
				var s:=item(land,18,door.at.x+n*19,554,0,1.6)
				s.modulate=Color("856048")
	tracks=node("Tracks",land)
	for x in game.herd_tracks:
		for j in range(-2,3):
			item(tracks,18,x+j*22,553+j%2*2,0,1.25)
		track_icons.append(item(tracks,20,x,526,0,1.5))
	for at in game.route_supplies:
		jars.append(sprite(land,preload("res://art/zaisan/kumys.png"),at.x,550,0,.84))
	shield=item(land,12,game.SHIELD_X,550,0)
	shield.name="TrainingShield"
	for i in 6:broken.append(item(land,21,game.SHIELD_X,540,0,.8))
	hole=item(land,15,0,556,0,3.0)

func build(owner_game)->void:
	game=owner_game
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop()
	land=node("Trail",self)
	ground()
	scenery()
	for i in 5:
		var id:int=[1,4,5,3,2][i]
		var person:=actor(land,id,0,550,[2.1,1.2,1.25,2.0,2.0][i])
		person.name=["Elder","Boy","Girl","Herder","Guest"][i]
		villagers.append(person)
	ball=item(land,16,0,0,1,1.55)
	for i in 2:
		var mount:=sprite(land,BAY,2435+350*i,550,0,2,12,7)
		mount.name="Pasture"+str(i)
		if i:mount.modulate=Color("e4bba2")
		horses.append(mount)
	for i in 3:
		herd.append(sprite(land,BAY,0,550,0,2,12,7))
		small.append(sprite(land,HOG,0,550,1,2,12,7))
		warnings.append(item(land,17,0,550,2))
	boss=sprite(land,KING,0,550,1,2,12,7)
	alert=item(land,17,0,550,2)
	cave=node("Gallery",self)
	sprite(cave,preload("res://art/zaisan/gallery.png"),1620,766,-2)
	cave_jar=sprite(cave,preload("res://art/zaisan/kumys.png"),2950,570,0,1.0)
	for i in 44:dust.append(item(land,19,0,0,2,1.0))
	for i in 46:marks.append(item(land,18,0,550,0,1.0))
	shade=item(self,15,0,0,0,1.5)
	hero=actor(self,0,0,550)
	hero.name="Erasyl"
	game.gear.attach(hero)

func village(t:float)->void:
	# Bounded lanes leave both doorways and the shield range completely clear.
	for i in [0,3,4]:
		var phase:=fposmod(t+[0.0,0,0,3.4,3.4][i],15.0)
		var walk:=smoothstep(1,5,phase)-smoothstep(9,13,phase)
		var s:=villagers[i]
		var x0:float=[560,0,0,1066,1250][i]
		var x1:float=[616,0,0,1126,1190][i]
		s.position.x=roundf(lerpf(x0,x1,walk))
		var direction:=signf(x1-x0)*(1 if phase<8.7 or phase>14.5 else -1)
		var moving:bool=(phase>1 and phase<5) or (phase>9 and phase<13)
		if absf(phase-8.7)<.29 or absf(phase-14.5)<.29:
			frame(s,6,(phase-(8.41 if phase<10 else 14.21))/.58,direction,false)
		elif moving:frame(s,1,walk*1.2*(1 if phase<5 else -1),direction)
		else:frame(s,3 if phase>5 and phase<8.4 else 0,t*.65+i*.17,direction)
	var pass_id:=floori(t/3.0)
	var u:=fposmod(t,3.0)
	var flight:=clampf((u-.84)/1.28,0,1)
	for i in 2:
		var kid:=villagers[i+1]
		var shift:=lerpf(sin((pass_id-1)*1.9+i),sin(pass_id*1.9+i),smoothstep(.03,.58,u))
		kid.position.x=roundf((785 if i==0 else 987)+shift*19)
		var thrower:=pass_id%2==i
		var action:=2 if u<.58 else 4 if thrower and u<1.14 else 5 if not thrower and u>1.84 and u<2.46 else 0
		var pose:float=(u-.52)/.34 if action==4 else (u-2.08)/.38 if action==5 else t*(2 if action==2 else .7)
		frame(kid,action,pose,1 if i==0 else -1,action<3)
	var p:=flight if pass_id%2==0 else 1.0-flight
	ball.position=Vector2(lerpf(villagers[1].position.x+19,villagers[2].position.x-19,p),513-4*77*flight*(1-flight)-9*sin(PI*flight)).round()
	fire.scale.y=1.4+roundf(sin(t*12)*2)*.05
	for i in horses.size():
		var s:=horses[i]
		var time:=fposmod(t+4.5*i,18.0)
		var dx:=smoothstep(4,8,time)-smoothstep(13,17,time)
		s.position.x=roundf(2406+356*i+131*dx)
		var away:=minf(absf(time-12.35),absf(time-17.16))
		s.scale.x=roundf(32*(1.0-.36*(1.0-smoothstep(0,.23,away))))/16
		var dir:=1.0 if time<12.35 or time>17.16 else -1.0
		var walking:=time>4 and time<8 or time>13 and time<17
		var grazing:=time<3.2 or time>8.75 and time<11.35
		if time>=3.2 and time<4:frame(s,2,(4-time)/.8,dir,false)
		elif time>=8 and time<8.75:frame(s,2,(time-8)/.75,dir,false)
		elif time>=11.35 and time<12.1:frame(s,2,(12.1-time)/.75,1,false)
		elif time>=17.25:frame(s,2,(time-17.25)/.75,1,false)
		else:frame(s,1 if walking else 6 if grazing else 0,dx*1.55*dir if walking else t*.78+i,dir)

func wildlife(t:float)->void:
	for i in distant.size():
		var s:=distant[i]
		var step:=fposmod(t+i*.75,13.0)
		var cycle:=floori((t+i*.75)/13.0)
		var walk:=smoothstep(0,6,step)
		s.position.x=posmod(roundi(130+(i/5)*1050+(i%5)*132+(cycle+walk)*81),3200)
		# No parallax horses behind the aul, the pasture or the boss arena.
		var screen_x:=fposmod(s.position.x-roundf(game.camera_x*.32),3200)
		var place:float=game.camera_x+screen_x
		s.visible=place>3400 and place<14500
		if step>=6 and step<6.8:frame(s,2,(step-6)/.8,1,false)
		elif step>12.2:frame(s,2,(13-step)/.8,1,false)
		else:frame(s,1 if step<6 else 6,walk*2.2 if step<6 else t*.7+i,1)
	for i in herd.size():
		var s:=herd[i]
		var since:float=game.horse_event-game.herd_contact_at-i*.21 if game.horse_fled else -1.0
		var d:float=game._herd_distance(since)
		s.visible=not (game.horse_fled and game.herd_contact_at<0)
		s.position.x=roundf(game._herd_start()+game.HERD_OFFSETS[i]+d)
		frame(s,3 if since>=0 else 6 if i!=1 else 0,d/168 if since>=0 else t*.54+i*.3,1)

func boars(t:float)->void:
	for i in small.size():
		var s:=small[i]
		var hint:=warnings[i]
		hint.hide()
		s.hide()
		if i>=game.guards.size():continue
		var g:Dictionary=game.guards[i]
		if g.down>1 or g.state=="left":continue
		s.show()
		s.position=Vector2(roundf(g.x),roundf(g.floor))
		hint.visible=g.state=="aim" and g.hp>0
		hint.position=s.position-Vector2(0,81+roundf(sin(t*13)*3))
		if g.hp<=0:frame(s,5,g.down/.47,g.facing,false)
		elif g.hit>0:frame(s,4,1-g.hit/.20,g.facing,false)
		elif g.state=="aim":frame(s,2,1-g.timer/.53,g.facing,false)
		elif g.state=="strike":frame(s,3,g.stride,g.facing)
		else:frame(s,1 if g.moving else 0,g.stride if g.moving else t*.7,g.facing)
	boss.visible=game.phase==game.Phase.FIGHT or game.horse_event>=0 or game.victory_timer>=0
	boss.position=game.boar.round()
	alert.visible=boss.visible and game.boar_state=="windup" and game.boar_hp>0
	alert.position=boss.position-Vector2(0,157+roundf(3*sin(t*15)))
	if not boss.visible:return
	var dir:float=game.boar_facing
	if game.boar_hp<=0:frame(boss,5,game.victory_timer/.68,dir,false)
	elif game.hit_flash>0:frame(boss,4,1-game.hit_flash/.16,dir,false)
	elif game.boar_state=="windup":frame(boss,2,1-game.boar_timer/(.72 if game.boar_hp<=7 else .94),dir,false)
	elif game.boar_state=="charge":frame(boss,3,game.boar_stride/6,dir)
	elif game.boar_state=="approach" and game.countdown<=0:frame(boss,1,game.boar_stride/6,dir)
	else:frame(boss,0,t*.8,dir)

func animate_hero(t:float,room:bool)->void:
	var e=game.exploration
	var foot:Vector2=Vector2(e.room_x-e.room_camera_x,e.room_y) if room else game.hero-Vector2(game.camera_x,0)
	hero.position=foot.round()
	var ground:bool=e.room_grounded if room else game.grounded
	shade.position=Vector2(foot.x,e.ROOM_FLOOR if room else 550).round()
	shade.visible=not e.collapsing
	var dir:float=game.facing
	var win:float=game.victory_timer
	if win>=0:
		if win<game.TOUCHDOWN:frame(hero,8,win/game.TOUCHDOWN,dir,false)
		elif win<game.LOCK:
			var gaze:=clampf((win-game.TOUCHDOWN)/(game.LOCK-game.TOUCHDOWN),0,1)
			frame(hero,9,.36*smoothstep(0,.115,gaze)+.38*gaze+.26*smoothstep(.91,1,gaze),dir,false)
		elif win<game.EXIT:frame(hero,10,(win-game.LOCK)/(game.EXIT-game.LOCK),dir,false)
		else:frame(hero,2,game.run_clock,dir)
	elif game.hp<=0:frame(hero,12,(t-game.wound_time)/.46,dir,false)
	elif game.drink_time>0:frame(hero,11,1-game.drink_time/.85,dir,false)
	elif game.attack_timer>0:frame(hero,6 if game.empowered else 3+maxi(1,game.combo_step),1-game.attack_timer/.30,dir,false)
	elif t-game.wound_time<.28:frame(hero,7,(t-game.wound_time)/.28,dir,false)
	elif not ground or e.collapsing:
		var vel:float=e.room_vy if room else game.vertical_speed
		var power:float=game.CAVE_JUMP if room else game.jump_velocity
		frame(hero,13 if game.air_kick else 3,.5+.5*vel/power,dir,false)
	elif game.stride_moving:frame(hero,2 if game.stride_sprinting else 1,game.run_clock,dir)
	elif game.landing_timer>0:frame(hero,14,1-game.landing_timer/.12,dir,false)
	else:frame(hero,0,t*.58,dir)

func cues(t:float)->void:
	shield.visible=game.dummy_hp>0
	shield.frame=12+clampi(3-game.dummy_hp,0,2)
	var age:float=t-game.shield_time
	shield.position.x=game.SHIELD_X+(roundf(sin(age*55)*4) if age<.2 else 0.0)
	for i in broken.size():
		broken[i].visible=game.dummy_hp==0 and age<.6
		if broken[i].visible:broken[i].position=Vector2(game.SHIELD_X+(i-2.5)*64*age,minf(550,489-130*age+440*age*age)).round()
	for i in jars.size():jars[i].visible=not game.collected_supplies.has(i)
	tracks.visible=game.training_stage>=6
	for i in track_icons.size():
		track_icons[i].visible=not game.found_tracks.has(i)
		track_icons[i].position.y=523+roundf(3*sin(t*3))
	for i in dust.size():
		dust[i].visible=i<game.particles.size()
		if dust[i].visible:
			dust[i].position=game.particles[i].p.round()
			dust[i].modulate=game.particles[i].color
	for i in marks.size():
		var idx:int=game.ground_marks.size()-1-i
		marks[i].visible=idx>=0 and t-game.ground_marks[idx].at<12
		if marks[i].visible:
			var m:Dictionary=game.ground_marks[idx]
			marks[i].position=Vector2(m.x,m.y+m.side*2)
	hole.visible=game.exploration.collapsing
	if hole.visible:
		hole.position.x=game.exploration.collapse_x
		hole.scale=Vector2(4,9)*smoothstep(.0,.23,game.exploration.collapse_time)

func sync()->void:
	var t:float=game.clock
	var x:float=roundf(game.camera_x)
	var e=game.exploration
	cave.visible=e.inside
	land.visible=not e.inside
	land.position.x=-x
	game.aul_layer.position.x=-x
	game.aul_layer.visible=land.visible
	if e.inside:
		cave.position.x=-roundf(e.room_camera_x)
		cave_jar.visible=e.drink
	else:
		sky.scroll_offset=Vector2(-roundf(x*.058),0)
		cloud.scroll_offset=Vector2(roundf(t*6-x*.12),0)
		meadow.scroll_offset=Vector2(-roundf(x*.24),0)
		distance.scroll_offset=Vector2(-roundf(x*.32),0)
		distance.visible=x>2080 and x<14500
		village(t)
		wildlife(t)
		boars(t)
		cues(t)
	animate_hero(t,e.inside)
	game.gear.sync(hero)
	hero.visible=game.phase not in [game.Phase.TITLE,game.Phase.INTRO,game.Phase.OUTRO,game.Phase.ENCOUNTER]
	shade.visible=shade.visible and hero.visible

