extends CharacterBody2D

@export var mass: float = 100.0
@export var max_engine_force: float = 60000.0
@export var friction_coefficient: float = 75.0

@export var max_speed: float = 800.0
@export var wheel_base: float = 45.0
@export var max_steering_angle: float = 32.0
@export var high_speed_steering_angle: float = 10.0

var speed: float = 0.0

func _ready() -> void:
	global_position = Vector2(520.0, 980.0)
	rotation = deg_to_rad(-55.0)

func _physics_process(delta: float) -> void:
	var throttle := Input.get_axis("brake", "accelerate")
	var steering := Input.get_axis("steer_left", "steer_right")

	var engine_force := throttle * max_engine_force
	var friction_force := -speed * friction_coefficient
	var net_force := engine_force + friction_force

	var acceleration := net_force / mass

	speed += acceleration * delta
	speed = clampf(speed, -max_speed, max_speed)

	if abs(speed) < 0.1 and throttle == 0.0:
		speed = 0.0

	if abs(speed) > 1.0:
		var speed_ratio := clampf(abs(speed) / max_speed, 0.0, 1.0)

		var steering_limit := lerpf(
			max_steering_angle,
			high_speed_steering_angle,
			speed_ratio
		)

		var steering_angle := deg_to_rad(steering * steering_limit)
		var angular_velocity := speed / wheel_base * tan(steering_angle)

		rotation += angular_velocity * delta

	# Your new car sprite faces upward
	var forward_direction := Vector2.RIGHT.rotated(rotation)

	velocity = forward_direction * speed

	move_and_slide()
