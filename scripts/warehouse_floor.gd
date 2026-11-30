@tool
extends Node2D

const BOUNDS := Rect2(-1212, -387, 2424, 774)
const ROOMS: Array[Rect2] = [
	Rect2(-1188, -363, 486, 726), Rect2(-678, -363, 561, 726),
	Rect2(-93, -363, 576, 726), Rect2(507, -363, 681, 726),
]
const INK := Color("#252034")
const CREAM := Color("#ffda90")
const AMBER := Color("#ffb458")
const RUST := Color("#e78484")
const GREEN := Color("#84dcc5")
const PINK_LIGHT := Color("#fc79bd")
const TEAL_LIGHT := Color("#6cf5dc")

const DIGITS := [
	["111", "101", "101", "101", "111"],
	["010", "110", "010", "010", "111"],
	["111", "001", "111", "100", "111"],
	["111", "001", "111", "001", "111"],
	["101", "101", "111", "001", "001"],
]

func _draw() -> void:
	draw_rect(BOUNDS.grow(98), INK)
	draw_rect(BOUNDS.grow(28), Color("#392b43"))
	_range_floor()
	_workshop_floor()
	_service_floor()
	_loading_floor()
	for room in ROOMS:
		draw_rect(Rect2(room.position, Vector2(room.size.x, 8)), Color("#252135", 0.45))
		draw_rect(Rect2(room.position.x, room.end.y - 5, room.size.x, 5), Color("#302138", 0.36))
		draw_rect(Rect2(room.position, Vector2(5, room.size.y)), Color("#282335", 0.30))
	_threshold(Vector2(-690, 162), AMBER)
	_threshold(Vector2(-105, -167), GREEN)
	_threshold(Vector2(495, 126), RUST)
	_lamp(Vector2(-715, -124), TEAL_LIGHT, PI * 0.5)
	_lamp(Vector2(-411, 34), PINK_LIGHT, PI * 0.5)
	_lamp(Vector2(-387, -82), PINK_LIGHT, -PI * 0.5)
	_lamp(Vector2(19, -98), TEAL_LIGHT, PI * 0.5)
	_lamp(Vector2(797, -37), Color("#fa9782"), PI * 0.5)
	_lamp(Vector2(835, 52), PINK_LIGHT, -PI * 0.5)

func _range_floor() -> void:
	var area := ROOMS[0]
	_slabs(area, Color("#477581"), Color("#355c70"), Vector2i(126, 112))
	_slab(Rect2(-1188, 205, 486, 158), Color("#416169"), Color("#324e5a"))
	draw_rect(Rect2(-1188, 207, 486, 2), Color("#5e8686"))
	_rubber(Rect2(-1173, 224, 122, 116), Color("#344955"), Color("#415b63"))
	_rubber(Rect2(-756, -199, 42, 302), Color("#3b4d5a"), Color("#53636f"))
	draw_rect(Rect2(-748, -188, 23, 280), Color("#303d50"))

	var lanes: Array[int] = [-140, -45, 55]
	for i in lanes.size():
		var y := lanes[i]
		draw_rect(Rect2(-1137, y - 36, 379, 72), Color("#374f62", 0.43))
		_stripe(Vector2(-1137, y - 36), 378, Color("#e8bf78"))
		_stripe(Vector2(-1137, y + 34), 378, Color("#e8bf78"))
		for x in [-940, -909, -878, -847]:
			_stripe(Vector2(x, y - 1), 17, Color("#9bada0"))
		draw_rect(Rect2(-1015, y - 32, 18, 64), Color("#3b5a64"))
		draw_rect(Rect2(-1002, y - 34, 4, 68), CREAM)
		_digit(i + 1, Vector2(-1106, y - 10), CREAM, 3)
		_hatch(Vector2(-753, y + 14), 4, Color("#c99868"))

	_scrape(Vector2(-1028, 177), Color("#405760"))
	_scrape(Vector2(-816, 225), Color("#354e5f"))
	_crack(Vector2(-1116, -209), Color("#3a5462"))
	_crack(Vector2(-831, -285), Color("#3e5664"))
	_chips(Vector2(-1142, -187), Color("#77939b"), Color("#344958"))
	_chips(Vector2(-882, 257), Color("#668b90"), Color("#2f4b5e"))
	_cart_tracks(Vector2(-988, 282), Color("#344d5c", 0.48), 86)
	_drain(Rect2(-973, 319, 96, 12))
	_lamp(Vector2(-959, -353), Color("#f2bc72"))
	_lamp(Vector2(-923, 351), Color("#f2bc72"), PI)

