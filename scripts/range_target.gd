@tool
extends StaticBody2D

signal hit(target: StaticBody2D)

const Sound = preload("res://scripts/warehouse_sound.gd")
const INK := Color("#302138")
const RED := Color("#ef8985")
const GREEN := Color("#a4dbad")
const BOARD := Color("#dfbf8d")

@export var number: int = 1
@export var travel := 0.0
@onready var start := position
var elapsed := 0.0
var active := false
var knocked_down := false
var pulse := 0.0

func _ready() -> void:
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	elapsed += delta
	position.y = start.y + roundf(travel * sin(elapsed * (1.3 if number == 1 else -1.6)))

func reset() -> void:
	set_physics_process(false)
	elapsed = 0.0
	position = start
	pulse = 0.0
	knocked_down = false
	active = false
	collision_layer = 4
	queue_redraw()

func set_active(enabled: bool) -> void:
	active = enabled
	set_physics_process(enabled and travel > 0.0 and not knocked_down)
	queue_redraw()

func receive_shot() -> bool:
	if not active or knocked_down:
		return false
	knocked_down = true
	set_physics_process(false)
	pulse = 0.36
	Sound.play(self, Sound.Cue.TARGET)
	set_deferred("collision_layer", 0)
	queue_redraw()
	hit.emit(self)
	return true

func _process(delta: float) -> void:
	if pulse > 0.0:
		pulse = maxf(pulse - delta, 0.0)
		queue_redraw()

func _draw() -> void:
	var tint := GREEN if knocked_down else (RED if active else Color("#b69a8d"))
	draw_rect(Rect2(-18, 13, 46, 14), Color("#282135", 0.42))
	draw_rect(Rect2(-22, 15, 44, 9), INK)
	draw_rect(Rect2(-20, 17, 40, 4), Color("#8d7f93"))
	for x in [-16, 13]:
		draw_rect(Rect2(x, 18, 3, 2), INK)
	if knocked_down:
		draw_rect(Rect2(-14, 1, 28, 14), INK)
		draw_rect(Rect2(-12, 3, 24, 11), Color("#8a7591"))
		draw_rect(Rect2(-8, 5, 16, 2), Color("#ab8c9d"))
		draw_rect(Rect2(-3, 8, 6, 4), tint)
	else:
		_plate(20, INK)
		_plate(18, Color("#ab817b"))
		_plate(16, BOARD)
		_plate(11, tint.darkened(0.15))
		_plate(8, BOARD)
		_plate(4, tint)
		draw_rect(Rect2(-10, -15, 13, 2), Color("#f0d4a0"))
		draw_rect(Rect2(-13, 10, 5, 2), Color("#aa827c"))

	var tag := Rect2(-12, -34, 24, 12)
	draw_rect(tag, INK)
	draw_rect(Rect2(-10, -33, 20, 9), Color("#635169"))
	draw_rect(Rect2(6, -31, 2, 4), tint)
	draw_string(ThemeDB.fallback_font, Vector2(-8, -25), str(number), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#e9cca0"))
	if pulse > 0.0:
		var distance := roundf(18.0 + 25.0 * (1.0 - pulse / 0.36))
		for direction in [Vector2(1, -0.5), Vector2(-1, -0.34), Vector2(0.1, 1)]:
			draw_rect(Rect2((direction * distance).round(), Vector2(3, 2)), Color(tint, pulse / 0.36))

func _plate(radius: int, color: Color) -> void:
	var cut := roundi(radius * 0.56)
	var points := PackedVector2Array([
		Vector2(-cut, -radius), Vector2(cut, -radius), Vector2(radius, -cut), Vector2(radius, cut),
		Vector2(cut, radius), Vector2(-cut, radius), Vector2(-radius, cut), Vector2(-radius, -cut),
	])
	draw_colored_polygon(points, color)
