extends Node3D

@onready var plane = $SM_Veh_Plane_Stunt_01

func _process(delta: float) -> void:
	plane.rotate_y(delta * 1.0) 