func _workshop_floor() -> void:
	var area := ROOMS[1]
	_slabs(area, Color("#63487e"), Color("#4f3967"), Vector2i(142, 102))
	_slab(Rect2(-654, -336, 214, 645), Color("#755a92"), Color("#594270"))
	_slab(Rect2(-373, -312, 229, 603), Color("#80567e"), Color("#654269"))
	for y in [-289, -133, 23, 179, 285]:
		draw_rect(Rect2(-654, y, 214, 2), Color("#604d78"))
	for y in [-270, -72, 145, 241]:
		draw_rect(Rect2(-373, y, 229, 2), Color("#694c68"))
	draw_rect(Rect2(-442, -336, 2, 640), Color("#88749a"))
	draw_rect(Rect2(-374, -310, 2, 599), Color("#9c7290"))
	_corner_frame(Rect2(-571, -155, 63, 67), Color("#a8cfb5"))
	_corner_frame(Rect2(-264, 64, 68, 62), Color("#a8cfb5"))
	_corner_frame(Rect2(-633, -321, 128, 78), AMBER)
	_corner_frame(Rect2(-621, 181, 144, 51), Color("#caa77c"))
	_rubber(Rect2(-632, 267, 141, 53), Color("#49425e"), Color("#5b506e"))
	_drain(Rect2(-377, 289, 123, 12))
	_crack(Vector2(-343, 197), Color("#594760"))
	_scrape(Vector2(-621, -71), Color("#5e4973"))
	_scrape(Vector2(-234, -238), Color("#634960"))
	_chips(Vector2(-618, 149), Color("#9b7ca4"), Color("#51436a"))
	_chips(Vector2(-228, -232), Color("#a67599"), Color("#5d4768"))
	_cable(PackedVector2Array([Vector2(-205, 309), Vector2(-225, 309), Vector2(-225, 337), Vector2(-132, 337)]))
	_lamp(Vector2(-530, -353), Color("#efa2cb"))
	_lamp(Vector2(-471, 351), Color("#efa2cb"), PI)

func _service_floor() -> void:
	var area := ROOMS[2]
	_slabs(area, Color("#428782"), Color("#33696f"), Vector2i(158, 142))
	_slab(Rect2(77, -350, 174, 697), Color("#376b76"), Color("#295664"))
	draw_rect(Rect2(80, -327, 3, 658), Color("#dfb273"))
	draw_rect(Rect2(242, -327, 3, 658), Color("#dfb273"))
	for y in range(-318, 324, 51):
		draw_rect(Rect2(159, y, 3, 24), Color("#b3bc91"))
	_corner_frame(Rect2(301, -267, 153, 90), AMBER)
	_corner_frame(Rect2(303, 187, 151, 105), AMBER)
	_rubber(Rect2(-81, 291, 137, 45), Color("#3d5c61"), Color("#4b7072"))
	_drain(Rect2(327, -330, 111, 13))
	_drain(Rect2(333, 330, 111, 13))
	_hatch(Vector2(284, -123), 9, Color("#c89e63"))
	_crack(Vector2(-64, 182), Color("#3f6e6b"))
	_crack(Vector2(321, 93), Color("#3b6b68"))
	_scrape(Vector2(89, 303), Color("#335a62"))
	_scrape(Vector2(256, -261), Color("#3c6668"))
	_cart_tracks(Vector2(125, -323), Color("#2e5760", 0.47), 116, PI * 0.5)
	_chips(Vector2(254, 111), Color("#80a99a"), Color("#38626a"))
	_lamp(Vector2(155, -353), Color("#77e4cd"))
	_lamp(Vector2(188, 351), Color("#77e4cd"), PI)

