extends Node

@export var total_checkpoints: int = 3
var next_checkpoint_index: int = 0
var race_time: float = 0.0
var race_started: bool = false

@onready var label_checkpoint: Label = $"../UI/LabelCheckpoint"
@onready var label_timer: Label = $"../UI/LabelTimer"
@onready var label_start : Label = $"../UI/LabelStart"
@onready var timer : Timer = $Timer

var StartTexts = ["3","2","1","GO"]
var StartTextIndex = 0

signal game_start

func _ready():
	# Connect to all checkpoints
	for child in get_node("Checkpoints").get_children():
		if child.has_signal("checkpoint_passed"):
			child.connect("checkpoint_passed", Callable(self, "_on_checkpoint_passed"))


func _process(delta: float):
	if race_started:
		race_time += delta
		_update_timer()

func _on_checkpoint_passed(index: int):
	if index == next_checkpoint_index:
		print("Checkpoint ", index, " passed!")
		_trigger_checkpoint_effect(index)
		_trigger_next_checkpoint_effect(index + 1)
		next_checkpoint_index += 1
		_update_ui()

		if next_checkpoint_index == total_checkpoints:
			print("Race complete!")
			race_started = false
			SubSystemManager.time_in_race = race_time
			SubSystemManager.get_scene_manager().load_end_game()
	else:
		print("Wrong checkpoint or out of order.")

func _update_ui():
	label_checkpoint.text = "Checkpoint: %d / %d" % [next_checkpoint_index, total_checkpoints]

func _update_timer():
	label_timer.text = "Time: %.2f s" % race_time
	
func _update_start_label(text : String):
	label_start.text = text

func _trigger_checkpoint_effect(index: int):
	var checkpoint = get_node("Checkpoints").get_child(index)
	if checkpoint.has_method("_trigger_effects"):
		checkpoint._trigger_effects()
		
func _trigger_next_checkpoint_effect(index: int):
	var checkpoint = get_node("Checkpoints").get_child(index)
	if checkpoint != null and checkpoint.has_method("_trigger_next_checkpoint"):
		checkpoint._trigger_next_checkpoint()


func _on_timer_timeout() -> void:
	if StartTextIndex == StartTexts.size() : 
		timer.stop()
		_update_start_label("")
	else :
		if StartTextIndex == StartTexts.size() - 1 :
			race_started = true
			_update_ui()
			emit_signal("game_start")
			_trigger_next_checkpoint_effect(0)
		var text : String = StartTexts[StartTextIndex]
		StartTextIndex += 1
		_update_start_label(text)
