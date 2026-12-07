@tool
extends RefCounted

enum Outfit { RUNNER, FLOOR_GUARD, SECURITY }
enum Stance { IDLE, KNIFE, PISTOL, LONG_GUN }

const PIXEL_SIZE := 46.0 / 28.0
const DISPLAY_SCALE := 1.17
const TORSO_CENTER := Vector2(0, 2.8)

const OUTLINE := Color("#261d31")
const JACKET := Color("#65948b")
const JACKET_SHADOW := Color("#456971")
const PALM := Color("#d59d7b")

static var body_palettes: Array[PackedColorArray] = [
	PackedColorArray([JACKET_SHADOW, JACKET, Color("#9ed0af"), Color("#f1ddb0"), Color("#b78052")]),
	PackedColorArray([Color("#73515c"), Color("#a77872"), Color("#d0a181"), Color("#f0cf97"), Color("#b55a58")]),
	PackedColorArray([Color("#323a56"), Color("#465775"), Color("#6e8294"), Color("#d7bb84"), Color("#e48169")]),
]
static var hair_palettes: Array[PackedColorArray] = [
	PackedColorArray([Color("#36262e"), Color("#63413c"), Color("#8f5947"), Color("#f0bd8f"), Color("#b77b67")]),
	PackedColorArray([Color("#4a344b"), Color("#7a4e58"), Color("#ad7067"), Color("#eab185"), Color("#ae6e65")]),
	PackedColorArray([Color("#2a2c42"), Color("#424866"), Color("#738093"), Color("#deb193"), Color("#a87570")]),
]

static var cached: Dictionary = {}

static func make_poses(outfit: Outfit, stance: Stance = Stance.IDLE) -> Array[ImageTexture]:
	var key := int(outfit) * Stance.size() + int(stance)
	if cached.has(key):
		return cached[key]
	var frames: Array[ImageTexture] = []
	var directions := 16 if outfit == Outfit.RUNNER or stance != Stance.IDLE else 8
	for slot in directions:
		var forward := Vector2.from_angle(slot * TAU / directions)
		frames.append(_draw_character(outfit, forward, stance))
	cached[key] = frames
	return frames

static func snap_direction(aim: Vector2) -> Vector2:
	return Vector2.from_angle(snappedf(aim.angle(), TAU / 16.0))

static func weapon_offset(forward: Vector2) -> Vector2:
	var upward := clampf((-forward.y - 0.67) / 0.33, 0.0, 1.0)
	return Vector2(2.7 * upward, 1.8 * (1.0 - upward))

static func weapon_grip(stance: Stance) -> Vector2:
	return Vector2(13.4, 0.3) if stance == Stance.KNIFE else Vector2(14.4, 2.3)

static func _draw_character(outfit: Outfit, forward: Vector2, stance: Stance) -> ImageTexture:
	var surface := Image.create_empty(28, 28, false, Image.FORMAT_RGBA8)
	var colors := body_palettes[outfit]
	var skin := hair_palettes[outfit]
	var across := forward.orthogonal()
	var axis := forward.angle()
	var chest_center := TORSO_CENTER * PIXEL_SIZE
	var shoulder_center := chest_center + forward * 1.25
	var near_shoulder := shoulder_center + across * 7.4
	var far_shoulder := shoulder_center - across * 7.4
	var near_hand := near_shoulder + forward * 3.8 + across * 1.7
	var far_hand := far_shoulder + forward * 3.8 - across * 1.7
	if stance != Stance.IDLE:
		near_hand = weapon_offset(forward) + weapon_grip(stance).rotated(axis)
	if stance == Stance.KNIFE:
		far_hand = weapon_offset(forward) * 0.50 + Vector2(7.9, -6.3).rotated(axis)
	elif stance == Stance.PISTOL:
		far_hand = weapon_offset(forward) + Vector2(14.4, -2.3).rotated(axis)
	elif stance == Stance.LONG_GUN:
		far_hand = weapon_offset(forward) + Vector2(21.0, -2.0).rotated(axis)
	var near_elbow := near_shoulder.lerp(near_hand, 0.42) + across * 1.1
	var far_elbow := far_shoulder.lerp(far_hand, 0.42) - across * 1.1

	for y in 28:
		for x in 28:
			var p := Vector2(x - 13.5, y - 13.5)
			var chest := p - TORSO_CENTER
			var chest_axis := Vector2(chest.dot(across), -chest.dot(forward))
			var color := _jacket_color(chest_axis, outfit, colors)
			var point := p * PIXEL_SIZE
			color = _paint_arm(point, far_shoulder, far_elbow, far_hand, color, colors[0], skin[3])
			color = _paint_arm(point, near_shoulder, near_elbow, near_hand, color, colors[1], skin[3])
			# Render the head over the exact center of the jacket, including when aiming sideways.
			var head := p - TORSO_CENTER
			var head_axis := Vector2(head.dot(forward), head.dot(across))
			var face := _head_color(head, head_axis, outfit, skin, forward.y)
			if face.a > 0.0:
				color = face
			surface.set_pixel(x, y, color)
	return ImageTexture.create_from_image(surface)