func _loading_floor() -> void:
	var area := ROOMS[3]
	_slabs(area, Color("#916287"), Color("#73476c"), Vector2i(152, 123))
	_slab(Rect2(522, 69, 284, 110), Color("#744b70"), Color("#5d3e5f"))
	_slab(Rect2(831, -352, 350, 105), Color("#684672"), Color("#55385c"))
	_slab(Rect2(894, 146, 279, 201), Color("#764d70"), Color("#613d61"))
	_corner_frame(Rect2(567, -285, 181, 93), AMBER)
	_corner_frame(Rect2(569, 252, 156, 91), AMBER)
	_corner_frame(Rect2(1063, 182, 103, 110), Color("#deb270"))
	_corner_frame(Rect2(971, -57, 162, 85), Color("#d69e98"))
	_rubber(Rect2(1059, -310, 111, 92), Color("#4c3d56"), Color("#61516b"))
	_drain(Rect2(929, 317, 221, 13))
	_drain(Rect2(589, -336, 121, 13))
	_hatch(Vector2(910, 298), 17, Color("#d4ac79"))
	_hatch(Vector2(531, -312), 6, Color("#c89570"))
	_digit(3, Vector2(940, 270), Color("#e1be94"), 5)
	_digit(4, Vector2(1113, 270), Color("#e1be94"), 5)
	_crack(Vector2(890, -216), Color("#573f57"))
	_crack(Vector2(990, 44), Color("#6b4b68"))
	_scrape(Vector2(1017, 248), Color("#574158"))
	_scrape(Vector2(792, 269), Color("#604661"))
	_scrape(Vector2(737, -299), Color("#644b63"))
	_chips(Vector2(551, 205), Color("#a57f98"), Color("#634a66"))
	_chips(Vector2(882, -174), Color("#ab849e"), Color("#60435e"))
	_cart_tracks(Vector2(964, 216), Color("#59455f", 0.52), 132)
	_dock_plate(Rect2(1010, 313, 142, 42))
	_lamp(Vector2(798, -353), Color("#ff8bc4"))
	_lamp(Vector2(1082, 349), Color("#ff8bc4"), PI)

func _slabs(area: Rect2, base: Color, joint: Color, period: Vector2i) -> void:
	draw_rect(area, joint)
	var course := 0
	var y := int(area.position.y)
	while y < area.end.y:
		var offset := 0.0 if course % 2 == 0 else period.x / 2.0
		var height: int = period.y + [-16, 12, 2][course % 3]
		var x := area.position.x - offset
		var column := 0
		while x < area.end.x:
			var left := maxf(x, area.position.x)
			var right := minf(x + period.x - 2, area.end.x)
			var patch := Rect2(left, y, right - left, minf(height - 2, area.end.y - y))
			var value: float = [-0.045, 0.019, -0.018, 0.0, 0.033][(column * 3 + course * 2) % 5]
			var tone := base.lightened(value) if value >= 0.0 else base.darkened(-value)
			draw_rect(patch, tone)
			if patch.size.x > 24 and patch.size.y > 20:
				var chip := Vector2(right - 16 - (course * 11 + column * 13) % 40, y + 2)
				draw_rect(Rect2(chip, Vector2(11, 2)), base.lightened(0.07))
				draw_rect(Rect2(right - 5, patch.end.y - 8, 5, 4), joint)
			column += 1
			x += period.x
		y += height
		course += 1

func _slab(area: Rect2, base: Color, seam: Color) -> void:
	draw_rect(area, seam)
	draw_rect(area.grow(-2), base)

func _rubber(area: Rect2, base: Color, rib: Color) -> void:
	draw_rect(area, base.darkened(0.21))
	draw_rect(area.grow(-3), base)
	for y in range(int(area.position.y) + 7, int(area.end.y) - 6, 9):
		draw_rect(Rect2(area.position.x + 5, y, area.size.x - 10, 2), rib)

func _stripe(start: Vector2, length: int, color: Color) -> void:
	draw_rect(Rect2(start, Vector2(length, 2)), color)
	for x in range(24, length - 5, 67):
		draw_rect(Rect2(start + Vector2(x, 0), Vector2(5, 2)), Color("#726e7f"))

func _corner_frame(area: Rect2, color: Color) -> void:
	for corner in [area.position, Vector2(area.end.x, area.position.y), Vector2(area.position.x, area.end.y), area.end]:
		var x := 1 if corner.x == area.position.x else -1
		var y := 1 if corner.y == area.position.y else -1
		draw_rect(Rect2(corner, Vector2(x * 21, y * 3)).abs(), color)
		draw_rect(Rect2(corner, Vector2(x * 3, y * 17)).abs(), color)

func _hatch(start: Vector2, count: int, color: Color) -> void:
	for i in count:
		var x := start.x + i * 14
		for step in 4:
			draw_rect(Rect2(x + step * 2, start.y + step * 2, 8, 2), color)

func _digit(value: int, start: Vector2, color: Color, pixel: int) -> void:
	for y in 5:
		for x in 3:
			if DIGITS[value][y][x] == "1":
				draw_rect(Rect2(start + Vector2(x, y) * pixel, Vector2.ONE * pixel), color)

func _drain(area: Rect2) -> void:
	draw_rect(area, INK)
	draw_rect(area.grow(-2), Color("#424153"))
	for x in range(int(area.position.x) + 5, int(area.end.x) - 4, 6):
		draw_rect(Rect2(x, area.position.y + 3, 2, area.size.y - 6), Color("#858093"))
	draw_rect(Rect2(area.position + Vector2(2, 1), Vector2(area.size.x - 4, 1)), Color("#9b8b9d"))

