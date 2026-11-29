extends Node2D

const WarehouseGuard = preload("res://scripts/warehouse_guard.gd")

const MAP_BOUNDS := Rect2(-1000, -700, 2000, 1400)
const CHECKPOINTS: Array[Vector2] = [
	Vector2(0, 0), Vector2(-519, -466), Vector2(562, -464),
	Vector2(569, 462), Vector2(-540, 624),
]
const DESTINATIONS: Array[String] = [
	"Главный проход", "Зона приёмки", "Офис", "Грузовой склад", "Погрузочная рампа",
]

@onready var player: CharacterBody2D = $Player
@onready var hud = $HUD
@onready var camera: Camera2D = $Player/Camera2D

var guards: Array[WarehouseGuard] = []

var checkpoint := 0
var spawn_position := Vector2.ZERO
var marker_time := 0.0
var has_started := false

func _ready() -> void:
	spawn_position = player.position
	for node in $Guards.get_children():
		guards.append(node as WarehouseGuard)
	var navigation := _build_guard_navigation()
	for guard in guards:
		guard.setup(player, navigation)
		guard.caught_player.connect(_on_player_caught)
	hud.setup(MAP_BOUNDS, _map_geometry(), CHECKPOINTS)
	hud.start_requested.connect(_start)
	hud.resume_requested.connect(_resume)
	hud.restart_requested.connect(_restart)
	hud.quit_requested.connect(get_tree().quit)
	hud.pause_requested.connect(_pause)
	hud.set_route(0, DESTINATIONS[0])
	hud.set_player(player.position)
	get_tree().paused = true
	hud.show_title()

func _process(delta: float) -> void:
	if not has_started:
		return
	marker_time += delta
	var under_pursuit := false
	for guard in guards:
		under_pursuit = under_pursuit or guard.is_alert
	hud.set_guard_alert(under_pursuit)
	hud.set_player(player.position)
	if checkpoint < CHECKPOINTS.size() and player.position.distance_to(CHECKPOINTS[checkpoint]) < 45.0:
		checkpoint += 1
		if checkpoint == CHECKPOINTS.size():
			queue_redraw()
			get_tree().paused = true
			hud.show_complete()
			return
		hud.set_route(checkpoint, DESTINATIONS[checkpoint])
	queue_redraw()

func _draw() -> void:
	if not has_started or checkpoint >= CHECKPOINTS.size():
		return
	var target := CHECKPOINTS[checkpoint]
	var pink := Color("#ff8bb1") if checkpoint == CHECKPOINTS.size() - 1 else Color("#92f5de")
	var wave := fposmod(marker_time * 0.8, 1.0)
	draw_circle(target, 35, Color(pink, 0.12))
	draw_arc(target, 25.0 + wave * 24.0, 0.0, TAU, 40, Color(pink, (1.0 - wave) * 0.57), 2.0, true)
	draw_arc(target, 34.0, 0.0, TAU, 40, pink, 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		target + Vector2(0, -9), target + Vector2(9, 0),
		target + Vector2(0, 9), target + Vector2(-9, 0),
	]), pink)

func _map_geometry() -> Array[Rect2]:
	var walls: Array[Rect2] = []
	for node in $Walls.get_children():
		var body := node as StaticBody2D
		var collider := body.get_node("CollisionShape2D") as CollisionShape2D
		var shape := collider.shape as RectangleShape2D
		walls.append(Rect2(body.position - shape.size / 2, shape.size))
	return walls

func _build_guard_navigation() -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.cell_size = Vector2(24, 24)
	var start := Vector2i((MAP_BOUNDS.position / grid.cell_size).ceil())
	var end := Vector2i((MAP_BOUNDS.end / grid.cell_size).floor()) + Vector2i.ONE
	grid.region = Rect2i(start, end - start)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for group in [$Walls, $Cover]:
		for body in group.get_children():
			var collider := body.get_node("CollisionShape2D") as CollisionShape2D
			var area := collider.shape.get_rect().grow(15.0)
			area.position += collider.global_position
			var first := Vector2i((area.position / grid.cell_size).ceil()).max(start)
			var last := Vector2i((area.end / grid.cell_size).floor()).min(end - Vector2i.ONE)
			for y in range(first.y, last.y + 1):
				for x in range(first.x, last.x + 1):
					grid.set_point_solid(Vector2i(x, y))
	return grid

func _on_player_caught() -> void:
	if get_tree().paused or checkpoint == CHECKPOINTS.size():
		return
	get_tree().paused = true
	hud.set_player(player.position)
	hud.show_caught()

func _start() -> void:
	has_started = true
	camera.reset_smoothing()
	_resume()

func _pause() -> void:
	if has_started and checkpoint < CHECKPOINTS.size():
		get_tree().paused = true
		hud.show_pause()

func _resume() -> void:
	hud.show_play()
	get_tree().paused = false

func _restart() -> void:
	for guard in guards:
		guard.reset_guard()
	hud.set_guard_alert(false)
	checkpoint = 0
	marker_time = 0.0
	player.position = spawn_position
	player.velocity = Vector2.ZERO
	camera.force_update_scroll()
	camera.reset_smoothing()
	hud.set_player(player.position)
	hud.set_route(0, DESTINATIONS[0])
	_start()
