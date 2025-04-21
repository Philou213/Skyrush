extends ButtonScript

func _on_pressed() -> void:
	super()
	SubSystemManager.get_scene_manager().load_main_menu()
