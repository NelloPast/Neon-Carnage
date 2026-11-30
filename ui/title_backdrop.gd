extends Control

const BLACK := Color("#241a31")
const PLUM := Color("#453044")
const ROSE := Color("#f496a0")
const SALMON := Color("#f8b090")
const TEAL := Color("#94e0ca")
const CHALK := Color("#f7dfad")
const GLYPHS := {
	"N": ["10001", "11001", "11001", "10101", "10011", "10011", "10001"],
	"E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
	"O": ["01110", "11011", "10001", "10001", "10001", "11011", "01110"],
	"C": ["01111", "11000", "10000", "10000", "10000", "11000", "01111"],
	"A": ["01110", "11011", "10001", "11111", "10001", "10001", "10001"],
	"R": ["11110", "11011", "10001", "11110", "10100", "10010", "10011"],
	"G": ["01111", "11000", "10000", "10111", "10001", "11001", "01111"],
}

var elapsed := 0.0

func _ready() -> void:
	visibility_changed.connect(_update_animation)
	_update_animation()

func _update_animation() -> void:
	set_process(is_visible_in_tree())

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(4, 4))
	_skyline()
	_street()
	_building()
	_car()
	_title()
	draw_set_transform(Vector2.ZERO)

func _skyline() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("#4f334c"))
	for i in 16:
		draw_rect(Rect2(0, i * 6, 320, 6), Color("#352542").lerp(Color("#9c5568"), float(i) / 16.0))
	for i in range(47):
		var x := posmod(i * 137, 320)
		var y := 5 + posmod(i * 59, 64)
		draw_rect(Rect2(x, y, 1, 1), Color(1, 0.72, 0.65, 0.15 if i % 2 == 0 else 0.29))
	for i in range(18):
		var x := i * 20
		var height := 8 + posmod(i * 19, 37)
		draw_rect(Rect2(x, 103 - height, 17, height), Color("#553348"))
		draw_rect(Rect2(x + 2, 102 - height, 13, 1), Color("#794c5a"))
		for y in range(108 - height, 99, 5):
			if posmod(y + i, 3) == 0:
				draw_rect(Rect2(x + 3, y, 2, 1), Color("#b86e75"))
				draw_rect(Rect2(x + 8, y + 1, 2, 1), Color("#9a6478"))
	_pole(Vector2(150, 112), 65)
	_pole(Vector2(300, 112), 75)
	draw_line(Vector2(151, 50), Vector2(213, 57), PLUM, 1.0)
	draw_line(Vector2(213, 57), Vector2(300, 42), PLUM, 1.0)

func _pole(base: Vector2, height: float) -> void:
	draw_rect(Rect2(base - Vector2(1, height), Vector2(2, height)), BLACK)
	draw_rect(Rect2(base - Vector2(8, height - 4), Vector2(16, 2)), BLACK)

func _street() -> void:
	draw_rect(Rect2(0, 103, 320, 77), Color("#624359"))
	draw_rect(Rect2(0, 121, 320, 59), Color("#47364f"))
	draw_rect(Rect2(0, 121, 320, 2), Color("#815364"))
	draw_rect(Rect2(0, 123, 320, 2), Color("#33283f"))
	for i in range(120):
		var x := posmod(i * 157, 320)
		var y := 125 + posmod(i * 87, 52)
		draw_rect(Rect2(x, y, 2 + posmod(i, 5), 1), Color(0.68, 0.42, 0.52, 0.22))
	for x in range(-16, 320, 55):
		draw_rect(Rect2(x, 167, 24, 2), Color("#9a776f"))
		draw_rect(Rect2(x + 7, 169, 19, 1), Color("#806271"))
	for i in range(10):
		var y := 128 + i * 3
		var width := 68 - i * 4
		draw_rect(Rect2(220 - width / 2, y, width, 1), Color(TEAL, 0.25 - i * 0.018))
		draw_rect(Rect2(284 - width / 2, y + 7, width, 1), Color(ROSE, 0.24 - i * 0.018))

