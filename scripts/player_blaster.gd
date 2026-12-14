extends Node2D

signal shot_fired(origin: Vector2, hearing_radius: float)

const Item = preload("res://scripts/ground_pickup.gd")
const Outfit = preload("res://scripts/runner_sprites.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")
const CAPACITY := Item.PISTOL_CAPACITY
const STARTING_RESERVE := 12
const RELOAD_TIME := 0.72
const SHOT_RANGE := 650.0
const PISTOL_HEARING_RADIUS := 420.0
const MICRO_SMG_HEARING_RADIUS := 370.0
const SHOTGUN_HEARING_RADIUS := 510.0
const KNIFE_RANGE := 55.0
const PICKUP_RANGE := 52.0
const RECOIL_TIME := 0.19
const TRACE_TIME := 0.11
const SHOT_MASK := 1 | 2 | 4
const MINT := Color("#93f6df")
const AMBER := Color("#ffd291")

@onready var player := get_parent() as CharacterBody2D

var drops: Node2D
var weapon_layer: Node2D
var weapon := Item.Kind.KNIFE
var rounds := 0
var reserve := 0
var reload_left := 0.0
var firing_enabled := true
var aimed_body: Object
var aim_direction := Vector2.RIGHT
var crosshair := Vector2.ZERO
var attack_requested := false
var automatic_fire := false
var reload_requested := false
var drop_requested := false
var pickup_requested := false
var cooldown := 0.0
var trace_left := 0.0
var trace_from := Vector2.ZERO
var trace_to := Vector2.ZERO
var trace_hit := false
var side_traces := PackedVector2Array()
var slash_left := 0.0
var slash_angle := 0.0
var empty_flash := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	weapon_layer = Node2D.new()
	weapon_layer.z_index = -2
	weapon_layer.scale = Vector2.ONE * Outfit.DISPLAY_SCALE
	add_child(weapon_layer)
	weapon_layer.draw.connect(_draw_held_weapon)

func visual_stance() -> Outfit.Stance:
	return Item.stance_for(weapon)

func reset_loadout(loadout: Item.Kind) -> void:
	weapon = loadout
	rounds = Item.capacity_for(loadout)
	reserve = STARTING_RESERVE if loadout == Item.Kind.PISTOL else rounds
	reload_left = 0.0
	cooldown = 0.0
	trace_left = 0.0
	automatic_fire = false
	slash_left = 0.0
	empty_flash = 0.0
	clear_requests()

func clear_requests() -> void:
	attack_requested = false
	reload_requested = false
	drop_requested = false
	pickup_requested = false

func spawn_item(kind: Item.Kind, at: Vector2, loaded: int = 0, spare: int = 0, tossed := false) -> void:
	var item := Item.new()
	item.kind = kind
	item.rounds = loaded
	item.reserve = spare
	item.position = drops.to_local(at)
	if tossed:
		item.toss_time = 0.21
	drops.add_child(item)

func nearby_item() -> Item:
	if drops == null:
		return null
	var nearest: Item
	var best := PICKUP_RANGE * PICKUP_RANGE
	for node in drops.get_children():
		var item := node as Item
		if item.is_queued_for_deletion():
			continue
		var distance := global_position.distance_squared_to(item.global_position)
		if distance < best:
			best = distance
			nearest = item
	return nearest

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		automatic_fire = event.pressed and weapon == Item.Kind.MICRO_SMG
		if event.pressed:
			attack_requested = true
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_R: reload_requested = true
			KEY_G: drop_requested = true
			KEY_E: pickup_requested = true
			_: return
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		automatic_fire = false

