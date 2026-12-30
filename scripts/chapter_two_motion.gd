extends RefCounted

# Chapter II has its own late-teen Kabanbay in every mounted and on-foot pose.
# Each source strip uses equal cells; per-frame sole anchors keep motion steady.
const SHEETS := {
 "foot_walk": preload("res://art/animation/chapter2/foot_walk.png"),
 "foot_run": preload("res://art/animation/chapter2/foot_run.png"),
 "foot_jump": preload("res://art/animation/chapter2/foot_jump.png"),
 "foot_strike": preload("res://art/animation/chapter2/foot_strike.png"),
 "foot_fall": preload("res://art/animation/chapter2/foot_fall.png"),
 "foot_drink": preload("res://art/animation/chapter2/foot_drink.png"),
}
const FOOT_PRACTICAL_WALK := preload("res://art/animation/chapter2/foot_practical_walk.png")
const FOOT_PRACTICAL_RUN := preload("res://art/animation/chapter2/foot_practical_run.png")
const FOOT_PRACTICAL_JUMP := preload("res://art/animation/chapter2/foot_practical_jump.png")
const FOOT_PRACTICAL_STRIKE := preload("res://art/animation/chapter2/foot_practical_strike.png")
const FOOT_PRACTICAL_FALL := preload("res://art/animation/chapter2/foot_practical_fall.png")
const FOOT_PRACTICAL_DRINK := preload("res://art/animation/chapter2/foot_practical_drink.png")
const FOOT_BASELINE := {
 "foot_walk": [480,481,481,483,483,483],
 "foot_run": [479,478,479,481,481,481],
 "foot_jump": [476,476,428,428,464,483],
 "foot_strike": [483,483,483,483,483,483],
 "foot_fall": [479,479,479,438,428,429],
 "foot_drink": [487,487,487,487,487,487],
}
const FOOT_HEAD_CENTER := {
 "foot_walk": [296,252,214,301,250,213],
 "foot_run": [279,250,240,280,248,233],
 "foot_jump": [284,237,231,281,252,246],
 "foot_strike": [232,213,244,257,220,198],
 "foot_drink": [291,266,275,312,266,260],
}
const HORSE_STILL := preload("res://art/animation/chapter2/horse_still.png")
const HORSE_GALLOP := preload("res://art/animation/chapter2/horse_gallop.png")
const HORSE_REAR_A := preload("res://art/animation/chapter2/horse_rear_a.png")
const HORSE_REAR_B := preload("res://art/animation/chapter2/horse_rear_b.png")
const ENEMY_RIDER := preload("res://art/animation/chapter2/enemy_rider.png")
const RIG_RIDER := preload("res://art/animation/chapter2/rig/rider.png")
const RIG_RIDER_DRINK := preload("res://art/animation/chapter2/rig/rider_drink.png")
const RIG_RIDER_ATTACK := preload("res://art/animation/chapter2/rig/rider_attack.png")
const RIG_ARMORED_IDLE := preload("res://art/animation/chapter2/rig/rider_armored_idle.png")
const RIG_ARMORED_READY := preload("res://art/animation/chapter2/rig/rider_armored_ready.png")
const RIG_ARMORED_THRUST := preload("res://art/animation/chapter2/rig/rider_armored_thrust.png")
const RIG_PRACTICAL_IDLE := preload("res://art/animation/chapter2/rig/rider_practical_idle.png")
const RIG_PRACTICAL_PATROL := preload("res://art/animation/chapter2/rig/rider_practical_patrol.png")
const RIG_PRACTICAL_CALM := preload("res://art/animation/chapter2/rig/rider_practical_calm.png")
const RIG_PRACTICAL_ACCEL := preload("res://art/animation/chapter2/rig/rider_practical_accel.png")
const RIG_PRACTICAL_SPRINT := preload("res://art/animation/chapter2/rig/rider_practical_sprint.png")
const RIG_PRACTICAL_READY_V2 := preload("res://art/animation/chapter2/rig/rider_practical_ready_v2.png")
const RIG_PRACTICAL_THRUST_V2 := preload("res://art/animation/chapter2/rig/rider_practical_thrust_v2.png")
const RIG_PRACTICAL_WINDUP := preload("res://art/animation/chapter2/rig/rider_practical_windup.png")
const RIG_PRACTICAL_JAB := preload("res://art/animation/chapter2/rig/rider_practical_jab.png")
const RIG_PRACTICAL_READY := preload("res://art/animation/chapter2/rig/rider_practical_ready.png")
const RIG_PRACTICAL_THRUST := preload("res://art/animation/chapter2/rig/rider_practical_thrust.png")
const RIG_PRACTICAL_DRINK := preload("res://art/animation/chapter2/rig/rider_practical_drink.png")
const MOUNTED_ATLAS := {
 "ride_idle": preload("res://art/animation/chapter2/combined/ride_idle.png"),
 "ride_idle_grip": preload("res://art/animation/chapter2/combined/ride_idle_grip.png"),
 "ride_idle_tight": preload("res://art/animation/chapter2/combined/ride_idle_tight.png"),
 "ride_walk": preload("res://art/animation/chapter2/combined/ride_walk.png"),
 "ride_run_calm": preload("res://art/animation/chapter2/combined/ride_run_calm.png"),
 "ride_accel": preload("res://art/animation/chapter2/combined/ride_accel.png"),
 "ride_run": preload("res://art/animation/chapter2/combined/ride_run.png"),
 "ride_walk_tight": preload("res://art/animation/chapter2/combined/ride_walk_tight.png"),
 "ride_release": preload("res://art/animation/chapter2/combined/ride_release.png"),
 "ride_jump": preload("res://art/animation/chapter2/combined/ride_jump.png"),
 "ride_strike": preload("res://art/animation/chapter2/combined/ride_strike.png"),
 "ride_move_strike": preload("res://art/animation/chapter2/combined/ride_move_strike.png"),
 "ride_hurt": preload("res://art/animation/chapter2/combined/ride_hurt.png"),
 "ride_drink": preload("res://art/animation/chapter2/combined/ride_drink.png"),
 "ride_super": preload("res://art/animation/chapter2/combined/ride_super.png"),
 "ride_move_super": preload("res://art/animation/chapter2/combined/ride_move_super.png"),
 "ride_victory": preload("res://art/animation/chapter2/combined/ride_victory.png"),
}
const CAVALRY_SPEAR := preload("res://art/animation/chapter2/cavalry_spear.png")
const SIX_FRAMES := ["ride_idle", "ride_run", "ride_strike", "ride_move_strike", "ride_jump", "ride_drink", "foot_strike", "foot_fall", "foot_drink"]
const SCALE := {
 "ride_run": 0.50, "ride_idle": 0.49, "ride_strike": 0.49,
 "ride_move_strike": 0.62, "ride_jump": 0.54, "ride_drink": 0.49,
 "foot_walk": 0.75, "foot_run": 0.75, "foot_jump": 0.75,
 "foot_strike": 0.47, "foot_fall": 0.45, "foot_drink": 0.40,
}
const WIDTH_SCALE := {
 "ride_idle": 0.66, "ride_run": 0.60, "ride_strike": 0.66,
 "ride_move_strike": 0.62, "ride_jump": 0.62, "ride_drink": 0.66,
}
const HEIGHT := {
 "ride_run": 350, "ride_idle": 350, "ride_strike": 350,
 "ride_move_strike": 362, "ride_jump": 400, "ride_drink": 350,
 "foot_walk": 260, "foot_run": 260, "foot_jump": 300,
 "foot_strike": 362, "foot_fall": 362, "foot_drink": 450,
}
const BOTTOM := {
 "ride_run": [528,532,530,526,512,536],
 "ride_idle": [546,546,546,546,546,546],
 "ride_strike": [548,548,548,548,548,548],
 "ride_move_strike": [490,490,490,490,490,490],
 "ride_jump": [548,548,512,456,488,548],
 "ride_drink": [546,548,548,548,548,548],
 "foot_walk": [482,482,480,480,482,482,482,482,482,482,480,482],
 "foot_run": [482,482,482,474,482,482,482,482,472,482,482,482],
 "foot_jump": [470,470,470,470,454,418,392,436,464,470,470,470],
 "foot_strike": [538,538,538,538,538,538],
 "foot_fall": [542,542,542,540,542,542],
 "foot_drink": [586,586,586,586,586,586],
}
## World-space corrections align the horse's torso between separately drawn strips.
const MOUNT_OFFSET := {
 "ride_idle": [11.9],
 "ride_run": [14.5,16.3,14.5,15.1,14.5,13.9],
 "ride_strike": [12.5,15.8,16.5,17.1,17.1,16.5],
 "ride_move_strike": [15.7,17.6,25.0,25.0,23.2,19.5],
 "ride_jump": [14.5,14.5,14.5,14.5,14.5,14.5],
 "ride_drink": [11.9,11.9,11.9,11.9,11.9,11.9],
}

