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

	if _is_correct_direction(body):
		emit_signal("checkpoint_passed", checkpoint_index)
	else:
		print("Entered checkpoint ", checkpoint_index, " from wrong direction!")

func _is_correct_direction(body: Node3D) -> bool:
	var to_player = (body.global_transform.origin - global_transform.origin).normalized()
	var facing = global_transform.basis * forward_direction.normalized()
	var dot = facing.dot(to_player)
	return dot > 0.7 # Adjust threshold for precision

func _trigger_effects():
	var mat := mesh.get_active_material(0)
	if mat is StandardMaterial3D:
		mat = mat.duplicate()
		mesh.set_surface_override_material(0, mat)
		mat.albedo_color = Color(0.3, 1.0, 0.3) # Green
	else:
		push_warning("Material not found or not StandardMaterial3D!")
	sound.play()
	
func _trigger_next_checkpoint():
	var mat := mesh.get_active_material(0)
	if mat is StandardMaterial3D:
		mat = mat.duplicate()
		mesh.set_surface_override_material(0, mat)
		mat.albedo_color = Color(1, 1.0, 0.3) # Yellow
	else:
		push_warning("Material not found or not StandardMaterial3D!")
