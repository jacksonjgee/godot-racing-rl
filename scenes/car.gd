extends CharacterBody2D

@export var acceleration: float = 400.0
@export var max_speed: float = 1000.0
@export var friction: float = 250.0
@export var steering_speed: float = 2.5

var speed: float = 0.0


func _physics_process(delta: float) -> void:
	var throttle := Input.get_axis("brake", "accelerate")
	var steering := Input.get_axis("steer_left", "steer_right")

	update_speed(throttle, delta)
	update_steering(steering, delta)
	update_velocity()

	move_and_slide()


func update_speed(throttle: float, delta: float) -> void:
	if throttle != 0.0:
		speed += throttle * acceleration * delta
	else:
		speed = move_toward(speed, 0.0, friction * delta)

	speed = clamp(speed, -max_speed * 0.5, max_speed)


func update_steering(steering: float, delta: float) -> void:
	if abs(speed) < 1.0:
		return

	rotation += steering * steering_speed * sign(speed) * delta


func update_velocity() -> void:
	velocity = Vector2.RIGHT.rotated(rotation) * speed