func _physics_process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	trace_left = maxf(0.0, trace_left - delta)
	slash_left = maxf(0.0, slash_left - delta)
	empty_flash = maxf(0.0, empty_flash - delta)
	_update_aim()
	if drop_requested and drops != null:
		_drop_weapon()
	elif pickup_requested:
		_pick_up()

	var capacity := Item.capacity_for(weapon)
	if reload_left > 0.0:
		reload_left = maxf(0.0, reload_left - delta)
		if reload_left <= 0.0:
			var loaded := mini(capacity - rounds, reserve)
			rounds += loaded
			reserve -= loaded
			Sound.play(self, Sound.Cue.RELOAD_IN)
	if reload_requested and capacity > 0 and reload_left <= 0.0 and rounds < capacity and reserve > 0:
		reload_left = _reload_duration()
		Sound.play(self, Sound.Cue.RELOAD_OUT)

	var end := global_position + aim_direction * _range()
	var hit := _ray(end, SHOT_MASK)
	aimed_body = hit.get("collider")
	if (attack_requested or (automatic_fire and rounds > 0)) and cooldown <= 0.0:
		if capacity > 0 and firing_enabled and reload_left <= 0.0:
			_fire(end, hit)
		elif weapon == Item.Kind.KNIFE:
			_swing()
	clear_requests()
	weapon_layer.queue_redraw()
	queue_redraw()

func update_aim_preview() -> void:
	_update_aim()
	aimed_body = null
	weapon_layer.queue_redraw()
	queue_redraw()

func fire_from_respawn() -> bool:
	if not Item.is_firearm(weapon) or not firing_enabled or rounds <= 0 or reload_left > 0.0 or cooldown > 0.0:
		return false
	_update_aim()
	var end := global_position + aim_direction * _range()
	var hit := _ray(end, SHOT_MASK)
	aimed_body = hit.get("collider")
	_fire(end, hit)
	weapon_layer.queue_redraw()
	queue_redraw()
	return true

func _update_aim() -> void:
	crosshair = get_global_mouse_position()
	if crosshair.distance_squared_to(global_position) > 1.0:
		aim_direction = global_position.direction_to(crosshair)

