extends RefCounted
## One child design for every visible action in the first chapter.
## The short spear is part of attack frames; other actions use unarmed art.
const CELL := Vector2(362, 724)
const SHEETS := {
 "walk": preload("res://art/animation/cast/youth-v4-walk.png"),
 "run": preload("res://art/animation/cast/youth-v4-run.png"),
 "jump": preload("res://art/animation/cast/youth-v4-jump.png"),
 "attack": preload("res://art/animation/cast/youth-v5-attack-clean.png"),
 "guard": preload("res://art/animation/cast/youth-v4-attack.png"),
 "drink": preload("res://art/animation/cast/youth-v4-drink.png"),
}
const ANCHOR_X := {
 "walk": [187, 188, 175, 171, 164, 161],
 "run": [185, 175, 175, 173, 164, 171],
 "jump": [187, 169, 170, 171, 166, 149],
 "attack": [197, 156, 154, 162, 177, 185],
 "guard": [189, 154, 158, 169, 171, 160],
 "drink": [211, 207, 198, 190, 182, 173],
}
const SOLE_Y := {
 "walk": [576, 576, 576, 576, 576, 576],
 "run": [590, 590, 590, 590, 590, 590],
 "jump": [614, 579, 536, 495, 582, 614],
 "attack": [580, 580, 580, 580, 580, 580],
 "guard": [578, 578, 578, 578, 578, 578],
 "drink": [594, 594, 594, 594, 594, 594],
}
const SCALE := {"walk": 0.231, "run": 0.223, "jump": 0.237, "attack": 0.225, "guard": 0.229, "drink": 0.221}

static func paint(canvas: CanvasItem, clip: String, phase: float, foot: Vector2, facing: float, tint: Color = Color.WHITE) -> void:
 var frame := clampi(floori(phase), 0, 5)
 var art_clip := "attack" if clip == "super" else "guard" if clip == "idle" else clip
 if not SHEETS.has(art_clip): art_clip = "walk"
 var offset := (10.0 if clip == "super" else 4.0) if (clip == "attack" or clip == "super") and (frame == 3 or frame == 4) else 0.0
 var pivot := foot.round() + Vector2(signf(facing) * offset, 0)
 _draw_body(canvas, art_clip, frame, pivot, facing, tint)
 if clip == "super" and (frame == 3 or frame == 4):
  _draw_super_impact(canvas, pivot, facing, frame)

static func _draw_body(canvas: CanvasItem, clip: String, frame: int, foot: Vector2, facing: float, tint: Color) -> void:
 var scale: float = SCALE[clip]
 var source := Rect2(frame * CELL.x, 0, CELL.x, CELL.y)
 var destination := Rect2(-float(ANCHOR_X[clip][frame]), -float(SOLE_Y[clip][frame]), CELL.x, CELL.y)
 canvas.draw_set_transform(foot, 0.0, Vector2(signf(facing) * scale, scale))
 canvas.draw_texture_rect_region(SHEETS[clip], destination, source, tint)
 canvas.draw_set_transform(Vector2.ZERO)

static func _draw_super_impact(canvas: CanvasItem, foot: Vector2, facing: float, frame: int) -> void:
 var tip := Vector2(44.0 if frame == 3 else 41.0, -46.0)
 var strength := 1.0 if frame == 3 else 0.55
 canvas.draw_set_transform(foot, 0.0, Vector2(signf(facing), 1.0))
 var spark := tip + Vector2(5, 0)
 canvas.draw_colored_polygon(PackedVector2Array([spark + Vector2(-5, 0), spark + Vector2(0, -7), spark + Vector2(8, 0), spark + Vector2(0, 7)]), Color(1.0, 0.79, 0.31, 0.8 * strength))
 canvas.draw_line(spark + Vector2(0, -7), spark + Vector2(4, -13), Color(1.0, 0.94, 0.64, strength), 2.0, false)
 canvas.draw_line(spark + Vector2(0, 7), spark + Vector2(4, 13), Color(1.0, 0.94, 0.64, strength), 2.0, false)
 canvas.draw_rect(Rect2(spark + Vector2(0, -2), Vector2(5, 4)), Color(1.0, 0.98, 0.83, strength))
 canvas.draw_set_transform(Vector2.ZERO)

static func paint_drink(canvas: CanvasItem, phase: float, foot: Vector2, facing: float) -> void:
 paint(canvas, "drink", phase, foot, facing)

static func paint_fall(canvas: CanvasItem, phase: float, foot: Vector2, facing: float) -> void:
 var progress := clampf(phase / 5.0, 0.0, 1.0)
 var source := Rect2(0, 0, CELL.x, CELL.y)
 var destination := Rect2(-189, -578, CELL.x, CELL.y)
 canvas.draw_set_transform(foot.round(), signf(facing) * progress * PI * 0.5, Vector2(signf(facing) * SCALE["guard"], SCALE["guard"]))
 canvas.draw_texture_rect_region(SHEETS["guard"], destination, source)
 canvas.draw_set_transform(Vector2.ZERO)
