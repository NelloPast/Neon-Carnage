@tool
extends Node2D

const Art = preload("res://scripts/runner_sprites.gd")
const Prone = preload("res://scripts/prone_actor_art.gd")
const SHADOW := Color(0.14, 0.08, 0.17, 0.33)

@export var outfit := Art.Outfit.RUNNER:
	set(value):
		outfit = value
		if is_node_ready():
			_load_frames()
@export var complexion := Art.Complexion.OUTFIT_DEFAULT:
	set(value):
		complexion = value
		if is_node_ready():
			_load_frames()

var frames: Array[ImageTexture] = []
var stance := Art.Stance.IDLE
var facing := Vector2.RIGHT
var travel := Vector2.RIGHT
var pace := 0.0
var walking := false
var stride := 0.0
var down := false
var muted := false
var fall_variant := 0
var fall_offset := Vector2.ZERO
var fall_progress := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2.ONE * Art.DISPLAY_SCALE
	_load_frames()

func _load_frames() -> void:
	frames = Art.make_poses(outfit, stance, complexion)
	queue_redraw()

func set_pose(look: Vector2, motion: Vector2, speed: float, phase: float, held: Art.Stance = Art.Stance.IDLE) -> void:
	if look != Vector2.ZERO:
		facing = look
	walking = motion.length_squared() > 1.0
	if walking:
		travel = motion.normalized()
	pace = speed
	stride = phase
	if stance != held:
		stance = held
		_load_frames()
	queue_redraw()

func set_guard_state(is_down: bool, standby: bool) -> void:
	down = is_down
	z_index = -3 if down else 0
	muted = standby
	queue_redraw()

func set_fall(offset: Vector2, progress: float) -> void:
	fall_offset = offset
	fall_progress = progress
	queue_redraw()

func _draw() -> void:
	if frames.is_empty():
		return
	var direction := posmod(roundi(facing.angle() * frames.size() / TAU), frames.size())
	var frame := frames[direction]
	var shade := Color("#bfb0b8") if muted else Color.WHITE
	if down:
		_draw_fallen(frame, shade)
		return
	var is_runner := outfit == Art.Outfit.RUNNER
	draw_set_transform(Vector2(3, 8) if is_runner else Vector2(3, 6), PI * 0.08)
	draw_rect(Rect2(-10, -5, 22, 13) if is_runner else Rect2(-12, -8, 25, 19), SHADOW)
	draw_rect(Rect2(-6, -8, 15, 19) if is_runner else Rect2(-9, -12, 18, 27), SHADOW)
	draw_set_transform(Vector2.ZERO)

	if walking and not muted:
		var swing := roundf(sin(stride) * 5.2 * pace)
		var spread := Vector2(5.0, facing.x)
		var feet := Vector2(-facing.x * 2.0, 12.0)
		var step := Vector2(travel.x * swing * 0.6, travel.y * swing * 0.6)
		_draw_leg(feet - spread + step, -1.0, shade)
		_draw_leg(feet + spread - step, 1.0, shade)
	draw_texture_rect(frame, Rect2(-23, -23, 46, 46), false, shade)

func _draw_leg(endpoint: Vector2, side: float, shade: Color) -> void:
	var foot := endpoint.round()
	var hip := Vector2(side * 3.4, 5.5)
	draw_line(hip, foot, Art.OUTLINE * shade, 8.0)
	draw_line(hip, foot, Art.TROUSERS[outfit] * shade, 5.0)
	var direction := travel if pace > 0.2 else facing
	draw_set_transform(foot, snappedf(direction.angle(), PI / 4.0))
	draw_rect(Rect2(-4, -3, 9, 7), Art.OUTLINE * shade)
	draw_rect(Rect2(-3, -2, 7, 4), Art.SHOES[outfit] * shade)
	draw_rect(Rect2(-2, -2, 2, 4), Art.TROUSERS[outfit] * shade)
	draw_set_transform(Vector2.ZERO)

func _draw_fallen(frame: ImageTexture, shade: Color) -> void:
	var settling := 1.0 - pow(1.0 - fall_progress, 3.0)
	var slide := fall_offset * settling
	var down_direction := fall_offset.normalized() if fall_offset.length_squared() > 1.0 else -facing
	var angle := snappedf(down_direction.angle(), TAU / 16.0)
	if fall_progress < 0.40:
		var tip := fall_progress / 0.40
		draw_set_transform(slide, lerpf(0.0, -0.70 if down_direction.x < 0.0 else 0.70, tip))
		draw_texture_rect(frame, Rect2(-23, -23, 46, 46), false, shade)
		draw_set_transform(Vector2.ZERO)
		return
	var flat := Prone.frame(outfit, fall_variant % Prone.POSES.size(), complexion)
	var size := Vector2(flat.get_size()) * Art.PIXEL_SIZE
	var area := Rect2(-size * 0.5, size)
	var landing := smoothstep(0.40, 0.78, fall_progress)
	var stretch := Vector2(lerpf(0.78, 1.0, landing), lerpf(0.94, 1.0, landing))
	draw_set_transform(slide + Vector2(2, 3), angle, stretch)
	draw_texture_rect(flat, area, false, Color(0.12, 0.08, 0.16, 0.35))
	draw_set_transform(slide, angle, stretch)
	draw_texture_rect(flat, area, false, shade)
	draw_set_transform(Vector2.ZERO)
