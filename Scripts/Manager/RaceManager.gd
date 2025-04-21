extends Node

@export var total_checkpoints: int = 3
var next_checkpoint_index: int = 0
var race_time: float = 0.0
var race_started: bool = true

@onready var label_checkpoint: Label = $"../UI/LabelCheckpoint"
@onready var label_timer: Label = $"../UI/LabelTimer"

func _ready():
	# Connect to all checkpoints
	for child in get_node("Checkpoints").get_children():
		if child.has_signal("checkpoint_passed"):
			child.connect("checkpoint_passed", Callable(self, "_on_checkpoint_passed"))

	_update_ui()

func _process(delta: float):
	if race_started:
		race_time += delta
		_update_timer()

func _on_checkpoint_passed(index: int):
	if index == next_checkpoint_index:
		print("Checkpoint ", index, " passed!")
		_trigger_checkpoint_effect(index)
		next_checkpoint_index += 1
		_update_ui()

		if next_checkpoint_index == total_checkpoints:
			print("Race complete!")
			race_started = false
			SubSystemManager.get_scene_manager().load_end_game()
	else:
		print("Wrong checkpoint or out of order.")

func _update_ui():
	label_checkpoint.text = "Checkpoint: %d / %d" % [next_checkpoint_index, total_checkpoints]

func _update_timer():
	label_timer.text = "Time: %.2f s" % race_time

func _trigger_checkpoint_effect(index: int):
	var checkpoint = get_node("Checkpoints").get_child(index)
	if checkpoint.has_method("_trigger_effects"):
		checkpoint._trigger_effects()
