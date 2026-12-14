@tool
extends Node2D

const BOUNDS := Rect2(-1200, -744, 2400, 1728)
const STREET := Rect2(-1176, 744, 720, 216)
const FRONT_DOOR := Rect2(-1124, 720, 172, 24)
const PASSAGES: Array[Rect2] = [
	Rect2(-456, -576, 24, 144),
	Rect2(-456, -132, 24, 144),
	Rect2(-456, 168, 24, 144),
	Rect2(-456, 504, 24, 144),
	Rect2(432, -576, 24, 144),
	Rect2(432, -216, 24, 144),
	Rect2(432, 168, 24, 144),
	Rect2(432, 504, 24, 144),
	Rect2(-1080, -172, 144, 24),
	Rect2(-696, -172, 144, 24),
	Rect2(-1080, 408, 144, 24),
	Rect2(-696, 408, 144, 24),
	Rect2(-336, 446, 144, 24),
	Rect2(192, 446, 144, 24),
	Rect2(552, -52, 144, 24),
	Rect2(936, -52, 144, 24),
	Rect2(552, 376, 144, 24),
	Rect2(936, 376, 144, 24),
	FRONT_DOOR,
]
const ROOMS: Array[Rect2] = [
	Rect2(-1176, 432, 720, 288),
	Rect2(-1176, -148, 720, 556),
	Rect2(-1176, -720, 720, 548),
	Rect2(-432, -720, 864, 1166),
	Rect2(-432, 470, 864, 250),
	Rect2(456, -720, 720, 668),
	Rect2(456, -28, 720, 404),
	Rect2(456, 400, 720, 320),
	STREET,
]
const EXIT := Vector2(1088, 661)
const DANCE := Rect2(-336, -205, 672, 630)
const INK := Color("#251833")
const TEAL := Color("#66ffe2")
const PINK := Color("#ff72bd")
const AMBER := Color("#ffc074")

const NO_TILE := Vector2i(-1, -1)
var dancer := NO_TILE
var ripple := NO_TILE
var ripple_time := 0.0

func pulse_tiles(at: Vector2) -> void:
	ripple = Vector2i((at - DANCE.position) / 42.0)
	ripple_time = 0.48
	queue_redraw()

func reset_lights() -> void:
	dancer = NO_TILE
	ripple_time = 0.0
	queue_redraw()

func track_dancer(at: Vector2) -> void:
	var tile := Vector2i((at - DANCE.position) / 42.0) if DANCE.has_point(at) else NO_TILE
	if tile != dancer:
		dancer = tile
		queue_redraw()

var beat := 0.0
var light_step := 0
var exit_open := false

func _process(delta: float) -> void:
	if ripple_time > 0.0:
		ripple_time = maxf(0.0, ripple_time - delta)
		queue_redraw()
	beat += delta
	if beat >= 0.18:
		beat -= 0.18
		light_step = (light_step + 1) % 12
		queue_redraw()

func set_exit_open(enabled: bool) -> void:
	exit_open = enabled
	queue_redraw()

func _draw() -> void:
	draw_rect(BOUNDS.grow(110), Color("#181229"))
	draw_rect(BOUNDS.grow(21), Color("#302043"))
	draw_rect(BOUNDS, Color("#4b315e"))
	_entrance_and_bar()
	_lounge()
	_dance()
	_service()
	_vip()
	_street()
	for passage in PASSAGES:
		if passage != FRONT_DOOR:
			_threshold(passage)
	_front_door()
	_exit()

