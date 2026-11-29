extends Control

const SKY_TOP := Color("#100825")
const SKY_BOTTOM := Color("#66346e")
const SUN_TOP := Color("#fff0a2")
const SUN_BOTTOM := Color("#ff427d")
const HORIZON := 444.0
const VANISHING_POINT := Vector2(925, HORIZON)
const SKYLINE: Array[Vector4i] = [
	Vector4i(532, 347, 50, 5), Vector4i(590, 363, 45, 8), Vector4i(644, 301, 56, 12),
	Vector4i(707, 351, 51, 6), Vector4i(767, 332, 82, 16), Vector4i(867, 383, 44, 10),
	Vector4i(918, 349, 56, 19), Vector4i(982, 309, 57, 25), Vector4i(1048, 362, 65, 12),
	Vector4i(1124, 330, 51, 16), Vector4i(1184, 278, 49, 21), Vector4i(1243, 341, 37, 10),
]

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
	_draw_sky()
	_draw_sun()
	_draw_city()
	_draw_grid()
	_draw_palms()
	_draw_shade()

func _draw_sky() -> void:
	for y in range(0, 448, 4):
		var height_ratio := float(y) / 448.0
		draw_rect(Rect2(0, y, 1280, 4), SKY_TOP.lerp(SKY_BOTTOM, pow(height_ratio, 1.5)))
	for i in range(70):
		var x := 15 + posmod(i * 6397, 1241)
		var y := 13 + posmod(i * 1999, 382)
		var intensity := 0.16 + 0.25 * (sin(elapsed * 1.1 + i) + 1.0)
		var width := 2.0 if i % 7 == 0 else 1.0
		draw_rect(Rect2(x, y, width, 1), Color(0.93, 0.76, 1.0, intensity))

func _draw_sun() -> void:
	var center := Vector2(939, 272)
	var glow := 0.009 + sin(elapsed * 1.4) * 0.002
	for radius in range(275, 172, -5):
		draw_circle(center, radius, Color(1.0, 0.23, 0.53, glow))
	for y in range(-166, 166, 2):
		if y > 14 and posmod(y - 14, 17) < 2 + int(y * 0.044):
			continue
		var half_width := sqrt(166.0 * 166.0 - float(y * y))
		var color := SUN_TOP.lerp(SUN_BOTTOM, (y + 166.0) / 332.0)
		draw_rect(Rect2(center.x - half_width, center.y + y, half_width * 2.0, 2), color)

func _draw_city() -> void:
	for i in 20:
		var x := i * 64
		var height := 18 + posmod(i * 31, 68)
		draw_rect(Rect2(x, HORIZON - height, 60, height), Color("#38254e"))
	for building in SKYLINE:
		var base := Rect2(building.x, building.y, building.z, HORIZON - building.y)
		draw_rect(base, Color("#171530"))
		draw_rect(Rect2(base.position, Vector2(base.size.x, 2)), Color("#b271a2"))
		draw_rect(Rect2(base.position + Vector2(base.size.x - 7, 4), Vector2(7, base.size.y - 4)), Color("#242047"))
		draw_rect(Rect2(base.position + Vector2(12, -building.w), Vector2(3, building.w)), Color("#211a37"))
		for wy in range(building.y + 12, int(HORIZON) - 7, 12):
			for wx in range(building.x + 7, building.x + building.z - 9, 10):
				if posmod(wy * 7 + wx * 11, 19) < 10:
					var light := Color("#fd9d9a") if posmod(wx + wy, 5) == 0 else Color("#835286")
					draw_rect(Rect2(wx, wy, 4, 3), light)

func _draw_grid() -> void:
	draw_rect(Rect2(0, HORIZON, 1280, 276), Color("#15102d"))
	for y in range(int(HORIZON), 720, 6):
		var depth := (y - HORIZON) / 276.0
		draw_rect(Rect2(0, y, 1280, 6), Color("#20143c").lerp(Color("#100c22"), depth))
	var horizon_pulse := 0.5 + 0.12 * sin(elapsed * 1.7)
	draw_line(Vector2(0, HORIZON), Vector2(1280, HORIZON), Color(1.0, 0.38, 0.75, horizon_pulse), 2.0)
	for x in range(-1210, 3090, 154):
		draw_line(VANISHING_POINT, Vector2(x, 720), Color(0.40, 0.95, 1.0, 0.24), 1.1, true)
	for i in 16:
		var phase := fposmod(float(i) / 16.0 + elapsed * 0.15, 1.0)
		var y := HORIZON + phase * phase * (720.0 - HORIZON)
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.94, 0.29, 0.73, phase * 0.50), 1.0, true)

func _draw_palms() -> void:
	_draw_palm(Vector2(1209, 599), Vector2(1131, 221), 1.0, Color("#130e29"))
	_draw_palm(Vector2(660, 481), Vector2(713, 293), 0.60, Color("#271739"))

func _draw_palm(base: Vector2, top: Vector2, scale_factor: float, color: Color) -> void:
	var bend := base.lerp(top, 0.48) + Vector2(-15, 6) * scale_factor
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-10, 0) * scale_factor, bend + Vector2(-7, 0) * scale_factor,
		top + Vector2(-3, 0) * scale_factor, top + Vector2(6, 0) * scale_factor,
		bend + Vector2(6, 0) * scale_factor, base + Vector2(15, 0) * scale_factor,
	]), color)
	for offset in [Vector2(-118, 43), Vector2(-103, -37), Vector2(-42, -65), Vector2(48, -60), Vector2(109, -30), Vector2(115, 33), Vector2(73, 70)]:
		var tip: Vector2 = top + offset * scale_factor
		var normal := (tip - top).normalized().orthogonal()
		if normal.y > 0.0:
			normal = -normal
		draw_colored_polygon(PackedVector2Array([
			top,
			top.lerp(tip, 0.28) + normal * 25.0 * scale_factor,
			top.lerp(tip, 0.61) + normal * 21.0 * scale_factor,
			tip,
			top.lerp(tip, 0.61) + normal * 9.0 * scale_factor,
			top.lerp(tip, 0.28) + normal * 8.0 * scale_factor,
		]), color)

func _draw_shade() -> void:
	for x in range(0, 752, 8):
		var darkness := 0.84 * pow(1.0 - float(x) / 752.0, 0.85)
		draw_rect(Rect2(x, 0, 8, 720), Color(0.039, 0.023, 0.086, darkness))
	for y in range(0, 720, 4):
		draw_rect(Rect2(0, y, 1280, 1), Color(0.05, 0.02, 0.13, 0.18))
	draw_rect(Rect2(24, 23, 1232, 674), Color(0.98, 0.55, 0.84, 0.35), false, 1.0)
	draw_line(Vector2(24, 23), Vector2(212, 23), Color("#f58bcd"), 2.0)
	draw_line(Vector2(1099, 697), Vector2(1256, 697), Color("#75e9ec"), 2.0)