static func paint(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, tint: Color = Color.WHITE, super_attack: bool = false, gait_phase: float = -1.0) -> void:
 if clip.begins_with("ride_"):
  var atlas_clip:String="ride_move_super" if super_attack and clip=="ride_move_strike" else "ride_super" if super_attack and clip=="ride_strike" else clip
  _paint_combined(canvas,atlas_clip,phase,foot,facing,tint,gait_phase)
  return
 paint_source(canvas,clip,phase,foot,facing,tint,super_attack,gait_phase)

static func _paint_combined(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, tint: Color, gait_phase:float=-1.0) -> void:
 var frame:int=posmod(floori(phase),6)
 var moving_attack:bool=clip in ["ride_move_strike","ride_move_super"]
 var gait_frame:int=posmod(floori(gait_phase),6) if gait_phase>=0.0 else frame
 var source:=Rect2(gait_frame*320,frame*280,320,280) if moving_attack else Rect2((frame%3)*320,floori(float(frame)/3.0)*280,320,280)
 var target:=Rect2(-125,-220,320,280)
 canvas.draw_set_transform(foot.round(),0.0,Vector2(facing,1.0))
 canvas.draw_texture_rect_region(MOUNTED_ATLAS[clip],target,source,tint)
 canvas.draw_set_transform(Vector2.ZERO)

