extends CharacterBody3D
class_name PlaneObject

@export var normal_speed : float = 100
@export var rotation_speed : float = 1.0
@export var threshold : float = 0.1
var use_gamepad := false

func _ready() -> void:
	if !OS.has_feature("mobile"): use_gamepad = true

func _process(delta):
	move_forward(delta)
	rotate_plane(delta)

func move_forward(delta):
	# Get the forward direction (Z-axis) in local space
	var forward_direction = transform.basis.z.normalized()  # Negative because in Godot, Z points backward by default

	# Set the velocity to move forward
	velocity = forward_direction * normal_speed  # Move the character forward at the defined speed

	# Apply the velocity to the CharacterBody3D
	move_and_slide()

func rotate_plane(delta):
	var acc : Vector3
	if OS.has_feature("mobile"):
		acc = Input.get_accelerometer()
	else :
		acc = Vector3(Input.get_joy_axis(0, JOY_AXIS_LEFT_X),0,Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))

	var roll = acc.x
	var pitch = acc.z
	if abs(roll) > threshold:
		rotate_object_local(Vector3(0, 0, 1), roll * rotation_speed * delta)

	if abs(pitch) > threshold:
		rotate_object_local(Vector3(1, 0, 0), pitch * rotation_speed * delta)
		
	
	
