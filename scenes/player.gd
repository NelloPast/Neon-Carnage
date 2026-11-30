extends CharacterBody2D

const RunnerArt = preload("res://scripts/runner_art.gd")
const Blaster = preload("res://scripts/player_blaster.gd")

@export var speed: float = 230.0
@export var acceleration: float = 2600.0
@onready var sprite := $Sprite2D as RunnerArt
@onready var blaster := $Blaster as Blaster

var stride := 0.0
var gait := 0.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	move_and_slide()
	var actual_velocity := get_real_velocity()
	var pace := clampf(actual_velocity.length() / maxf(speed, 1.0), 0.0, 1.0)
	gait = move_toward(gait, pace, delta * 9.0)
	stride = fposmod(stride + pace * delta * 17.0, TAU)
	var aim := global_position.direction_to(get_global_mouse_position())
	sprite.set_pose(aim, actual_velocity, gait, stride, blaster.visual_stance())