static func paint_source(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, tint: Color = Color.WHITE, super_attack: bool = false, gait_phase: float = -1.0) -> void:
 if clip.begins_with("ride_"):
  _paint_mounted(canvas,clip,phase,foot,facing,tint,super_attack,gait_phase)
  return
 if clip in ["foot_walk","foot_run","foot_jump","foot_strike","foot_fall","foot_drink"]:
  var sheet: Texture2D = FOOT_PRACTICAL_FALL if clip == "foot_fall" else FOOT_PRACTICAL_DRINK if clip == "foot_drink" else FOOT_PRACTICAL_STRIKE if clip == "foot_strike" else FOOT_PRACTICAL_JUMP if clip == "foot_jump" else FOOT_PRACTICAL_RUN if clip == "foot_run" else FOOT_PRACTICAL_WALK
  var frame := posmod(floori(phase),6)
  var source := Rect2((frame % 3) * 512,floori(frame / 3.0) * 512,512,512)
  var sole:float=FOOT_BASELINE[clip][frame]
  var head_x:float=float(FOOT_HEAD_CENTER.get(clip,[256,256,256,256,256,256])[frame])
  canvas.draw_set_transform(foot.round(),0.0,Vector2(facing * 0.36,0.36))
  canvas.draw_texture_rect_region(sheet,Rect2(-head_x,-sole,512,512),source,tint)
  canvas.draw_set_transform(Vector2.ZERO)
  return
 var frame_count: int = 6 if clip in SIX_FRAMES else 12
 var cell: int = 362 if frame_count == 6 else 181
 var frame: int = posmod(floori(phase * (1.0 if frame_count == 6 else 2.0)), frame_count)
 if clip == "ride_idle": frame = 0
 var height: int = HEIGHT[clip]
 var bottom: int = BOTTOM[clip][frame]
 var factor: float = SCALE[clip]
 var width_factor: float = WIDTH_SCALE.get(clip,factor)
 var source := Rect2(frame * cell, bottom - height, cell, height)
 var target := Rect2(-cell * 0.5, -height, cell, height)
 if clip in MOUNT_OFFSET:
  target.position.x += MOUNT_OFFSET[clip][mini(frame,MOUNT_OFFSET[clip].size()-1)] / width_factor
 if clip == "foot_fall" and frame == 2:
  # A detached paint speck near this frame's right edge is outside the pose.
  source.size.x = 190
  target.size.x = 190
 canvas.draw_set_transform(foot.round(), 0.0, Vector2(facing * width_factor, factor))
 canvas.draw_texture_rect_region(SHEETS[clip], target, source, tint)
 canvas.draw_set_transform(Vector2.ZERO)

