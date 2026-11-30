@tool
extends StaticBody2D

var is_open := false

func set_open(value: bool) -> void:
	is_open = value
	$CollisionShape2D.set_deferred("disabled", value)
	queue_redraw()

func _draw() -> void:
	var mint := Color("#addbbb")
	var amber := Color("#e5ad79")
	var tint := mint if is_open else amber
	if not is_open:
		draw_rect(Rect2(-11, -60, 22, 120), Color("#593c50"))
		for y in range(-54, 55, 12):
			draw_line(Vector2(-8, y + 4), Vector2(8, y - 4), tint, 2.0, true)
		draw_rect(Rect2(-11, -60, 22, 120), tint, false, 2.0)
	for end_y in [-59, 49]:
		draw_rect(Rect2(-15, end_y, 30, 9), tint)
	if is_open:
		draw_polyline(PackedVector2Array([Vector2(-8, -8), Vector2(1, 0), Vector2(-8, 8)]), mint, 3.0, true)
		draw_polyline(PackedVector2Array([Vector2(3, -8), Vector2(12, 0), Vector2(3, 8)]), mint, 3.0, true)