func _crack(start: Vector2, color: Color) -> void:
	for step in [Vector2(0, 0), Vector2(8, 2), Vector2(16, 6), Vector2(25, 6), Vector2(32, 11), Vector2(39, 13)]:
		draw_rect(Rect2(start + step, Vector2(9, 2)), color)
	draw_rect(Rect2(start + Vector2(23, 8), Vector2(3, 9)), color)
	draw_rect(Rect2(start + Vector2(26, 15), Vector2(7, 2)), color)

func _scrape(start: Vector2, color: Color) -> void:
	draw_rect(Rect2(start, Vector2(48, 2)), color)
	draw_rect(Rect2(start + Vector2(8, 4), Vector2(57, 2)), color)
	draw_rect(Rect2(start + Vector2(21, 7), Vector2(24, 2)), color)
	draw_rect(Rect2(start + Vector2(2, 10), Vector2(11, 2)), color)

func _chips(at: Vector2, light: Color, dark: Color) -> void:
	for chip in [Rect2(0, 2, 9, 2), Rect2(6, 4, 6, 2), Rect2(21, 10, 13, 2), Rect2(27, 12, 4, 3)]:
		draw_rect(Rect2(at + chip.position, chip.size), dark)
	for chip in [Rect2(3, 1, 5, 1), Rect2(11, 4, 3, 1), Rect2(24, 9, 9, 1), Rect2(33, 13, 2, 2)]:
		draw_rect(Rect2(at + chip.position, chip.size), light)

func _cart_tracks(at: Vector2, color: Color, length: int, angle := 0.0) -> void:
	draw_set_transform(at, angle)
	for y in [0, 28]:
		draw_rect(Rect2(4, y + 2, length - 7, 3), color)
		for x in range(0, length, 11):
			draw_rect(Rect2(x, y - 1, 7, 2), color)
			draw_rect(Rect2(x + 4, y + 5, 6, 2), color)
	draw_set_transform(Vector2.ZERO)

func _cable(points: PackedVector2Array) -> void:
	draw_polyline(points, Color("#46364d"), 5)
	draw_polyline(points, Color("#766075"), 2)
	var end := points[points.size() - 1]
	draw_rect(Rect2(end - Vector2(8, 6), Vector2(16, 13)), INK)
	draw_rect(Rect2(end - Vector2(6, 4), Vector2(12, 9)), Color("#826b83"))
	draw_rect(Rect2(end - Vector2(3, 1), Vector2(5, 2)), AMBER)

func _dock_plate(area: Rect2) -> void:
	draw_rect(area, INK)
	draw_rect(area.grow(-3), Color("#55425f"))
	for y in range(int(area.position.y) + 6, int(area.end.y) - 3, 8):
		draw_rect(Rect2(area.position.x + 7, y, area.size.x - 14, 2), Color("#7a617f"))
	_stripe(area.position + Vector2(4, 4), int(area.size.x) - 8, AMBER)
	_hatch(area.position + Vector2(5, -10), 9, Color("#edb675"))

func _lamp(at: Vector2, color: Color, angle := 0.0) -> void:
	draw_set_transform(at, angle)
	for band in 10:
		var width := 25 + band * 5
		var panel := Rect2(-width, 4 + band * 9, width * 2, 9)
		draw_rect(panel, Color(color, 0.59 - band * 0.058))
	for band in 5:
		var width := 16 + band * 2
		draw_rect(Rect2(-width, 5 + band * 6, width * 2, 6), Color(color, 0.21 - band * 0.037))
	draw_rect(Rect2(-31, -5, 62, 10), INK)
	draw_rect(Rect2(-27, -2, 54, 4), color)
	draw_rect(Rect2(-20, -1, 40, 2), color.lightened(0.55))
	draw_rect(Rect2(-22, 5, 44, 1), Color(color, 0.66))
	draw_set_transform(Vector2.ZERO)

func _threshold(at: Vector2, color: Color) -> void:
	var pad := Rect2(at - Vector2(30, 61), Vector2(60, 122))
	_rubber(pad, Color("#4e415c"), Color("#655974"))
	_stripe(at - Vector2(28, 54), 56, color)
	_stripe(at + Vector2(-28, 52), 56, color)
	_hatch(at - Vector2(26, 46), 4, Color(color, 0.75))
	_hatch(at + Vector2(-26, 38), 4, Color(color, 0.75))