func _entrance_and_bar() -> void:
	_tile_floor(ROOMS[0], Color("#584866"), Color("#463752"), 48)
	_carpet(Rect2(-1150, 529, 416, 168), Color("#85395f"), Color("#e77f9d"))
	_wall_light(Vector2(-888, 710), PINK, PI)
	_wall_light(Vector2(-696, 710), TEAL, PI)
	_direction_mark(Vector2(-497, 576), TEAL)

	_parquet(ROOMS[1], Color("#9b5b69"), Color("#75445d"))
	_floor_border(ROOMS[1], Color("#643b5d"), Color("#d989a0"))
	_carpet(Rect2(-731, 169, 237, 207), Color("#813e66"), Color("#cd7194"))
	_carpet(Rect2(-1110, 184, 155, 181), Color("#6c3658"), Color("#c47b89"))
	_wall_light(Vector2(-1160, 119), AMBER, -PI * 0.5)
	_wall_light(Vector2(-468, 90), PINK, PI * 0.5)
	_wall_light(Vector2(-832, 398), PINK, PI)
	_spill(Vector2(-846, 60), Color("#774454"))
	_spill(Vector2(-820, 323), Color("#774454"))

func _street() -> void:
	draw_rect(Rect2(-444, 744, 1620, 240), Color("#292138"))
	draw_rect(STREET, Color("#403749"))
	_tile_floor(Rect2(-1176, 744, 720, 61), Color("#726278"), Color("#5d4c67"), 36)
	_tile_floor(Rect2(-1176, 932, 720, 28), Color("#63566b"), Color("#524358"), 38)
	draw_rect(Rect2(-1176, 803, 720, 5), Color("#8c7883"))
	draw_rect(Rect2(-1176, 808, 720, 3), Color("#332a40"))
	draw_rect(Rect2(-1176, 929, 720, 3), Color("#826f80"))
	for x in range(-1155, -485, 95):
		draw_rect(Rect2(x, 907, 48, 3), Color("#a58e82"))
		draw_rect(Rect2(x + 4, 908, 21, 1), Color("#c4a58c"))
	for x in [-1113, -955, -622]:
		draw_rect(Rect2(x, 827, 34, 3), Color("#594657"))
		draw_rect(Rect2(x + 6, 832, 21, 2), Color("#634d64"))
	_wall_light(Vector2(-1150, 752), PINK, 0.0, 26.0)
	_wall_light(Vector2(-900, 752), TEAL)
	_wall_light(Vector2(-563, 951), AMBER, PI)
	draw_rect(Rect2(-713, 810, 119, 2), Color("#7d6a80"))
	draw_rect(Rect2(-713, 810, 2, 101), Color("#7d6a80"))

func _front_door() -> void:
	draw_rect(FRONT_DOOR, Color("#625269"))
	draw_rect(Rect2(FRONT_DOOR.position, Vector2(FRONT_DOOR.size.x, 3)), Color("#473950"))
	draw_rect(Rect2(FRONT_DOOR.position.x, FRONT_DOOR.end.y - 3, FRONT_DOOR.size.x, 3), Color("#887286"))
	for x in [FRONT_DOOR.position.x, FRONT_DOOR.end.x - 6.0]:
		draw_rect(Rect2(x, FRONT_DOOR.position.y, 6, FRONT_DOOR.size.y), INK)
		draw_rect(Rect2(x + 2, FRONT_DOOR.position.y + 3, 2, FRONT_DOOR.size.y - 6), Color("#aa809d"))

func _lounge() -> void:
	_tile_floor(ROOMS[2], Color("#49496e"), Color("#3d395c"), 58)
	_floor_border(ROOMS[2], Color("#45365b"), Color("#9b75a5"))
	_carpet(Rect2(-1152, -684, 288, 252), Color("#65476f"), Color("#ba74a1"))
	_carpet(Rect2(-768, -684, 288, 252), Color("#783d72"), Color("#d282ba"))
	_wall_light(Vector2(-1008, -699), PINK)
	_wall_light(Vector2(-624, -699), TEAL)
	_wall_light(Vector2(-1164, -360), TEAL, -PI * 0.5)
	_inlay(Vector2(-805, -362), Color("#a080a2"))

