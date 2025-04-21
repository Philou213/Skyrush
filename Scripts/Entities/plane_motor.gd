extends Node3D

@export var rotationSpeed : float = 180
@onready var motor : MeshInstance3D = $SM_Veh_Plane_Stunt_01/SM_Veh_Plane_Stunt_01_Prop

func _process(delta: float) -> void:
	pass
	#motor.rotate_z(deg_to_rad(rotationSpeed) * delta)
