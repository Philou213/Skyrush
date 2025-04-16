extends Area3D

@export var checkpoint_index: int = 0
@export var forward_direction: Vector3 = Vector3.FORWARD # Local forward (default)

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var sound: AudioStreamPlayer3D = $AudioStreamPlayer3D

signal checkpoint_passed(index: int)

func _ready():
	connect("body_entered", _on_body_entered)

func _on_body_entered(body):
	if body.name != "Plane":
		return

	emit_signal("checkpoint_passed", checkpoint_index)
	_trigger_effects()
	# Get the direction the player is coming from
	#var to_player = (body.global_transform.origin - global_transform.origin).normalized()
	#var facing = global_transform.basis * forward_direction

	#var dot = facing.normalized().dot(to_player)

	#if dot > 0.7: # Adjust threshold as needed (1.0 is perfectly from the front)
		#emit_signal("checkpoint_passed", checkpoint_index)
		
func _trigger_effects():
	# Change color (assuming StandardMaterial3D on mesh)
	var mat := mesh.get_active_material(0)
	if mat is StandardMaterial3D:
		# Duplicate to avoid editing a shared material
		mat = mat.duplicate()
		mesh.set_surface_override_material(0, mat)
		mat.albedo_color = Color(0.3, 1.0, 0.3) # Light green
	else:
		push_warning("Material not found or not StandardMaterial3D!")


	sound.play()