func _dance() -> void:
	_tile_floor(ROOMS[3], Color("#4e4677"), Color("#413a65"), 72)
	_floor_border(ROOMS[3], Color("#453357"), Color("#9c76b7"))
	draw_rect(DANCE.grow(10), INK)
	draw_rect(DANCE.grow(6), Color("#a16bc5"))
	draw_rect(DANCE, Color("#362950"))
	for y in 15:
		for x in 16:
			var at := DANCE.position + Vector2(x, y) * 42.0
			var glow := posmod(x * 2 + y - light_step, 12)
			var tile := Color("#4a758d") if (x + y) % 2 == 0 else Color("#79528a")
			if glow < 3:
				var light := TEAL if (x + y) % 2 == 0 else PINK
				tile = tile.lerp(light, [0.42, 0.23, 0.09][glow])
			draw_rect(Rect2(at + Vector2(2, 2), Vector2(38, 38)), tile)
			draw_rect(Rect2(at + Vector2(2, 2), Vector2(38, 2)), tile.lightened(0.25))
			if ripple_time > 0.0:
				var radius := (0.48 - ripple_time) * 11.0
				var ring := absf(Vector2i(x, y).distance_to(ripple) - radius)
				if ring < 0.8:
					draw_rect(Rect2(at + Vector2(2, 2), Vector2(38, 38)), Color(PINK, ripple_time * (0.8 - ring)))
			if dancer != NO_TILE:
				var distance := absi(dancer.x - x) + absi(dancer.y - y)
				if distance < 2:
					draw_rect(Rect2(at + Vector2(3, 3), Vector2(36, 36)), Color(TEAL, 0.85 if distance == 0 else 0.32), 3)
	_dance_details()
	var stage := Rect2(-264, -648, 528, 216)
	draw_rect(stage, INK)
	draw_rect(stage.grow(-5), Color("#5e3975"))
	_rim(stage.grow(-5), PINK)
	draw_rect(Rect2(-192, -506, 384, 60), INK)
	for i in 30:
		var wave := sin(i * 0.74 + light_step * TAU / 12.0)
		var accent := cos(i * 1.38 - light_step * TAU / 6.0)
		var height := clampi(roundi(3.5 + 1.7 * wave + accent), 1, 6)
		for j in height:
			var tint := TEAL if j < 3 else (PINK if j < 5 else AMBER)
			draw_rect(Rect2(-178 + i * 12, -458 - j * 8, 8, 5), tint)
	for side in [-1, 1]:
		var start := Vector2(side * 156, -432)
		var drift := 96.0 * sin(light_step * TAU / 12.0)
		var end := Vector2(side * (156 + drift), -216)
		var spread := Vector2(63, 0)
		draw_colored_polygon(PackedVector2Array([start, end - spread, end + spread]), Color(PINK if side < 0 else TEAL, 0.13))
	_wall_light(Vector2(-420, -616), TEAL, -PI * 0.5)
	_wall_light(Vector2(420, -351), PINK, PI * 0.5)
	_wall_light(Vector2(-156, -432), PINK)
	_wall_light(Vector2(156, -432), TEAL)

func _dance_details() -> void:
	for side in [-1, 1]:
		var color := PINK if side < 0 else TEAL
		var booth := Rect2(Vector2(210 * side, 110 - 176 * side) - Vector2(90, 92), Vector2(180, 184))
		draw_rect(booth, INK)
		draw_rect(booth.grow(-4), Color("#482749") if side < 0 else Color("#204054"))
		draw_rect(booth.grow(-8), color, false, 2)
		for i in 5:
			_inlay(booth.position + Vector2(26 + 32 * i, 92), Color(color, 0.32))
		for i in 14:
			var brightness := 0.85 if posmod(i - light_step, 6) < 2 else 0.24
			draw_rect(Rect2(318 * side - 3, -180 + i * 42, 6, 27), Color(color, brightness))
	var center := Vector2(0, 110)
	for radius in [84, 72]:
		var diamond := PackedVector2Array()
		for p in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
			diamond.append(center + p * radius)
		draw_polyline(diamond, Color(INK, 0.65), 8)
		draw_polyline(diamond, Color(TEAL if radius == 84 else PINK, 0.72), 3)
	var bolt := PackedVector2Array([Vector2(12,-44), Vector2(-26,6), Vector2(-5,6), Vector2(-12,44), Vector2(26,-6), Vector2(5,-6)])
	draw_set_transform(center)
	draw_colored_polygon(bolt, Color(AMBER, 0.85))
	draw_set_transform(Vector2.ZERO)

