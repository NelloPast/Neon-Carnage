extends CharacterBody2D

@export var speed: float = 230.0
@export var acceleration: float = 2600.0
@onready var sprite: Node2D = $Sprite2D

var stride := 0.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	move_and_slide()
	var pace := get_real_velocity().length() / speed
	if direction != Vector2.ZERO:
		sprite.rotation = lerp_angle(sprite.rotation, direction.angle(), minf(delta * 18.0, 1.0))
	stride += pace * delta * 17.0
	sprite.position.y = sin(stride) * 0.9 * pace

func _draw() -> void:
	draw_circle(Vector2(3, 6), 18, Color(0.02, 0.03, 0.08, 0.48))
	draw_arc(Vector2.ZERO, 20, 0, TAU, 32, Color(0.48, 0.95, 0.86, 0.32), 1.5, true)
