extends Label

func _ready() -> void:
	var race_time = SubSystemManager.time_in_race
	text = "Time: %.2f s" % race_time