func _service() -> void:
	_tile_floor(ROOMS[4], Color("#436976"), Color("#385263"), 48)
	_tile_floor(ROOMS[6], Color("#4a687d"), Color("#465364"), 52)
	_tile_floor(ROOMS[7], Color("#4c536c"), Color("#3e465f"), 54)
	for x in range(-402, 412, 25):
		draw_rect(Rect2(x, 572, 14, 3), Color("#a5c5b7"))
	_wall_light(Vector2(-8, 704), TEAL, PI)
	_wall_light(Vector2(117, 477), PINK)
	_wall_light(Vector2(1157, 264), TEAL, PI * 0.5)
	_wall_light(Vector2(803, 700), PINK, PI)
	_wall_light(Vector2(1164, 642), TEAL, PI * 0.5)
	for at in [Vector2(522, 512), Vector2(796, 491), Vector2(682, 172), Vector2(927, 49)]:
		_spill(at, Color("#3a485e"))

func _vip() -> void:
	_parquet(ROOMS[5], Color("#805877"), Color("#654564"))
	_floor_border(ROOMS[5], Color("#623951"), Color("#dc88ab"))
	_carpet(Rect2(480, -684, 288, 252), Color("#8d416b"), Color("#dc83aa"))
	_carpet(Rect2(864, -684, 288, 252), Color("#8c444f"), Color("#df9b96"))
	_carpet(Rect2(504, -312, 624, 168), Color("#683462"), Color("#bb6a9c"))
	_wall_light(Vector2(624, -699), AMBER)
	_wall_light(Vector2(1008, -699), PINK)
	_wall_light(Vector2(1164, -144), PINK, PI * 0.5)
	_direction_mark(Vector2(506, -144), PINK)

func _tile_floor(area: Rect2, base: Color, seam: Color, tile: int) -> void:
	draw_rect(area, seam)
	var grid := (area.size / tile).round().max(Vector2.ONE)
	for row in int(grid.y):
		for col in int(grid.x):
			var start := (area.size * Vector2(col, row) / grid).round()
			var end := (area.size * Vector2(col + 1, row + 1) / grid).round()
			var tone := base.lightened(0.04) if posmod(col * 7 + row * 11, 5) == 0 else base
			draw_rect(Rect2(area.position + start + Vector2.ONE, end - start - Vector2(2, 2)), tone)

func _parquet(area: Rect2, wood: Color, seam: Color) -> void:
	draw_rect(area, seam)
	for y in range(int(area.position.y), int(area.end.y), 22):
		var row := floori((y - area.position.y) / 22.0)
		var offset := posmod(row * 39, 114)
		for x in range(int(area.position.x) - offset, int(area.end.x), 114):
			var left := maxf(x, area.position.x)
			var right := minf(x + 112, area.end.x)
			var tone := wood if (row + x) % 3 == 0 else wood.darkened(0.06)
			var board := Rect2(left, y, right - left, minf(21, area.end.y - y))
			draw_rect(board, tone)
			if board.size.x > 45.0 and board.size.y >= 17.0:
				draw_rect(Rect2(left + 8, y + 3, 21, 1), tone.lightened(0.15))
				draw_rect(Rect2(right - 31, y + 15, 25, 1), seam)

func _floor_border(area: Rect2, edge: Color, highlight: Color) -> void:
	draw_rect(area.grow(-3), edge, false, 5)
	draw_rect(area.grow(-10), Color(highlight, 0.44), false, 2)

