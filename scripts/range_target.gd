@tool
extends StaticBody2D

signal hit(target: StaticBody2D)

const PINK := Color("#e5767d")
const MINT := Color("#91d1af")

@export var number: int = 1
var active := false
var knocked_down := false
var pulse := 0.0

func reset() -> void:
	pulse = 0.0
	knocked_down = false
	active = false
	collision_layer = 4
	queue_redraw()

func set_active(enabled: bool) -> void:
	active = enabled
	queue_redraw()

func receive_shot() -> void:
	if not active or knocked_down:
		return
	knocked_down = true
	pulse = 0.36
	set_deferred("collision_layer", 0)
	queue_redraw()
	hit.emit(self)

func _process(delta: float) -> void:
	if pulse > 0.0:
		pulse = maxf(pulse - delta, 0.0)
		queue_redraw()

func _draw() -> void:
	var tint := MINT if knocked_down else (PINK if active else Color("#aa91a1"))
	var ink := Color("#392940")
	draw_rect(Rect2(-21, 9, 53, 22), Color(0.19, 0.10, 0.20, 0.35))
	draw_rect(Rect2(-24, 15, 48, 11), ink)
	draw_rect(Rect2(-20, 17, 40, 5), Color("#9a817a"))
	if knocked_down:
		draw_rect(Rect2(-14, 0, 28, 11), Color("#4d645e"))
		draw_rect(Rect2(-7, 4, 5, 3), tint)
		draw_rect(Rect2(-2, 7, 4, 3), tint)
		draw_rect(Rect2(2, 4, 3, 3), tint)
		draw_rect(Rect2(5, 1, 3, 3), tint)
	else:
		_plate(Vector2.ZERO, 20, ink)
		_plate(Vector2.ZERO, 16, Color("#e7c7a6"))
		_plate(Vector2.ZERO, 11, tint.darkened(0.29))
		_plate(Vector2.ZERO, 7, Color("#f5ddae"))
		_plate(Vector2.ZERO, 4, tint)
		draw_rect(Rect2(-12, -15, 12, 2), Color("#fff0ca"))
	if pulse > 0.0:
		var distance := 18.0 + 44.0 * (1.0 - pulse / 0.36)
		for direction in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
			var spark: Vector2 = direction * distance
			draw_rect(Rect2(spark.round(), Vector2(4, 4)), Color(tint, pulse / 0.36))
	draw_rect(Rect2(-17, -46, 34, 19), ink)
	draw_string(ThemeDB.fallback_font, Vector2(-17, -31), "%02d" % number, HORIZONTAL_ALIGNMENT_CENTER, 34, 14, tint)

func _plate(pos: Vector2, radius: int, color: Color) -> void:
	draw_rect(Rect2(pos + Vector2(-radius, -radius / 2.0), Vector2(radius * 2, radius)), color)
	draw_rect(Rect2(pos + Vector2(-radius / 2.0, -radius), Vector2(radius, radius * 2)), color)
	var shoulder := radius * 0.70
	draw_rect(Rect2(pos - Vector2(shoulder, shoulder), Vector2(shoulder * 2, shoulder * 2)), color)
