extends Node2D

const REACH := 212.0
const SPREAD := 0.24
const Sprites = preload("res://scripts/runner_sprites.gd")
const LIFE := 0.48
const FIRE_TIME := 0.30
const COLORS := [Color("#fa392f"), Color("#ff7820"), Color("#ffca3b"), Color("#fff9bf")]
const RAYS := 15
static var hiss: AudioStreamWAV
var lengths := PackedFloat32Array()
var age := 0.0
var nozzle := Vector2.ZERO
var phase := 0.0

static func cast(actor: CharacterBody2D, direction: Vector2, victim: CharacterBody2D = null) -> bool:
	var jet := new()
	actor.get_tree().current_scene.add_child(jet)
	jet.add_to_group(&"gunfire_effect")
	jet.global_position = actor.global_position
	jet.global_rotation = direction.angle()
	jet.z_index = 3
	var facing := Sprites.snap_direction(direction)
	var scale_factor := Sprites.DISPLAY_SCALE * (1.24 if victim != null else 1.0)
	jet.nozzle = ((Sprites.weapon_offset(facing) + facing * 40.0) * scale_factor).rotated(-direction.angle())
	jet.phase = fmod(Time.get_ticks_msec() * 0.019, TAU)
	var space := actor.get_world_2d().direct_space_state
	var struck := {}
	var exclude: Array[RID] = [actor.get_rid()]
	if victim != null:
		exclude.append(victim.get_rid())
	for i in RAYS:
		var ray := direction.rotated(ray_angle(i))
		var end := jet.global_position + ray * REACH
		var wall := space.intersect_ray(PhysicsRayQueryParameters2D.create(jet.global_position, end, 1, exclude))
		end = wall.get("position", end)
		jet.lengths.append(jet.global_position.distance_to(end))
		if victim == null:
			var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(jet.global_position, end, 2, exclude))
			var target = hit.get("collider")
			if target != null and not struck.has(target) and target.has_method("receive_shot"):
				struck[target] = true
				target.receive_shot()
	jet._sound()
	if victim == null:
		return not struck.is_empty()
	var offset := victim.global_position - actor.global_position
	if offset.length() > REACH or absf(direction.angle_to(offset)) > SPREAD:
		return false
	return space.intersect_ray(PhysicsRayQueryParameters2D.create(actor.global_position, victim.global_position, 1, exclude)).is_empty()

static func ray_angle(i: int) -> float:
	return lerpf(-SPREAD, SPREAD, float(i) / (RAYS - 1))

func _sound() -> void:
	if hiss == null:
		var data := PackedByteArray()
		data.resize(4410)
		var noise := 0.0
		for i in data.size():
			noise = lerpf(noise, randf_range(-1, 1), 0.29)
			var envelope := sin(PI * i / data.size())
			data.encode_s8(i, clampi(roundi(noise * 150 * envelope), -127, 127))
		hiss = AudioStreamWAV.new()
		hiss.format = AudioStreamWAV.FORMAT_8_BITS
		hiss.mix_rate = 22050
		hiss.data = data
	var sound := AudioStreamPlayer2D.new()
	add_child(sound)
	sound.stream = hiss
	sound.volume_db = -6
	sound.play()

func _process(delta: float) -> void:
	age += delta
	if age >= LIFE:
		queue_free()
	queue_redraw()

# Test the whole spark against the sampled wall silhouette.
func _visible_at(p: Vector2, radius: float) -> bool:
	var sample := clampf((p.angle() / SPREAD + 1.0) * 0.5 * (RAYS - 1), 0, RAYS - 1)
	return p.length() + radius <= minf(lengths[floori(sample)], lengths[ceili(sample)])

func _puff(p: Vector2, radius: float, color: Color) -> void:
	var r := roundf(radius)
	if r < 1 or not _visible_at(p, r):
		return
	var center := p.round()
	var cut := ceilf(r * 0.45)
	draw_rect(Rect2(center - Vector2(r, cut), Vector2(2 * r, 2 * cut)), color)
	draw_rect(Rect2(center - Vector2(cut, r), Vector2(2 * cut, 2 * r)), color)

func _draw() -> void:
	var fade := 1.0 - smoothstep(0.13, FIRE_TIME, age)
	var tail := smoothstep(0.13, FIRE_TIME, age)
	var seconds := phase + age * 23.0
	if age > 0.10:
		var smoke := (age - 0.10) / (LIFE - 0.10)
		for i in 9:
			var x := 0.32 + 0.055 * i + smoke * 0.16
			var p := nozzle.lerp(Vector2(REACH, 0), x)
			p.y += sin(phase + i * 2.4) * x * 32
			p += Vector2.UP.rotated(-global_rotation) * smoke * 22
			_puff(p, 5 + smoke * 9, Color("#392938", 0.20 * sin(smoke * PI)))
	if fade > 0.0:
		# Draw the warm outlines first so overlapping tongues share a bright core.
		for layer in range(-1, 4):
			for strand in [0, -1, 1, -2, 2]:
				var side := float(strand) * 0.5
				var wave := seconds + side * 5.4
				var extent := 0.94 - 0.17 * absf(side) + 0.065 * sin(wave) - maxf(0, layer) * 0.105
				var begin := maxf(tail * (0.92 + 0.12 * sin(wave)), absf(side) * 0.11)
				for step in range(ceili(begin * 40), ceili(extent * 40)):
					var u := step / 40.0
					var p := nozzle.lerp(Vector2(REACH, side * 46), u)
					p.y += u * (7.0 * sin(u * 13.0 - wave) + 4.0 * sin(u * 24.0 - seconds))
					var width := (5.0 + u * 11.0 + u * 3.0 * cos(wave - u * 18.0)) * (1.0 - smoothstep(extent - 0.23, extent, u))
					if tail > 0.0:
						width *= lerpf(1.0, smoothstep(begin, begin + 0.12, u), minf(tail * 8, 1))
					if layer < 0:
						_puff(p, width * 1.6, Color("#ff4723", fade * 0.055))
					else:
						var r := width * (1.0 - layer * 0.23)
						if r > 1:
							_puff(p, r, Color(COLORS[layer], fade * (1.0 - 0.3 * absf(side))))
	for i in 24:
		var progress := fmod(i * 0.618 + phase, 1.0) * 0.64 + age * 1.55
		if progress > 1.0:
			continue
		var drift := sin(i * 7.3 + phase) * 51.0
		var point := nozzle.lerp(Vector2(REACH, drift), progress)
		point.y += sin(i + seconds) * progress * 5.0
		if _visible_at(point, 4):
			var color := Color("#ffda62" if i % 2 else "#ff7028", 1.0 - age / LIFE)
			draw_rect(Rect2(point.round(), Vector2(3 + i % 5, 2)), color)
