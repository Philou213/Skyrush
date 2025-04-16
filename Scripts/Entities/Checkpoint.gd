extends Area3D

@export var checkpoint_index: int = 0
@export var forward_direction: Vector3 = Vector3.FORWARD # Local forward (default)

signal checkpoint_passed(index: int)

func _ready():
	connect("body_entered", _on_body_entered)

func _on_body_entered(body):
	if body.name != "Player":
		return

	# Get the direction the player is coming from
	var to_player = (body.global_transform.origin - global_transform.origin).normalized()
	var facing = global_transform.basis * forward_direction

	var dot = facing.normalized().dot(to_player)

	if dot > 0.7: # Adjust threshold as needed (1.0 is perfectly from the front)
		emit_signal("checkpoint_passed", checkpoint_index)
