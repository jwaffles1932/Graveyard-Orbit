extends Node

#scene switcher code referenced from godot docs: https://docs.godotengine.org/en/latest/tutorials/scripting/singletons_autoload.html#custom-scene-switcher

#scene path reference
var start_menu = "res://scenes/gameNav/start_menu.tscn"
var options_menu = "res://scenes/gameNav/options_menu.tscn"
var test_level = "res://scenes/test_level.tscn"
var level_load = "res://scenes/gameNav/level_container.tscn"

var player_scene = "res://scenes/player.tscn"

var current_scene = null
#option menu node
var o = null;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	current_scene = get_tree().current_scene
	
# key menus active in all scenes
func _process(delta):
	#if ESC is pressed, pause background scene and open options menu
	if(Input.is_action_just_pressed("ui_cancel")):
		toggle_pause()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit() # default behavior

func goto_scene(scene) -> void:
	current_scene = get_tree().current_scene
	_deferred_goto_scene.call_deferred(scene)
	
func _deferred_goto_scene(scene) -> void:
	current_scene.free()
	_add_scene_into_tree(scene)
	
func _add_scene_into_tree(scene) -> void:
	# Load the new scene.
	var s = ResourceLoader.load(scene)
	# Instance the new scene.
	current_scene = s.instantiate()
	# Add it to the active scene, as child of root.
	get_tree().root.add_child(current_scene)
	# Optionally, to make it compatible with the SceneTree.change_scene_to_file() API.
	get_tree().current_scene = current_scene

#scene overlay functions to place a scene inside of another scene (without removing the other scene)
func open_scene_overlay(scene) -> Node:
	# Load the new scene.
	var s = ResourceLoader.load(scene)
	# Instance the new scene.
	var overlay = s.instantiate()
	# Add it to the active scene, as child of root.
	get_tree().root.add_child(overlay)
	return overlay

	
#pause with options menu opening
func toggle_pause() -> void:
	#pause or unpause based on current value
		get_tree().paused = !(get_tree().paused)
		#if esc pauses game, open options menu
		if(get_tree().paused):
			o = open_scene_overlay(options_menu)
		#if esc unpauses game, close options menu
		else:
			o.queue_free()
			
func quit() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	
##UNTESTED BELOW	
#add specified player and level into level loader scene
func _compose_level(levelID, player) -> Node:
	var s = ResourceLoader.load(level_load)
	var level = ResourceLoader.load(levelID)
	var p = ResourceLoader.load(player)
	
	var scene = s.instantiate()
	scene.find_child("resPort").add_child(level)
	scene.find_child("resPort").add_child(p)
	return scene

func goto_level(levelID = test_level, player = player_scene) -> void:
	var level = _compose_level(levelID, player)
	
	current_scene.queue_free()
	current_scene = level
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene
	
