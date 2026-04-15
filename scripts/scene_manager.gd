extends Node

#scene switcher code referenced from godot docs: https://docs.godotengine.org/en/latest/tutorials/scripting/singletons_autoload.html#custom-scene-switcher

#scene path reference
var start_menu = "res://scenes/start_menu.tscn"
var options_menu = "res://scenes/options_menu.tscn"
var test_level = "res://scenes/test_level.tscn"
var level_load = "res://scenes/level_container.tscn"

var player_scene = "res://scenes/player.tscn"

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

#scene overlay functions to place a scene inside of another scene (without removing the other scene)
func open_scene_overlay(scene) -> void:
	# Load the new scene.
	var s = ResourceLoader.load(scene)
	# Instance the new scene.
	var overlay = s.instantiate()
	# Add it to the active scene, as child of root.
	get_tree().root.add_child(overlay)

##UNTESTED BELOW	
#add specified player and level into level loader scene
func _compose_level(levelID, player) -> Node:
	var s = ResourceLoader.load(level_load)
	var level = ResourceLoader.load(levelID)
	var p = ResourceLoader.load(player)
	
	var scene = s.instantiate()
	scene.find_child("resPort").add_child(level)
	scene.find_child("resPort").add_child(p)
	return s

func goto_level(levelID = test_level, player = player_scene) -> void:
	var level = _compose_level(levelID, player)
	
	current_scene.queue_free()
	current_scene = level
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene
	
