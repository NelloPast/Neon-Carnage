@tool
extends Node2D

const BOUNDS := Rect2(-1212, -387, 2424, 774)
const ROOMS: Array[Rect2] = [
	Rect2(-1188, -363, 486, 726), Rect2(-678, -363, 561, 726),
	Rect2(-93, -363, 576, 726), Rect2(507, -363, 681, 726),
]
const FLOORS: Array[Color] = [Color("#a49a8f"), Color("#668987"), Color("#a18d83"), Color("#8e6f83")]
const ACCENTS: Array[Color] = [Color("#f1c27f"), Color("#d4df9d"), Color("#83c9c0"), Color("#ec9f9c")]
const ROOM_NAMES: Array[String] = ["01   ПРИЦЕЛ", "02   УКРЫТИЯ", "03   ПАТРУЛЬ", "04   ГРУППА"]

func _draw() -> void:
	draw_rect(BOUNDS.grow(110), Color("#292239"))
	for i in ROOMS.size():
		_room(ROOMS[i], i)
	_lanes()
	for center in [Vector2(-690, 162), Vector2(-105, -167), Vector2(495, 126)]:
		_door_strip(center)

func _room(area: Rect2, index: int) -> void:
	var base := FLOORS[index]
	var accent := ACCENTS[index]
	draw_rect(area, base.darkened(0.26))
	var spacing: int = [36, 48, 72, 36][index]
	for y in range(int(area.position.y), int(area.end.y), spacing):
		for x in range(int(area.position.x), int(area.end.x), spacing):
			var w := minf(spacing - 1.0, area.end.x - x)
			var h := minf(spacing - 1.0, area.end.y - y)
			var odd := posmod((x - int(area.position.x)) / spacing + (y - int(area.position.y)) / spacing, 2)
			var tone := base.darkened(0.10) if odd == 0 else base.lightened(0.035)
			if index == 2:
				tone = base.darkened(0.025 + float(odd) * 0.035)
			draw_rect(Rect2(x, y, w, h), tone)
			draw_rect(Rect2(x + 3, y + 3, minf(w - 3.0, 12), 2), Color(base.lightened(0.27), 0.34))
			for speck in range(4):
				var rand_x := posmod(x * 19 + y * 7 + speck * 27, maxi(1, int(w) - 5))
				var rand_y := posmod(y * 13 - x * 11 + speck * 31, maxi(1, int(h) - 5))
				draw_rect(Rect2(x + rand_x, y + rand_y, 2 + speck % 2 * 2, 2), Color("#372842", 0.15))
	_paint_wear(area, index)
	draw_rect(Rect2(area.position.x, -363, area.size.x, 20), Color("#322338", 0.39))
	draw_rect(Rect2(area.position.x, 349, area.size.x, 14), Color("#322338", 0.34))
	var placard := Rect2(area.position.x + 27, -325, 177, 31)
	draw_rect(Rect2(placard.position + Vector2(4, 4), placard.size), Color("#3b293f"))
	draw_rect(placard, Color("#493445"))
	draw_rect(Rect2(placard.position, Vector2(5, 31)), accent)
	draw_string(ThemeDB.fallback_font, placard.position + Vector2(15, 21), ROOM_NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, accent)
	for x in [area.position.x + 63.0, area.end.x - 70.0]:
		_light_spill(Vector2(x, 297), accent)

func _paint_wear(area: Rect2, seed: int) -> void:
	for i in range(21):
		var x := int(area.position.x) + 24 + posmod(i * 139 + seed * 77, int(area.size.x) - 85)
		var y := -273 + posmod(i * 207 + seed * 54, 575)
		var offset := posmod(i * 21, 8)
		var color := Color(0.28, 0.18, 0.29, 0.12)
		draw_rect(Rect2(x, y, 14 + offset * 2, 3), color)
		draw_rect(Rect2(x + 5, y + 3, 9 + offset, 4), color)
		draw_rect(Rect2(x + 7, y + 7, 5 + offset, 3), color)

func _light_spill(center: Vector2, accent: Color) -> void:
	for i in range(6):
		var width := 44 - i * 6
		draw_rect(Rect2(center + Vector2(-width / 2.0, -i * 9.0), Vector2(width, 9)), Color(accent, 0.25 - i * 0.027))
	draw_rect(Rect2(center + Vector2(-19, 0), Vector2(38, 10)), Color("#35293e"))
	draw_rect(Rect2(center + Vector2(-14, 1), Vector2(28, 4)), accent)

func _lanes() -> void:
	var cream := Color("#e8bf8a")
	for y in [-140, -45, 55]:
		var lane := Rect2(-1132, y - 31, 362, 62)
		draw_rect(lane, Color("#725164", 0.30))
		for x in range(-1126, -780, 31):
			draw_rect(Rect2(x, y - 30, 21, 3), Color(cream, 0.84))
			draw_rect(Rect2(x + 5, y + 27, 18, 3), Color(cream, 0.73))
		for x in range(-1000, -838, 28):
			draw_rect(Rect2(x, y - 1, 12, 2), Color("#533c50", 0.38))
	for y in range(-181, 131, 19):
		draw_rect(Rect2(-994, y, 5, 11), cream)
	draw_rect(Rect2(-641, -176, 160, 121), Color(ACCENTS[1], 0.14), false, 3.0)
	draw_rect(Rect2(-287, 41, 117, 116), Color(ACCENTS[1], 0.14), false, 3.0)
	for y in [-236, 225]:
		for i in 3:
			var x := -475 + i * 13
			draw_rect(Rect2(x, y + 4, 8, 4), ACCENTS[1])
			draw_rect(Rect2(x + 4, y, 4, 12), ACCENTS[1])

func _door_strip(center: Vector2) -> void:
	draw_rect(Rect2(center - Vector2(36, 38), Vector2(72, 76)), Color("#4b3b4d"))
	for y in range(-34, 35, 12):
		draw_rect(Rect2(center + Vector2(-24, y), Vector2(47, 3)), Color("#7f6774"))
	draw_rect(Rect2(center + Vector2(-32, -38), Vector2(4, 76)), Color("#dcb782"))
	draw_rect(Rect2(center + Vector2(28, -38), Vector2(4, 76)), Color("#dcb782"))
