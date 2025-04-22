extends CharacterBody3D
class_name PlaneObject

@export var normal_speed: float = 100
@export var max_speed: float = 200
@export var acceleration_rate: float = 5
@export var min_speed: float = 50
@export var rotation_speed: float = 1.0
@export var threshold: float = 0.1

var use_gamepad := false
var current_speed: float
var target_speed: float
var is_plane_flying : bool = false
var accelerometer_offset : Vector3 = Vector3.ZERO

func _ready() -> void:
	if !OS.has_feature("mobile"):
		use_gamepad = true
	else : accelerometer_offset = Input.get_accelerometer()
	current_speed = normal_speed
	target_speed = normal_speed

func _process(delta: float) -> void:
	if is_plane_flying :
		handle_input()
		update_speed(delta)
		move_forward(delta)
		apply_rotation(delta)

func _input(event: InputEvent) -> void:
	if use_gamepad:
		return

	if event is InputEventScreenTouch and event.pressed:
		var screen_width = get_viewport().size.x
		var touch_x = event.position.x

		if touch_x < screen_width / 2:
			decelerate()
		else:
			accelerate()
	elif event is InputEventScreenTouch and !event.pressed:
		reset_speed()

func handle_input():
	if use_gamepad:
		if Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) >= 0.5:
			decelerate()
		elif Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) >= 0.5:
			accelerate()
		else:
			reset_speed()

func accelerate():
	target_speed = max_speed

func decelerate():
	target_speed = min_speed

func reset_speed():
	target_speed = normal_speed

func update_speed(delta: float):
	if current_speed < target_speed:
		current_speed += acceleration_rate * delta
		current_speed = min(current_speed, target_speed)
	elif current_speed > target_speed:
		current_speed -= acceleration_rate * delta
		current_speed = max(current_speed, target_speed)

func move_forward(delta: float):
	# Move forward in the direction the plane is facing
	var forward = transform.basis.z.normalized()
	velocity = forward * current_speed
	move_and_slide()

func apply_rotation(delta: float):
	var input_vector: Vector3

	if use_gamepad:
		input_vector = Vector3(
			Input.get_joy_axis(0, JOY_AXIS_LEFT_X),
			0,
			Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
		)
	else:
		input_vector = (Input.get_accelerometer() - accelerometer_offset) * 0.5

	var roll_input = input_vector.x
	var pitch_input = input_vector.z

	# Apply pitch (nose up/down)
	if abs(pitch_input) > threshold:
		rotate_object_local(Vector3(1, 0, 0), -pitch_input * rotation_speed * delta)

	# Apply roll (banking)
	if abs(roll_input) > threshold:
		rotate_object_local(Vector3(0, 0, 1), roll_input * rotation_speed * delta)

	# Simulate yaw from banking (auto turning when rolled)
	var bank_strength = transform.basis.x.y  # how tilted the wings are
	if abs(bank_strength) > 0.01:
		rotate_y(-bank_strength * rotation_speed * delta)


func _on_race_manager_game_start() -> void:
	is_plane_flying = true
