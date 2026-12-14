@tool
extends RefCounted

enum Outfit { RUNNER, FLOOR_GUARD, SECURITY, DOORMAN, TRACKSUIT, BOMBER, HOODIE, WORK_COAT, BLACK_JACKET }
enum Stance { IDLE, KNIFE, PISTOL, LONG_GUN, COMPACT, FLAMER }
enum Complexion { OUTFIT_DEFAULT, BROWN, DEEP }

const PIXEL_SIZE := 46.0 / 28.0
const DISPLAY_SCALE := 1.17
const TORSO_CENTER := Vector2(0, 2.8)

const OUTLINE := Color("#261d31")
const JACKET := Color("#65948b")
const JACKET_SHADOW := Color("#456971")
const PALM := Color("#d59d7b")
const TROUSERS: Array[Color] = [
	Color("#485677"), Color("#635060"), Color("#3b405a"), Color("#39394f"),
	Color("#4f3a5f"), Color("#545970"), Color("#3d5473"), Color("#515448"), Color("#292d44"),
]
const SHOES: Array[Color] = [
	Color("#ecdbb3"), Color("#a78779"), Color("#686779"), Color("#a49595"),
	Color("#f2c689"), Color("#ddac9a"), Color("#92cbd1"), Color("#a2a27d"), Color("#9b9ba8"),
]
const SHOULDER_WIDTH: Array[float] = [7.2, 7.2, 7.8, 8.15, 6.5, 7.8, 7.1, 8.6, 8.1]

static var body_palettes: Array[PackedColorArray] = [
	PackedColorArray([JACKET_SHADOW, JACKET, Color("#9ed0af"), Color("#f1ddb0"), Color("#b78052")]),
	PackedColorArray([Color("#73515c"), Color("#a77872"), Color("#d0a181"), Color("#f0cf97"), Color("#b55a58")]),
	PackedColorArray([Color("#323a56"), Color("#465775"), Color("#6e8294"), Color("#d7bb84"), Color("#e48169")]),
	PackedColorArray([Color("#303047"), Color("#54546f"), Color("#81829c"), Color("#eddfce"), Color("#d16d83")]),
	PackedColorArray([Color("#985444"), Color("#dc8e51"), Color("#f4bc67"), Color("#f9e3ad"), Color("#73546e")]),
	PackedColorArray([Color("#703a61"), Color("#b75480"), Color("#ec80a0"), Color("#eac2a4"), Color("#f29a79")]),
	PackedColorArray([Color("#3f6185"), Color("#5b8eb2"), Color("#81c5d6"), Color("#a4dada"), Color("#28475e")]),
	PackedColorArray([Color("#545844"), Color("#848052"), Color("#b2ad70"), Color("#d6bd82"), Color("#724e48")]),
	PackedColorArray([Color("#282a3e"), Color("#383b50"), Color("#5b6075"), Color("#c1c3ce"), Color("#c25c75")]),
]
static var hair_palettes: Array[PackedColorArray] = [
	PackedColorArray([Color("#36262e"), Color("#63413c"), Color("#8f5947"), Color("#f0bd8f"), Color("#b77b67")]),
	PackedColorArray([Color("#4a344b"), Color("#7a4e58"), Color("#ad7067"), Color("#eab185"), Color("#ae6e65")]),
	PackedColorArray([Color("#2a2c42"), Color("#424866"), Color("#738093"), Color("#deb193"), Color("#a87570")]),
	PackedColorArray([Color("#2f253b"), Color("#755963"), Color("#896f71"), Color("#c58564"), Color("#8d554e")]),
	PackedColorArray([Color("#412c43"), Color("#79545b"), Color("#e9d496"), Color("#df9d77"), Color("#a36160")]),
	PackedColorArray([Color("#615064"), Color("#a78470"), Color("#ead499"), Color("#edb792"), Color("#b77e71")]),
	PackedColorArray([Color("#324967"), Color("#527b9c"), Color("#82bdcd"), Color("#cf926e"), Color("#955e61")]),
	PackedColorArray([Color("#494338"), Color("#75644e"), Color("#ad8d65"), Color("#dca276"), Color("#9f6b56")]),
	PackedColorArray([Color("#222437"), Color("#3b4056"), Color("#686e83"), Color("#dba483"), Color("#a77366")]),
]

static var cached: Dictionary = {}

static func make_poses(outfit: Outfit, stance: Stance = Stance.IDLE, complexion := Complexion.OUTFIT_DEFAULT) -> Array[ImageTexture]:
	var key := Vector3i(outfit, stance, complexion)
	if cached.has(key):
		return cached[key]
	var frames: Array[ImageTexture] = []
	var directions := 16 if outfit == Outfit.RUNNER or stance != Stance.IDLE else 8
	for slot in directions:
		var forward := Vector2.from_angle(slot * TAU / directions)
		frames.append(_draw_character(outfit, forward, stance, complexion))
	cached[key] = frames
	return frames

static func snap_direction(aim: Vector2) -> Vector2:
	return Vector2.from_angle(snappedf(aim.angle(), TAU / 16.0))

static func weapon_offset(forward: Vector2) -> Vector2:
	return TORSO_CENTER * PIXEL_SIZE - forward * 0.75

static func weapon_grip(stance: Stance) -> Vector2:
	match stance:
		Stance.KNIFE: return Vector2(14, 1)
		Stance.FLAMER: return Vector2(12, 1.8)
		Stance.LONG_GUN, Stance.COMPACT: return Vector2(12, 3)
		_: return Vector2(15, 2.5)

static func character_palette(outfit: Outfit, complexion: Complexion) -> PackedColorArray:
	var palette := hair_palettes[outfit].duplicate()
	match complexion:
		Complexion.BROWN:
			palette[3] = Color("#c18460")
			palette[4] = Color("#925747")
		Complexion.DEEP:
			palette[3] = Color("#a36a50")
			palette[4] = Color("#724538")
	return palette