func _building() -> void:
	draw_rect(Rect2(171, 64, 151, 59), BLACK)
	draw_rect(Rect2(176, 66, 144, 52), Color("#775762"))
	draw_rect(Rect2(171, 61, 149, 7), PLUM)
	draw_rect(Rect2(173, 61, 147, 2), Color("#e1958b"))
	draw_rect(Rect2(172, 68, 148, 3), Color("#ab737b"))
	draw_rect(Rect2(180, 77, 65, 41), BLACK)
	draw_rect(Rect2(183, 80, 59, 36), Color("#657b83"))
	for y in range(81, 114, 4):
		draw_rect(Rect2(184, y, 57, 1), Color("#405668"))
		draw_rect(Rect2(184, y + 1, 57, 1), Color("#8d9d9c"))
	draw_rect(Rect2(252, 75, 61, 43), Color("#342839"))
	for x in [255, 274, 293]:
		draw_rect(Rect2(x, 79, 16, 19), Color("#a36b7c"))
		draw_rect(Rect2(x + 2, 81, 12, 13), Color("#dba28b"))
		draw_rect(Rect2(x + 7, 82, 2, 12), Color("#876279"))
		draw_rect(Rect2(x + 1, 95, 14, 2), Color("#efad98"))
	draw_rect(Rect2(252, 101, 61, 3), Color("#b7867d"))
	draw_rect(Rect2(274, 104, 16, 14), Color("#685364"))
	draw_rect(Rect2(281, 106, 2, 11), Color("#9f7782"))
	for i in range(12):
		var x := 174 + i * 13
		draw_rect(Rect2(x, 119, 8, 2), Color("#b49589"))
	draw_rect(Rect2(199, 45, 63, 17), BLACK)
	draw_rect(Rect2(202, 47, 56, 12), Color("#4b4356"))
	var sign_on := fposmod(elapsed, 4.7) < 4.53
	draw_rect(Rect2(201, 46, 58, 1), TEAL if sign_on else Color("#60958b"))
	_word("RANGE", Vector2(208, 49), 1, TEAL if sign_on else Color("#7fa39b"), false)
	draw_rect(Rect2(202, 59, 56, 1), Color("#6e9a94"))
	draw_rect(Rect2(200, 62, 4, 10), Color("#544151"))
	draw_rect(Rect2(255, 62, 4, 10), Color("#544151"))

func _car() -> void:
	var p := Vector2(205, 135)
	draw_rect(Rect2(p + Vector2(1, 17), Vector2(86, 7)), Color(0.15, 0.08, 0.18, 0.62))
	draw_rect(Rect2(p + Vector2(9, 14), Vector2(13, 9)), BLACK)
	draw_rect(Rect2(p + Vector2(62, 15), Vector2(14, 9)), BLACK)
	draw_rect(Rect2(p + Vector2(3, 8), Vector2(82, 11)), BLACK)
	draw_rect(Rect2(p + Vector2(5, 8), Vector2(78, 8)), Color("#ad6779"))
	draw_rect(Rect2(p + Vector2(21, 1), Vector2(42, 9)), BLACK)
	draw_rect(Rect2(p + Vector2(26, 2), Vector2(33, 7)), Color("#8a9aab"))
	draw_rect(Rect2(p + Vector2(39, 3), Vector2(16, 5)), Color("#526882"))
	draw_rect(Rect2(p + Vector2(5, 9), Vector2(78, 2)), Color("#eca095"))
	draw_rect(Rect2(p + Vector2(25, 12), Vector2(32, 4)), Color("#cb7d89"))
	draw_rect(Rect2(p + Vector2(77, 11), Vector2(6, 2)), CHALK)
	draw_rect(Rect2(p + Vector2(7, 11), Vector2(4, 2)), Color("#fd747e"))
	draw_rect(Rect2(p + Vector2(5, 16), Vector2(74, 2)), Color("#74717d"))

func _title() -> void:
	for x in range(0, 172, 4):
		var opacity := 0.72 * (1.0 - float(x) / 172.0)
		draw_rect(Rect2(x, 0, 4, 180), Color(0.10, 0.067, 0.14, opacity))
	draw_rect(Rect2(17, 22, 2, 58), Color("#ce7d85"))
	draw_rect(Rect2(20, 21, 106, 1), Color("#ce7d85"))
	_word("NEON", Vector2(26, 30), 4, CHALK, true)
	_word("CARNAGE", Vector2(24, 63), 3, ROSE, true)
	draw_rect(Rect2(22, 86, 120, 2), Color("#a55c73"))
	for x in range(24, 142, 13):
		draw_rect(Rect2(x, 86, 6, 1), Color("#f5a293"))

func _word(text: String, at: Vector2, pixel: int, color: Color, shadow: bool) -> void:
	for letter_index in text.length():
		var rows: Array = GLYPHS[text[letter_index]]
		for y in rows.size():
			var row: String = rows[y]
			for x in row.length():
				if row[x] == "1":
					var pos := at + Vector2((letter_index * 6 + x) * pixel, y * pixel)
					if shadow:
						pos.x += floorf(float(6 - y) * pixel / 4.0)
						draw_rect(Rect2(pos + Vector2(2, 3), Vector2(pixel, pixel)), Color("#793e63"))
					draw_rect(Rect2(pos, Vector2(pixel, pixel)), color)
