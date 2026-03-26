extends Node

#scene switcher code referenced from godot docs: https://docs.godotengine.org/en/latest/tutorials/scripting/singletons_autoload.html#custom-scene-switcher

#scene path reference
var start_menu = "res://scenes/start_menu.tscn"
var options_menu = "res://scenes/options_menu.tscn"
var test_level = "res://scenes/test_level.tscn"

var current_scene = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_scene = get_tree().current_scene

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

#scene overlay functions to place/remove a scene inside of another scene (without removing the other scene)
func close_last_scene_overlay() -> void:
	current_scene.free().call_deferred()
func open_scene_overlay(scene) -> void:
	_add_scene_into_tree.call_deferred(scene)
	
