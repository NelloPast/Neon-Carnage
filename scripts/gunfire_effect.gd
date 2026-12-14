class_name GunfireEffect
extends Node2D

const Item = preload("res://scripts/ground_pickup.gd")
const GROUP := &"gunfire_effect"
const LIFETIME := 0.30
const HOT := Color("#fff3c9")

class Impact:
	var position: Vector2
	var normal: Vector2
	var target: bool

var age := 0.0
var facing := Vector2.RIGHT
var size_scale := 1.0
var tint := Color("#ffc685")
var has_casing := true
var trails := PackedVector2Array()
var impacts: Array[Impact] = []

static func spawn(source: Node2D, muzzle: Vector2, direction: Vector2, weapon: Item.Kind, enemy := false) -> GunfireEffect:
	var effect := GunfireEffect.new()
	effect.add_to_group(GROUP)
	effect.top_level = true
	effect.z_index = 5
	effect.facing = direction
	effect.has_casing = not enemy
	match weapon:
		Item.Kind.MICRO_SMG: effect.size_scale = 0.78
		Item.Kind.SHOTGUN: effect.size_scale = 1.63
	if enemy:
		effect.tint = Color("#ff8b76")
	var level := source.get_tree().current_scene
	if level == null:
		level = source.get_parent()
	level.add_child(effect)
	effect.global_position = muzzle
	return effect

func add_ray(endpoint: Vector2, hit: Dictionary, target := false) -> void:
	var local_end := to_local(endpoint)
	if local_end.dot(facing) > 3.0:
		trails.append(local_end)
	if hit.is_empty():
		return
	for mark in impacts:
		if mark.position.distance_squared_to(local_end) < 49.0:
			return
	var impact := Impact.new()
	impact.position = local_end
	impact.normal = hit.get("normal", -facing)
	impact.target = target
	impacts.append(impact)

func _process(delta: float) -> void:
	age += delta
	if age >= LIFETIME:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var trail_alpha := clampf(1.0 - age / 0.115, 0.0, 1.0)
	if trail_alpha > 0.0:
		for i in trails.size():
			var endpoint := trails[i]
			var opacity := trail_alpha * (0.72 if i == 0 else 0.43)
			var streak := endpoint.limit_length(78.0 + age * 870.0)
			draw_line(Vector2.ZERO, endpoint, Color(tint, opacity * 0.25), 3.0)
			draw_line(streak * 0.30, streak, Color(HOT, opacity), 1.5)
	for impact in impacts:
		_draw_impact(impact)
	_draw_muzzle()
	if has_casing:
		_draw_casing()

func _draw_muzzle() -> void:
	var flash := clampf(1.0 - age / 0.075, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, facing.angle())
	if flash > 0.0:
		draw_circle(Vector2(4, 0), (12.0 + 13.0 * flash) * size_scale, Color(tint, 0.15 * flash))
		var shape := PackedVector2Array([
			Vector2(-5, 0), Vector2(3, -4), Vector2(8, -9), Vector2(10, -3),
			Vector2(25, 0), Vector2(10, 3), Vector2(8, 8), Vector2(3, 4),
		])
		var scale_factor := size_scale * (0.56 + 0.44 * flash)
		for i in shape.size():
			shape[i] *= scale_factor
		draw_colored_polygon(shape, Color(tint, flash))
		draw_rect(Rect2(-2, -2, 12 * scale_factor, 4), Color(HOT, flash))
	var smoke := clampf((0.27 - age) / 0.24, 0.0, 1.0) * minf(age * 21.0, 1.0)
	for i in 3:
		var drift := Vector2(3.0 + age * (32.0 + i * 19.0), (i - 1) * (3.0 + age * 19.0))
		var puff := 3.0 + age * (7.0 + i * 2.0)
		draw_rect(Rect2(drift.round(), Vector2(puff, puff)), Color(Color("#b8acb0"), smoke * 0.38))
	draw_set_transform(Vector2.ZERO)

func _draw_impact(impact: Impact) -> void:
	var fade := clampf(1.0 - age / 0.23, 0.0, 1.0)
	var primary := Color("#ffad94") if impact.target else tint
	var start := impact.position.round()
	if age < 0.060:
		draw_rect(Rect2(start - Vector2(3, 3), Vector2(6, 6)), Color(HOT, fade))
	for i in 5:
		var angle := (float(i) - 2.0) * (0.52 if impact.target else 0.39)
		var direction := impact.normal.rotated(angle)
		var speed := 72.0 + posmod(i * 19, 53)
		var point := start + direction * (2.0 + speed * age * (1.0 - 1.4 * age))
		if impact.target:
			draw_rect(Rect2(point.round(), Vector2(3, 3)), Color(primary, fade))
		else:
			draw_line(point, point + direction * (2.0 + 5.0 * fade), Color(primary, fade), 2.0)

func _draw_casing() -> void:
	var side := facing.orthogonal()
	var floor_point := -facing * (16.0 + 19.0 * age) + side * (4.0 + 66.0 * age)
	var lift := sin(minf(age / 0.24, 1.0) * PI) * 11.0
	var fade := clampf((LIFETIME - age) / 0.08, 0.0, 1.0)
	draw_rect(Rect2(floor_point.round(), Vector2(5, 2)), Color("#201827", fade * 0.42))
	draw_set_transform((floor_point - Vector2(0, lift)).round(), facing.angle() + 14.0 * age)
	draw_rect(Rect2(-3, -2, 7, 4), Color("#30212c", fade))
	draw_rect(Rect2(-2, -1, 5, 2), Color("#e7bb72", fade))
	draw_set_transform(Vector2.ZERO)