func _carpet(area: Rect2, base: Color, edge: Color) -> void:
	draw_rect(area, INK)
	draw_rect(area.grow(-3), base)
	draw_rect(area.grow(-10), edge, false, 2)
	draw_rect(area.grow(-17), base.darkened(0.20), false, 2)
	for y in range(int(area.position.y) + 32, int(area.end.y) - 25, 44):
		for x in range(int(area.position.x) + 29, int(area.end.x) - 25, 44):
			_inlay(Vector2(x, y), base.lightened(0.13))

func _inlay(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.x - 7, at.y - 1, 15, 3), color)
	draw_rect(Rect2(at.x - 1, at.y - 7, 3, 15), color)
	draw_rect(Rect2(at.x - 3, at.y - 3, 7, 7), color)

func _rim(area: Rect2, color: Color) -> void:
	draw_rect(area, color, false, 2)
	draw_rect(Rect2(area.position + Vector2(9, 6), Vector2(area.size.x - 18, 2)), color.lightened(0.36))

func _wall_light(at: Vector2, tint: Color, rotation_angle := 0.0, left_extent := INF) -> void:
	draw_set_transform(at, rotation_angle)
	for band in 8:
		var width := 29 + band * 5
		var left := minf(width, left_extent)
		draw_rect(Rect2(-left, 5 + band * 9, width + left, 9), Color(tint, 0.40 - band * 0.048))
	draw_rect(Rect2(-28, -5, 56, 10), INK)
	draw_rect(Rect2(-24, -2, 48, 4), tint)
	draw_rect(Rect2(-17, -1, 34, 2), tint.lightened(0.40))
	draw_set_transform(Vector2.ZERO)

func _spill(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at, Vector2(19, 3)), color)
	draw_rect(Rect2(at + Vector2(-5, 3), Vector2(34, 3)), color)
	draw_rect(Rect2(at + Vector2(3, 6), Vector2(14, 4)), color)

func _threshold(passage: Rect2) -> void:
	var horizontal := passage.size.x > passage.size.y
	var half_span := maxf(passage.size.x, passage.size.y) * 0.5
	draw_set_transform(passage.get_center(), PI * 0.5 if horizontal else 0.0)
	draw_rect(Rect2(-12, -half_span, 24, half_span * 2.0), Color("#5d4d70"))
	for y in [-half_span, half_span - 5.0]:
		draw_rect(Rect2(-20, y, 40, 5), INK)
		draw_rect(Rect2(-17, y + 2, 34, 1), TEAL)
	for y in [-32, 0, 32]:
		draw_rect(Rect2(-8, y, 16, 2), Color(TEAL, 0.28))
	draw_set_transform(Vector2.ZERO)

func _direction_mark(at: Vector2, tint: Color) -> void:
	for x in [-10, 4]:
		for y in range(-8, 9, 2):
			draw_rect(Rect2(at + Vector2(x + 8 - absi(y), y), Vector2(4, 2)), Color(tint, 0.71))

func _exit() -> void:
	var at := EXIT
	var tint := Color("#8debb0") if exit_open else Color("#dd7e96")
	draw_rect(Rect2(at + Vector2(-38, 16), Vector2(76, 33)), INK)
	draw_rect(Rect2(at + Vector2(-34, 20), Vector2(68, 23)), Color("#55576c"))
	draw_rect(Rect2(at + Vector2(-29, 23), Vector2(58, 4)), tint)
	draw_rect(Rect2(at - Vector2(30, 21), Vector2(60, 29)), Color(tint, 0.11 if exit_open else 0.04))
	if exit_open:
		draw_rect(Rect2(at - Vector2(3, 14), Vector2(6, 14)), tint)
		for row in 4:
			var width := 18 - row * 4
			draw_rect(Rect2(at.x - width * 0.5, at.y + row * 2, width, 2), tint)
