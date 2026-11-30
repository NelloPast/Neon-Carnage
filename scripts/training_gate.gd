@tool
extends StaticBody2D

const INK := Color("#251d33")
const STEEL := Color("#675b76")
const AMBER := Color("#efb46c")
const GREEN := Color("#99dec1")

var is_open := false

func set_open(value: bool) -> void:
	is_open = value
	$CollisionShape2D.set_deferred("disabled", value)
	queue_redraw()

func _draw() -> void:
	if not is_open:
		draw_rect(Rect2(-9, -54, 24, 115), Color("#281f32", 0.42))
		draw_rect(Rect2(-11, -58, 22, 116), INK)
		draw_rect(Rect2(-8, -55, 16, 110), STEEL)
		for y in range(-51, 51, 9):
			draw_rect(Rect2(-7, y, 14, 2), Color("#43384c"))
			draw_rect(Rect2(-7, y + 2, 13, 1), Color("#8e7c91"))
		draw_rect(Rect2(-8, -4, 16, 10), Color("#524259"))
		draw_rect(Rect2(-5, -2, 10, 2), AMBER)
	for end_y in [-61, 48]:
		var at := Vector2(-16, end_y)
		draw_rect(Rect2(at, Vector2(32, 13)), INK)
		draw_rect(Rect2(at + Vector2(2, 2), Vector2(28, 8)), STEEL)
		draw_rect(Rect2(at + Vector2(4, 3), Vector2(24, 2)), AMBER)
		for x in [-10, 8]:
			draw_rect(Rect2(x, end_y + 7, 2, 2), INK)
		draw_rect(Rect2(-4, end_y + 6, 8, 4), GREEN if is_open else Color("#f18299"))
	if is_open:
		for x in [-10, 2]:
			for y in range(-6, 7, 2):
				draw_rect(Rect2(x + 6 - absi(y), y, 4, 2), GREEN)