static func _paint_arm(point: Vector2, shoulder: Vector2, elbow: Vector2, hand: Vector2, under: Color, sleeve: Color, palm: Color) -> Color:
	var wrist := elbow.lerp(hand, 0.73)
	var sleeve_distance := minf(_distance_to_segment(point, shoulder, elbow), _distance_to_segment(point, elbow, wrist))
	var hand_distance := _distance_to_segment(point, wrist, hand)
	# Let the sleeve and jacket share their fill at the shoulder instead of outlining a seam.
	if point.distance_to(hand) <= 1.8 or hand_distance <= 1.32:
		return palm if point.y < hand.y + 0.65 else palm.darkened(0.21)
	if hand_distance <= 2.42 and sleeve_distance > 1.95:
		return OUTLINE
	if sleeve_distance <= 1.95:
		if point.distance_to(shoulder) < 3.5 and under.a > 0.0 and under != OUTLINE:
			return under
		return sleeve
	if sleeve_distance <= 2.87 and under.a == 0.0:
		return OUTLINE
	return under

static func _distance_to_segment(point: Vector2, start: Vector2, end: Vector2) -> float:
	var segment := end - start
	var t := clampf((point - start).dot(segment) / maxf(segment.length_squared(), 0.01), 0.0, 1.0)
	return point.distance_to(start + segment * t)

static func _jacket_color(chest: Vector2, outfit: Outfit, colors: PackedColorArray) -> Color:
	var edge := absf(chest.x)
	var shoulders := 7.8 if outfit == Outfit.SECURITY else 7.2
	var depth := absf(chest.y)
	var width := shoulders - maxf(depth - 2.15, 0.0) * 1.05
	if depth > 4.8 or edge > width:
		return Color.TRANSPARENT
	if depth > 3.9 or edge > width - 0.9:
		return OUTLINE
	if chest.y < -1.45 and edge < 2.2:
		return colors[3]
	if edge > width - 2.0 or chest.y > 3.3:
		return colors[0]
	if chest.y < 0.2 and edge > 3.8:
		if outfit == Outfit.SECURITY and edge > 4.8 and chest.y > -1.1:
			return colors[4]
		return colors[2]
	if edge < 0.6 and chest.y < -0.85:
		return colors[4]
	return colors[1]

static func _head_color(head: Vector2, local: Vector2, outfit: Outfit, colors: PackedColorArray, facing_y: float) -> Color:
	var forward := local.x
	var lateral := absf(local.y)
	# Only the face detail turns; the head's silhouette stays centered over the collar.
	var silhouette := head.x * head.x / 22.5 + head.y * head.y / 23.5
	if silhouette > 1.07:
		return Color.TRANSPARENT
	if silhouette > 0.77:
		return OUTLINE

	if outfit == Outfit.SECURITY:
		# Keep the cap and brim inside the same centered head silhouette.
		if forward > 1.15 and forward < 2.5 and lateral < 3.0:
			return colors[2] if head.y < 1.0 else colors[1]
		if forward <= 2.45:
			return colors[1] if head.y < -0.65 and lateral < 2.6 else colors[0]
		return colors[3] if lateral < 1.6 else colors[4]

	var brow := lerpf(0.35, 3.05, maxf(0.0, -facing_y))
	var hair_side := lateral > 2.45 and forward < 2.0
	if forward < brow or hair_side:
		if head.y < -0.1 and lateral < 2.7 and forward > -3.3:
			return colors[2] if forward > -1.55 and lateral < 1.45 else colors[1]
		return colors[0]

	if forward > 1.5 and forward < 2.45 and lateral > 1.1 and lateral < 2.25:
		return colors[0]
	if lateral > 2.1 or (forward > 3.45 and local.y > 0.35):
		return colors[4]
	return colors[3]
