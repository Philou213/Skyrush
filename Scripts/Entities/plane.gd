extends CharacterBody3D
class_name PlaneObject

@export var normal_speed : float = 100
@export var max_speed : float = 200
@export var acceleration_rate : float = 5
@export var min_speed : float = 50
@export var rotation_speed : float = 1.0
@export var threshold : float = 0.1
var use_gamepad := false
var current_speed : float
var target_speed : float

func _ready() -> void:
	if !OS.has_feature("mobile"): use_gamepad = true
	current_speed = normal_speed
	target_speed = normal_speed

func _process(delta):
	move_forward(delta)
	rotate_plane(delta)
	setting_speed(delta)
	
func _input(event: InputEvent) -> void:
	if !use_gamepad:
		if event is InputEventScreenTouch and event.pressed:
			var screen_width = get_viewport().size.x  # Get screen width
			var touch_x = event.position.x  # Get touch X position

			if touch_x < screen_width / 2:
				decelerating()
			else:
				accelerating()
		else : resetting_speed()
	else:
		if Input.get_joy_axis(0,JOY_AXIS_TRIGGER_LEFT) >= 0.5: decelerating()
		elif Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT) >= 0.5: accelerating()
		else : resetting_speed()
			
		
func resetting_speed():
	target_speed = normal_speed
		
func accelerating():
	target_speed = max_speed
	
func decelerating():
	target_speed = min_speed
	
func setting_speed(delta):
	if current_speed < target_speed:
		current_speed += acceleration_rate * delta
		current_speed = min(current_speed, target_speed)  # Clamp to target
	elif current_speed > target_speed:
		current_speed -= acceleration_rate * delta
		current_speed = max(current_speed, target_speed)

func move_forward(delta):
	# Get the forward direction (Z-axis) in local space
	var forward_direction = transform.basis.z.normalized()  # Negative because in Godot, Z points backward by default

	# Set the velocity to move forward
	velocity = forward_direction * current_speed  # Move the character forward at the defined speed

	# Apply the velocity to the CharacterBody3D
	move_and_slide()

func rotate_plane(delta):
	var acc : Vector3
	if !use_gamepad:
		acc = Input.get_accelerometer()
	else :
		acc = Vector3(Input.get_joy_axis(0, JOY_AXIS_LEFT_X),0,Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))

	var roll = acc.x
	var pitch = acc.z
	if abs(roll) > threshold:
		rotate_object_local(Vector3(0, 0, 1), roll * rotation_speed * delta)

	if abs(pitch) > threshold:
		rotate_object_local(Vector3(1, 0, 0), pitch * rotation_speed * delta)
		
	
	
