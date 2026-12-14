extends CharacterBody2D

signal respawn_wait_changed(active: bool)

const RunnerArt = preload("res://scripts/runner_art.gd")
const Blaster = preload("res://scripts/player_blaster.gd")
const Sound = preload("res://scripts/warehouse_sound.gd")
const STEP_SPACING := 60.0
const RESPAWN_LOOK_DISTANCE := Vector2(108.0, 76.0)

@export var speed: float = 230.0
@export var acceleration: float = 2600.0
@onready var sprite := $Sprite2D as RunnerArt
@onready var blaster := $Blaster as Blaster
@onready var camera := $Camera2D as Camera2D

var stride := 0.0
var gait := 0.0
var step_distance := 0.0
var waiting_for_action := false
var spawn_shot_requested := false
var movement_released := true
var camera_kick := Vector2.ZERO

func _ready() -> void:
	blaster.recoil_started.connect(_kick_camera)

func _kick_camera(direction: Vector2, amount: float) -> void:
	camera_kick = (camera_kick - direction * amount).limit_length(6.0)
	camera.offset = camera_kick

func reset_camera_kick() -> void:
	camera_kick = Vector2.ZERO
	camera.offset = Vector2.ZERO

func wait_for_first_action() -> void:
	waiting_for_action = true
	spawn_shot_requested = false
	movement_released = _move_direction().is_zero_approx()
	velocity = Vector2.ZERO
	gait = 0.0
	step_distance = STEP_SPACING * 0.5
	process_mode = Node.PROCESS_MODE_ALWAYS
	respawn_wait_changed.emit(true)

func clear_respawn_wait() -> void:
	if not waiting_for_action:
		return
	waiting_for_action = false
	spawn_shot_requested = false
	process_mode = Node.PROCESS_MODE_INHERIT
	respawn_wait_changed.emit(false)

func _unhandled_input(event: InputEvent) -> void:
	if waiting_for_action and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		spawn_shot_requested = true
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	if not camera_kick.is_zero_approx():
		camera_kick = camera_kick.move_toward(Vector2.ZERO, delta * 39.0)
		camera.offset = camera_kick
	var direction := _move_direction()
	var look_weight := 1.0 - exp(-10.0 * delta)
	if waiting_for_action:
		_look_from_spawn(look_weight)
		if spawn_shot_requested:
			spawn_shot_requested = false
			# Resolve the opening shot in this physics tick before other actors move.
			get_tree().paused = false
			if blaster.fire_from_respawn():
				clear_respawn_wait()
				return
			get_tree().paused = true
		if direction.is_zero_approx():
			movement_released = true
			return
		if not movement_released:
			return
		# Enable collisions for the attempted step before deciding whether to resume.
		get_tree().paused = false
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	move_and_slide()
	if waiting_for_action:
		if get_position_delta().dot(direction) <= get_safe_margin():
			velocity = Vector2.ZERO
			get_tree().paused = true
			return
		clear_respawn_wait()
	if not camera.position.is_zero_approx():
		camera.position = camera.position.lerp(Vector2.ZERO, look_weight)
	var actual_velocity := get_real_velocity()
	if actual_velocity.length_squared() > 25.0:
		step_distance += get_position_delta().length()
		if step_distance >= STEP_SPACING:
			Sound.play(self, Sound.Cue.FOOTSTEP)
			step_distance = fmod(step_distance, STEP_SPACING)
	else:
		step_distance = STEP_SPACING * 0.5
	var pace := clampf(actual_velocity.length() / maxf(speed, 1.0), 0.0, 1.0)
	gait = move_toward(gait, pace, delta * 9.0)
	stride = fposmod(stride + pace * delta * 17.0, TAU)
	var aim := global_position.direction_to(get_global_mouse_position())
	sprite.set_pose(aim, actual_velocity, gait, stride, blaster.visual_stance())

func _move_direction() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")

func _look_from_spawn(weight: float) -> void:
	var center := get_viewport_rect().get_center()
	var mouse := (get_viewport().get_mouse_position() - center) / center
	camera.position = camera.position.lerp(mouse.limit_length() * RESPAWN_LOOK_DISTANCE, weight)
	blaster.update_aim_preview()
	sprite.set_pose(blaster.aim_direction, Vector2.ZERO, 0.0, stride, blaster.visual_stance())