static func paint_horse(canvas: CanvasItem, foot: Vector2, facing: float) -> void:
 _paint_horse_body(canvas,foot,facing,"ride_idle",0.0)
 canvas.draw_set_transform(Vector2.ZERO)

static func paint_victory_rear(canvas: CanvasItem, foot: Vector2, facing: float, age: float) -> void:
 _paint_combined(canvas,"ride_victory",age*7.0,foot,facing,Color.WHITE)

static func paint_victory_rear_source(canvas: CanvasItem, foot: Vector2, facing: float, age: float) -> void:
 var horse: Texture2D = HORSE_REAR_A if floori(age * 7.0) % 2 == 0 else HORSE_REAR_B
 canvas.draw_set_transform(foot.round() + Vector2(-179.0 * facing,-269.0),0.0,Vector2(facing * 0.28,0.28))
 canvas.draw_texture(horse,Vector2.ZERO)
 canvas.draw_set_transform(Vector2.ZERO)
 _paint_hero_reins(canvas,foot,facing,0.0,true)
 canvas.draw_set_transform(foot.round() + Vector2(-67.0 * facing,-201.0),0.0,Vector2(facing * 0.11,0.09))
 canvas.draw_texture(RIG_PRACTICAL_CALM,Vector2.ZERO)
 canvas.draw_set_transform(Vector2.ZERO)

static func paint_enemy(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, bow: bool, striking: bool, tint: Color = Color.WHITE) -> void:
 _paint_horse_body(canvas,foot,facing,clip,phase,Color(0.55,0.59,0.69))
 var bob: float = sin(phase * TAU / 3.0) * 1.5 if clip == "ride_run" or clip == "ride_move_strike" else 0.0
 canvas.draw_set_transform(foot.round() + Vector2(-54.0 * facing,-193.0 + bob),0.0,Vector2(facing * 0.09,0.09))
 canvas.draw_texture(ENEMY_RIDER,Vector2.ZERO,tint)
 canvas.draw_set_transform(Vector2.ZERO)
 var hand := foot + Vector2(13.0 * facing,-115.0 + bob)
 if bow:
  var bow_center := hand + Vector2(21.0 * facing,0)
  var previous := bow_center + Vector2(cos(-1.35) * 20.0 * facing,sin(-1.35) * 20.0)
  for index in range(1,15):
   var angle := lerpf(-1.35,1.35,float(index)/14.0)
   var point := bow_center + Vector2(cos(angle) * 20.0 * facing,sin(angle) * 20.0)
   canvas.draw_line(previous,point,Color("8f5d38"),3.0,true)
   previous = point
  canvas.draw_line(bow_center+Vector2(4.0 * facing,-19.0),bow_center+Vector2(4.0 * facing,19.0),Color("e3d0a0"),1.5,true)
 elif striking:
  _paint_spear(canvas,foot,facing,phase,bob,false,-120.0)