func _ray(end: Vector2, mask: int) -> Dictionary:
	var ray := PhysicsRayQueryParameters2D.create(global_position, end, mask, [player.get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(ray)

func _range() -> float:
	match weapon:
		Item.Kind.MICRO_SMG: return 484.0
		Item.Kind.SHOTGUN: return 315.0
	return SHOT_RANGE

func _reload_duration() -> float:
	match weapon:
		Item.Kind.MICRO_SMG: return 1.0
		Item.Kind.SHOTGUN: return 1.2
	return RELOAD_TIME

func _fire(end: Vector2, hit: Dictionary) -> void:
	cooldown = RECOIL_TIME
	match weapon:
		Item.Kind.MICRO_SMG: cooldown = 0.09
		Item.Kind.SHOTGUN: cooldown = 0.64
	if rounds <= 0:
		empty_flash = 0.33
		Sound.play(self, Sound.Cue.EMPTY)
		return
	rounds -= 1
	Sound.play(self, Item.fire_cue(weapon))
	trace_left = TRACE_TIME
	trace_to = hit.get("position", end)
	var visual_direction := Outfit.snap_direction(aim_direction)
	var visual_muzzle := (Outfit.weapon_offset(visual_direction) + Item.muzzle(weapon).rotated(visual_direction.angle())) * Outfit.DISPLAY_SCALE
	trace_from = global_position + visual_muzzle if global_position.distance_to(trace_to) > visual_muzzle.length() else trace_to
	trace_hit = not hit.is_empty()
	if aimed_body != null and aimed_body.has_method("receive_shot"):
		aimed_body.call("receive_shot")
	elif trace_hit:
		Sound.play(self, Sound.Cue.RICOCHET, trace_to - global_position)
	side_traces.clear()
	if weapon == Item.Kind.SHOTGUN:
		var struck_bodies: Array[Object] = [aimed_body]
		for angle in Item.SHOTGUN_SIDE_RAYS:
			var pellet_end := global_position + aim_direction.rotated(angle) * _range()
			var pellet := _ray(pellet_end, SHOT_MASK)
			var body: Object = pellet.get("collider")
			if body != null and body not in struck_bodies and body.has_method("receive_shot"):
				struck_bodies.append(body)
				body.call("receive_shot")
			side_traces.append(pellet.get("position", pellet_end))
	shot_fired.emit(global_position, _hearing_radius())

func _hearing_radius() -> float:
	match weapon:
		Item.Kind.MICRO_SMG: return MICRO_SMG_HEARING_RADIUS
		Item.Kind.SHOTGUN: return SHOTGUN_HEARING_RADIUS
	return PISTOL_HEARING_RADIUS

func _swing() -> void:
	cooldown = 0.31
	slash_left = 0.15
	slash_angle = aim_direction.angle()
	Sound.play(self, Sound.Cue.KNIFE)
	var hit := _ray(global_position + aim_direction * KNIFE_RANGE, 1 | 2)
	var body: Object = hit.get("collider")
	if body != null and body.has_method("receive_melee"):
		body.call("receive_melee")

func _drop_weapon() -> void:
	if weapon == Item.Kind.UNARMED:
		return
	var spot := global_position + aim_direction * 34.0
	var block := _ray(spot, 1)
	if not block.is_empty():
		var hit_pos: Vector2 = block.position
		spot = global_position + aim_direction * maxf(0.0, global_position.distance_to(hit_pos) - 10.0)
	spawn_item(weapon, spot, rounds, reserve, true)
	weapon = Item.Kind.UNARMED
	automatic_fire = false
	rounds = 0
	reserve = 0
	reload_left = 0.0

func _pick_up() -> void:
	var item := nearby_item()
	if item == null:
		return
	if item.kind == Item.Kind.AMMO:
		if Item.is_firearm(weapon):
			reserve += item.reserve
			Sound.play(self, Sound.Cue.PICKUP)
			item.queue_free()
		return
	_drop_weapon()
	weapon = item.kind
	rounds = item.rounds
	reserve = item.reserve
	empty_flash = 0.0
	Sound.play(self, Sound.Cue.PICKUP)
	item.queue_free()

func _draw_held_weapon() -> void:
	var stance := visual_stance()
	if stance == Outfit.Stance.IDLE:
		return
	var direction := Outfit.snap_direction(aim_direction)
	var angle := direction.angle()
	var grip := Outfit.weapon_grip(stance)
	var anchor := Outfit.weapon_offset(direction) + grip.rotated(angle)
	var firearm := Item.is_firearm(weapon)
	var tilt := 0.0
	if firearm and reload_left > 0.0:
		tilt = sin((reload_left / _reload_duration()) * PI) * 0.40
	elif firearm and trace_left > 0.0:
		tilt = -0.16 * trace_left / TRACE_TIME
	elif slash_left > 0.0:
		tilt = lerpf(0.62, -0.58, slash_left / 0.15)

	var sprite := Item.held_texture(weapon)
	var dimensions := Vector2(sprite.get_size()) * Item.held_scale(weapon)
	var origin := Item.held_origin(weapon)
	weapon_layer.draw_set_transform(anchor, angle + tilt)
	weapon_layer.draw_texture_rect(sprite, Rect2(origin - grip, dimensions), false)

func _draw() -> void:
	var center := to_local(crosshair)
	var color := MINT
	if empty_flash > 0.0:
		color = Color("#ff927c")
	elif Item.is_firearm(weapon) and aimed_body != null and aimed_body.has_method("receive_shot"):
		color = AMBER
	for direction in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		draw_line(center + direction * 5.0, center + direction * 12.0, Color("#2a2036"), 4.0)
		draw_line(center + direction * 5.0, center + direction * 12.0, color, 2.0)
	draw_rect(Rect2(center - Vector2.ONE, Vector2(2, 2)), color)
	if slash_left > 0.0:
		draw_arc(Vector2.ZERO, 36.0 * Outfit.DISPLAY_SCALE, slash_angle - 0.64, slash_angle + 0.64, 12, Color(MINT, slash_left / 0.15), 3.0)
	if trace_left <= 0.0:
		return
	var opacity := trace_left / TRACE_TIME
	draw_line(to_local(trace_from), to_local(trace_to), Color(AMBER, opacity), 2.0, true)
	for endpoint in side_traces:
		draw_line(to_local(trace_from), to_local(endpoint), Color(AMBER, opacity * 0.58), 1.5, true)
	draw_circle(to_local(trace_from), 5.0 * opacity, Color("#fff3bc"), true, -1.0, true)
	if trace_hit:
		draw_arc(to_local(trace_to), 4.0 + (1.0 - opacity) * 10.0, 0.0, TAU, 18, Color(AMBER, opacity), 2.0, true)
