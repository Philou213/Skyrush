extends Node2D
class_name SceneManager

const GAME = preload("res://Scenes/Levels/Map.scn")
const CREDITS = preload("res://Scenes/Menus/Credits.tscn")
const MAIN_MENU = preload("res://Scenes/Menus/MainMenu.tscn")
const SETTINGS = preload("res://Scenes/Menus/SettingsMenu.tscn")
const END_GAME = preload("res://Scenes/Menus/EndMenu.tscn")

var current_scene
var previous_scene

@onready var transition_rect_animation = $CanvasLayer/TransitionRect/AnimationPlayer
@export var transition_speed = 2

func load_game() -> Node:
	return await load_scene(GAME)
	
func load_end_game() -> Node:
	return await load_scene(END_GAME)
	
func load_main_menu() -> Node2D:
	return await load_scene(MAIN_MENU)

func load_credits_menu() -> Node2D:
	return await load_scene(CREDITS)
	
func load_settings_menu(from_game : bool = false) -> Node2D:
	var settings = await load_scene(SETTINGS, !from_game)
	if settings:
		settings.get_node("Settings/TabContainer").restore_on_exit = from_game
	return settings
	
func load_previous_scene() -> Node2D:
	#Fade in
	fade_in()
	await transition_rect_animation.animation_finished
	
	current_scene.queue_free()
	current_scene = previous_scene
	current_scene.show()
	current_scene.process_mode = Node.PROCESS_MODE_INHERIT
	
	#Fade out
	fade_out()
	await transition_rect_animation.animation_finished
	return current_scene
	

func load_scene(scene_resource : Resource, queue_free_scene : bool = true):
	
	if current_scene != null and queue_free_scene == false:
		current_scene.process_mode = Node.PROCESS_MODE_DISABLED
		
	#Fade in
	fade_in()
	await transition_rect_animation.animation_finished
	
	#Load Scene
	if current_scene != null:
		previous_scene = current_scene
		if queue_free_scene: current_scene.queue_free()		
		else: current_scene.hide()
	var new_scene_instance = scene_resource.instantiate()
	get_tree().root.add_child(new_scene_instance)  # Add to scene tree
	current_scene = new_scene_instance
	
	#Fade out
	fade_out()
	await transition_rect_animation.animation_finished
	return current_scene

func reset_scene():
	var scene : Resource = load(get_tree().current_scene.scene_file_path)
	load_scene(scene)
	
func get_current_scene() -> Node:
	return get_tree().current_scene

func _init() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	
func _ready() -> void:
	current_scene = get_tree().current_scene
	print(current_scene.name)
	
func fade_in():
	transition_rect_animation.play("fade_in", -1, transition_speed)
	
func fade_out():
	transition_rect_animation.play("fade_out",-1, transition_speed)

func  _input(_event: InputEvent) -> void:
	pass
	#if Input.is_action_just_pressed("Fullscreen") :
	#	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN :
	#		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	#	else :
	#		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
			