# One anatomically complete horse is drawn per frame. The mounted poses share
# the same rider and anchor, while the horse moves only when the hero moves.
static func _paint_mounted(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, tint: Color, super_attack: bool, gait_phase: float) -> void:
 var horse_clip:String="ride_run" if clip in ["ride_run_calm","ride_accel","ride_run","ride_move_strike"] else "ride_walk" if clip in ["ride_walk","ride_release","ride_walk_tight"] else clip
 var gait:float=gait_phase if gait_phase>=0.0 and clip=="ride_move_strike" else phase
 _paint_horse_body(canvas,foot,facing,horse_clip,gait)
 var gait_frame:int=posmod(floori(gait),6)
 var bob:float=float([0,-1,-2,-1,0,1][gait_frame]) if horse_clip=="ride_run" else float([0,0,-1,0,0,1][gait_frame]) if horse_clip=="ride_walk" else 0.0
 var striking: bool = clip == "ride_strike" or clip == "ride_move_strike"
 var strike_frame:int=clampi(floori(phase),0,5)
 var thrusting: bool = striking and strike_frame in [3,4]
 var tight:bool=clip in ["ride_run","ride_walk_tight","ride_idle_tight","ride_accel","ride_release","ride_idle_grip"]
 if clip != "ride_drink":
  _paint_hero_reins(canvas,foot,facing,bob,false,"attack" if striking and strike_frame>0 else "tight" if tight else "calm")
 if striking and strike_frame>0:
  _paint_mounted_jab_spear(canvas,foot,facing,bob,strike_frame,super_attack)
 var recoil:float=-5.0 if clip=="ride_hurt" else 0.0
 canvas.draw_set_transform(foot.round() + Vector2((-57.0+recoil) * facing,-190.0 + bob),0.0,Vector2(facing * 0.11,0.09))
 var rider:Texture2D=RIG_PRACTICAL_JAB if thrusting else RIG_PRACTICAL_WINDUP if striking and strike_frame>0 else RIG_PRACTICAL_THRUST if clip=="ride_drink" else RIG_PRACTICAL_SPRINT if clip in ["ride_run","ride_walk_tight","ride_idle_tight"] else RIG_PRACTICAL_ACCEL if clip in ["ride_accel","ride_release","ride_idle_grip"] else RIG_PRACTICAL_CALM
 canvas.draw_texture(rider,Vector2.ZERO,tint)
 canvas.draw_set_transform(Vector2.ZERO)

static func _paint_mounted_jab_spear(canvas: CanvasItem, foot: Vector2, facing: float, bob: float, frame: int, super_attack: bool) -> void:
 # The single straight shaft is painted behind the fist, then both are baked
 # into one frame. Its extension follows the arm, not the horse's gait.
 var impact:bool=frame in [3,4]
 var grip:=Vector2(35.0 if impact else -10.0,-139.0 if impact else -135.0)
 grip.y+=bob
 var butt:=grip+Vector2(-32.0,2.0)
 var ferrule:=grip+Vector2(105.0,-5.0 if impact else -3.0)
 var point:=ferrule+Vector2(17.0,-1.0)
 canvas.draw_set_transform(foot.round(),0.0,Vector2(facing,1.0))
 canvas.draw_line(butt,ferrule,Color("35271e"),6.0,false)
 canvas.draw_line(butt+Vector2(2,-1),ferrule-Vector2(2,-1),Color("805637"),3.0,false)
 canvas.draw_line(ferrule-Vector2(5,-2),ferrule+Vector2(2,0),Color("c1a15e"),4.0,false)
 canvas.draw_colored_polygon(PackedVector2Array([ferrule+Vector2(-1,-5),point,ferrule+Vector2(-1,5),ferrule+Vector2(3,0)]),Color("2e3436"))
 canvas.draw_colored_polygon(PackedVector2Array([ferrule+Vector2(0,-3),point-Vector2(3,0),ferrule+Vector2(3,0)]),Color("d6e2de"))
 if impact:
  var trail:Color=Color("f4cf74",0.86) if super_attack else Color("c8e5df",0.72)
  canvas.draw_line(point+Vector2(-67,-12),point+Vector2(-16,-12),trail,2.0,false)
  canvas.draw_line(point+Vector2(-57,10),point+Vector2(-11,10),trail,1.5,false)
  if super_attack:
   canvas.draw_line(point+Vector2(-39,-18),point+Vector2(3,-18),Color("ffe9a8",0.75),1.5,false)
   canvas.draw_line(point+Vector2(3,-9),point+Vector2(9,-14),trail,2.0,false)
   canvas.draw_line(point+Vector2(4,8),point+Vector2(10,13),trail,2.0,false)
 canvas.draw_set_transform(Vector2.ZERO)