static func _draw_character(outfit: Outfit, forward: Vector2, stance: Stance, complexion: Complexion) -> ImageTexture:
	var surface := Image.create_empty(28, 28, false, Image.FORMAT_RGBA8)
	var colors := body_palettes[outfit]
	var skin := character_palette(outfit, complexion)
	var across := forward.orthogonal()
	var axis := forward.angle()
	var chest_center := TORSO_CENTER * PIXEL_SIZE
	var shoulder_center := chest_center + forward * 1.25
	var shoulder_span := 7.4 + (SHOULDER_WIDTH[outfit] - 7.2) * 0.9 if outfit > Outfit.SECURITY else 7.4
	var near_shoulder := shoulder_center + across * shoulder_span
	var far_shoulder := shoulder_center - across * shoulder_span
	var near_hand := near_shoulder + forward * 3.8 + across * 1.7
	var far_hand := far_shoulder + forward * 3.8 - across * 1.7
	if stance != Stance.IDLE:
		near_hand = weapon_offset(forward) + weapon_grip(stance).rotated(axis)
	if stance == Stance.KNIFE:
		far_hand = weapon_offset(forward) + Vector2(10, -7).rotated(axis)
	elif stance == Stance.PISTOL:
		far_hand = weapon_offset(forward) + Vector2(14, -2.5).rotated(axis)
	elif stance == Stance.LONG_GUN:
		far_hand = weapon_offset(forward) + Vector2(17, -3).rotated(axis)
	elif stance == Stance.COMPACT:
		far_hand = weapon_offset(forward) + Vector2(16, -3).rotated(axis)
	elif stance == Stance.FLAMER:
		far_hand = weapon_offset(forward) + Vector2(17, -1.8).rotated(axis)
	var near_elbow := near_shoulder.lerp(near_hand, 0.45) + across * 2.3
	var far_elbow := far_shoulder.lerp(far_hand, 0.45) - across * 1.8
	var far_sleeve := colors[3].darkened(0.23) if outfit == Outfit.BOMBER else colors[0]
	var near_sleeve := colors[3] if outfit == Outfit.BOMBER else colors[1]

	for y in 28:
		for x in 28:
			var p := Vector2(x - 13.5, y - 13.5)
			var chest := p - TORSO_CENTER
			var chest_axis := Vector2(chest.dot(across), -chest.dot(forward))
			var color := _jacket_color(chest_axis, outfit, colors)
			var point := p * PIXEL_SIZE
			color = _paint_arm(point, far_shoulder, far_elbow, far_hand, color, far_sleeve, skin[3])
			color = _paint_arm(point, near_shoulder, near_elbow, near_hand, color, near_sleeve, skin[3])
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
	var shoulders := SHOULDER_WIDTH[outfit]
	var depth := absf(chest.y)
	var hem := 1.0 if outfit == Outfit.WORK_COAT and chest.y > 0.0 else 0.0
	var width := shoulders - maxf(depth - 2.15 - hem, 0.0) * 1.05
	if depth > 4.8 + hem or edge > width:
		return Color.TRANSPARENT
	if depth > 3.9 + hem or edge > width - 0.9:
		return OUTLINE
	match outfit:
		Outfit.DOORMAN:
			if chest.y < -1.0 and edge >= 1.0 and edge < 3.2:
				return colors[3]
			if chest.y < -1.2 and edge < 1.0:
				return colors[4]
		Outfit.TRACKSUIT:
			if edge > 4.0 and edge < 5.7:
				return colors[3]
			if chest.y > 2.5:
				return colors[0]
		Outfit.BOMBER:
			if chest.y > 2.3 and chest.y < 3.8:
				return colors[4]
		Outfit.HOODIE:
			if chest.y > 1.6 and chest.y < 3.84 and edge < 4.4:
				return colors[2]
		Outfit.WORK_COAT:
			if chest.y > 2.25 and chest.y < 3.45:
				return colors[3]
			if chest.y < 2.1 and edge > 3.5 and edge < 5.4:
				return colors[4]
		Outfit.BLACK_JACKET:
			if edge > 4.1 and chest.y > -2.0 and chest.y < -0.75:
				return colors[3]
			if chest.y > 2.1 and edge > 3.4 and edge < 5.0:
				return colors[4]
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
	var head_size := 27.5 if outfit == Outfit.HOODIE else 22.5
	var silhouette := head.x * head.x / head_size + head.y * head.y / (head_size + 1.0)
	if silhouette > 1.07:
		return Color.TRANSPARENT
	if silhouette > 0.77:
		return OUTLINE

	match outfit:
		Outfit.DOORMAN:
			if forward > 0.7 and forward < 2.0 and lateral < 2.8:
				return colors[0]
			return colors[3] if lateral < 2.9 else colors[4]
		Outfit.TRACKSUIT:
			if forward > 0.2 and forward < 1.65:
				return colors[2]
		Outfit.BOMBER:
			if forward < 1.5:
				return colors[2] if local.y < 0.8 and head.y < 1.5 else colors[1]
		Outfit.HOODIE:
			if forward < 1.15 or lateral > 2.45:
				return colors[2] if head.y < -0.75 else colors[1]
			return colors[3] if lateral < 1.6 else colors[4]
		Outfit.WORK_COAT:
			if forward < 2.15:
				return colors[2] if forward > 0.45 else colors[1]
			return colors[3] if lateral < 2.0 else colors[4]
		Outfit.BLACK_JACKET:
			if forward < 1.65:
				return colors[2] if forward > -0.8 and lateral < 2.1 else colors[0]
			return colors[3] if lateral < 2.0 else colors[4]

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
