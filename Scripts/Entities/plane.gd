extends CharacterBody3D
class_name PlaneObject

@export var normal_speed : float = 100

func _ready() -> void:
	pass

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
	var acc = Input.get_accelerometer()
	var grav = Input.get_gravity()
	var gyro = Input.get_gyroscope()

	# Check if we have all needed data
	if grav.length() < 0.1:
		if acc.length() < 0.1:
			# we don't have either...
			grav = Vector3(0.0, -1.0, 0.0)
		else:
			# The gravity vector is calculated by the OS by combining the other sensor inputs.
			# If we don't have a gravity vector, from now on, use accelerometer...
			grav = acc

	# Using our gyro and doing a drift correction with our gravity vector gives the best result
	var new_basis = apply_rotation_based_on_phone_tilt(gyro, transform.basis, delta).orthonormalized()
	transform.basis = drift_correction(new_basis, grav)
	
# This function rotates the basis by gyro input with scaling based on delta time
func rotate_by_gyro(p_gyro, p_basis, p_delta):
	var rotate = Basis()

	rotate = rotate.rotated(p_basis.x, -p_gyro.x * p_delta)
	rotate = rotate.rotated(p_basis.y, -p_gyro.y * p_delta)
	rotate = rotate.rotated(p_basis.z, -p_gyro.z * p_delta)

	return rotate * p_basis

# This function corrects the drift in our matrix by our gravity vector
func drift_correction(p_basis, p_grav):
	# as always, make sure our vector is normalized but also invert as our gravity points down
	var real_up = -p_grav.normalized()

	# start by calculating the dot product, this gives us the cosine angle between our two vectors
	var dot = p_basis.y.dot(real_up)

	# if our dot is 1.0 we're good
	if dot < 1.0:
		# the cross between our two vectors gives us a vector perpendicular to our two vectors
		var axis = p_basis.y.cross(real_up).normalized()
		var correction = Basis(axis, acos(dot))
		p_basis = correction * p_basis

	return p_basis

# This function applies rotation to the plane based on phone tilt, with a rotation threshold
func apply_rotation_based_on_phone_tilt(gyro, p_basis, delta):
	# Define the threshold for detecting significant tilt (you can adjust this value)
	var tilt_threshold = 0.05

	# If the phone has rotated enough in the X or Y direction, apply rotation
	if abs(gyro.x) > tilt_threshold or abs(gyro.y) > tilt_threshold:
		return rotate_by_gyro(gyro, p_basis, delta)
	else:
		# If the tilt is below the threshold, do not apply any rotation
		return p_basis