static func _paint_hero_reins(canvas: CanvasItem, foot: Vector2, facing: float, bob: float, rearing: bool = false, grip: String = "calm") -> void:
 # Extend the leather already passing through the clenched fist to the actual
 # metal bit on the horse. The rider sprite covers the grip itself.
 var end_x:float=34.0 if grip=="attack" else 53.0
 var end_y:float=-106.0 if grip=="attack" else -114.0 if grip=="tight" else -108.0
 var hand := foot + Vector2(end_x*facing,end_y+bob)
 var bridle := foot + Vector2((46.0 if rearing else 78.0) * facing,(-184.0 if rearing else -115.0))
 var bend := hand.lerp(bridle,0.52) + Vector2(0,2.0 if grip=="tight" else 5.0)
 var leather := Color("65432c")
 canvas.draw_line(hand,bend,leather,2.2,true)
 canvas.draw_line(bend,bridle,leather,2.2,true)

static func _paint_hero_spear(canvas: CanvasItem, foot: Vector2, facing: float, thrusting: bool, bob: float, super_attack: bool) -> void:
 # The spear follows the two gripping hands: ready, short thrust, recover.
 # Keep its base behind both fists so the shaft never appears detached.
 var hand := foot + Vector2((39.0 if thrusting else 20.0) * facing,-140.0 + bob)
 var angle: float = -0.10 * facing
 canvas.draw_set_transform(hand,angle,Vector2(0.05 * facing,0.05))
 canvas.draw_texture(CAVALRY_SPEAR,Vector2(-600.0,-365.0))
 canvas.draw_set_transform(Vector2.ZERO)
 if super_attack and thrusting:
  var tip := hand + Vector2(71.0 * facing * cos(angle),71.0 * sin(angle))
  var glow := Color("ffd36e",0.85)
  canvas.draw_arc(tip,12.0,-0.7,0.7,9,glow,3.0,true)
  canvas.draw_line(tip + Vector2(3.0 * facing,-11.0),tip + Vector2(6.0 * facing,-19.0),glow,2.0,true)
  canvas.draw_line(tip + Vector2(4.0 * facing,10.0),tip + Vector2(7.0 * facing,18.0),glow,2.0,true)

static func _paint_spear(canvas: CanvasItem, foot: Vector2, facing: float, phase: float, bob: float, super_attack: bool, hand_height: float = -143.0) -> void:
 var reach: float = sin(clampf(phase / 5.0,0.0,1.0) * PI)
 var hand := foot + Vector2((6.0 + reach * 14.0) * facing,hand_height + bob)
 var angle: float = (-0.28 + 0.08 * reach) * facing
 canvas.draw_set_transform(hand,angle,Vector2(0.055 * facing,0.055))
 canvas.draw_texture(CAVALRY_SPEAR,Vector2(-600.0,-365.0))
 canvas.draw_set_transform(Vector2.ZERO)
 if super_attack and reach > 0.45:
  var flash := hand + Vector2(78.0 * facing * cos(angle),78.0 * facing * sin(angle))
  var glow := Color("ffd36e",0.85 * reach)
  canvas.draw_arc(flash,12.0,-0.7,0.7,9,glow,3.0,true)
  canvas.draw_line(flash + Vector2(3.0 * facing,-11.0),flash + Vector2(6.0 * facing,-19.0),glow,2.0,true)
  canvas.draw_line(flash + Vector2(4.0 * facing,10.0),flash + Vector2(7.0 * facing,18.0),glow,2.0,true)

static func _paint_horse_body(canvas: CanvasItem, foot: Vector2, facing: float, clip: String, phase: float, coat_tint: Color = Color.WHITE) -> void:
 if clip in ["ride_walk","ride_run","ride_move_strike","ride_jump"]:
  var frame: int = posmod(floori(phase),6)
  if clip == "ride_walk":
   frame=[4,5,0,5,4,5][frame]
  if clip == "ride_jump":
   frame = clampi(floori(phase),0,5)
  var source := Rect2((frame % 3) * 512,floori(frame / 3.0) * 512,512,512)
  var target := Rect2(-115.0,-190.0,230.0,230.0)
  canvas.draw_set_transform(foot.round(),0.0,Vector2(facing,1.0))
  canvas.draw_texture_rect_region(HORSE_GALLOP,target,source,coat_tint)
 else:
  canvas.draw_set_transform(foot.round() + Vector2(-179.0 * facing,-269.0),0.0,Vector2(facing * 0.28,0.28))
  canvas.draw_texture(HORSE_STILL,Vector2.ZERO,coat_tint)
 canvas.draw_set_transform(Vector2.ZERO)
