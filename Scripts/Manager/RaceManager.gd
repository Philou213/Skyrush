extends Node

@export var total_checkpoints: int = 3
var next_checkpoint_index: int = 0

func _ready():
	# Connect to all checkpoints
	for child in get_node("Checkpoints").get_children():
		if child.has_signal("checkpoint_passed"):
			child.connect("checkpoint_passed", Callable(self, "_on_checkpoint_passed"))

func _on_checkpoint_passed(index: int):
	if index == next_checkpoint_index:
		print("Checkpoint ", index, " passed!")
		next_checkpoint_index += 1

		if next_checkpoint_index == total_checkpoints:
			print("Race complete!")
	else:
		print("Wrong checkpoint or out of order.")
