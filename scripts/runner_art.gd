@tool
extends Node2D

func _draw() -> void:
	var outline := Color("#161d2f")
	draw_rect(Rect2(-12, -14, 21, 28), outline)
	draw_rect(Rect2(-10, -12, 17, 24), Color("#489f9e"))
	draw_rect(Rect2(-11, -11, 6, 22), Color("#27586a"))
	draw_rect(Rect2(-10, -12, 13, 4), Color("#92e7d1"))
	draw_rect(Rect2(-10, 8, 13, 4), Color("#6fd0bf"))
	draw_rect(Rect2(-6, -8, 17, 16), outline)
	draw_rect(Rect2(-4, -6, 13, 12), Color("#f6d2b1"))
	draw_rect(Rect2(5, -6, 4, 12), Color("#fc7ea0"))
	draw_rect(Rect2(-4, -6, 5, 12), Color("#354962"))
