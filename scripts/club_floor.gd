@tool
extends Node2D

const BOUNDS := Rect2(-1200, -744, 2400, 1728)
const STREET := Rect2(-1176, 744, 720, 216)
const FRONT_DOOR := Rect2(-1124, 720, 172, 24)
const PASSAGES: Array[Rect2] = [
	Rect2(-456, -555, 24, 136), Rect2(-456, -126, 24, 136),
	Rect2(-456, 224, 24, 136), Rect2(-456, 510, 24, 140),
	Rect2(432, -590, 24, 138), Rect2(432, -202, 24, 136),
	Rect2(432, 134, 24, 136), Rect2(432, 498, 24, 136),
	Rect2(-985, -172, 140, 24), Rect2(-670, -172, 140, 24),
	Rect2(-1088, 408, 140, 24), Rect2(-720, 408, 140, 24),
	Rect2(-352, 446, 140, 24), Rect2(180, 446, 140, 24),
	Rect2(545, -52, 140, 24), Rect2(942, -52, 140, 24),
	Rect2(670, 376, 140, 24), Rect2(980, 376, 140, 24),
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

var beat := 0.0
var light_step := 0
var exit_open := false

func _process(delta: float) -> void:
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
	_wall_light(Vector2(-915, 717), PINK, PI)
	_wall_light(Vector2(-616, 717), TEAL, PI)
	_direction_mark(Vector2(-497, 579), TEAL)

	_parquet(ROOMS[1], Color("#9b5b69"), Color("#75445d"))
	_floor_border(ROOMS[1], Color("#643b5d"), Color("#d989a0"))
	_carpet(Rect2(-731, 169, 237, 207), Color("#813e66"), Color("#cd7194"))
	_carpet(Rect2(-1110, 184, 155, 181), Color("#6c3658"), Color("#c47b89"))
	_wall_light(Vector2(-1160, 119), AMBER, -PI * 0.5)
	_wall_light(Vector2(-493, 90), PINK, PI * 0.5)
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
	_wall_light(Vector2(-1154, 748), PINK, 0.0, 22.0)
	_wall_light(Vector2(-914, 748), TEAL)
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
	_carpet(Rect2(-1138, -683, 325, 280), Color("#65476f"), Color("#ba74a1"))
	_carpet(Rect2(-761, -678, 251, 242), Color("#783d72"), Color("#d282ba"))
	_wall_light(Vector2(-979, -703), PINK)
	_wall_light(Vector2(-640, -699), TEAL)
	_wall_light(Vector2(-1158, -261), TEAL, -PI * 0.5)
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
	var stage := Rect2(-264, -639, 532, 196)
	draw_rect(stage, INK)
	draw_rect(stage.grow(-5), Color("#5e3975"))
	_rim(stage.grow(-5), PINK)
	_wall_light(Vector2(-416, -616), TEAL, -PI * 0.5)
	_wall_light(Vector2(416, -351), PINK, PI * 0.5)
	_wall_light(Vector2(-153, -443), PINK)
	_wall_light(Vector2(154, -443), TEAL)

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
	_wall_light(Vector2(1139, 524), TEAL, PI * 0.5)
	for at in [Vector2(522, 512), Vector2(796, 491), Vector2(682, 172), Vector2(927, 49)]:
		_spill(at, Color("#3a485e"))

func _vip() -> void:
	_parquet(ROOMS[5], Color("#805877"), Color("#654564"))
	_floor_border(ROOMS[5], Color("#623951"), Color("#dc88ab"))
	_carpet(Rect2(473, -697, 304, 313), Color("#8d416b"), Color("#dc83aa"))
	_carpet(Rect2(858, -689, 295, 304), Color("#8c444f"), Color("#df9b96"))
	_carpet(Rect2(533, -305, 510, 207), Color("#683462"), Color("#bb6a9c"))
	_wall_light(Vector2(690, -701), AMBER)
	_wall_light(Vector2(1007, -703), PINK)
	_wall_light(Vector2(1159, -195), PINK, PI * 0.5)
	_direction_mark(Vector2(506, -133), PINK)

func _tile_floor(area: Rect2, base: Color, seam: Color, tile: int) -> void:
	draw_rect(area, seam)
	for y in range(int(area.position.y), int(area.end.y), tile):
		for x in range(int(area.position.x), int(area.end.x), tile):
			var tone := base.lightened(0.04) if posmod(x * 7 + y * 11, 5) == 0 else base
			draw_rect(Rect2(x, y, minf(tile - 2, area.end.x - x), minf(tile - 2, area.end.y - y)), tone)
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
			if board.size.x > 45.0 and board.size.y > 8.0:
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
