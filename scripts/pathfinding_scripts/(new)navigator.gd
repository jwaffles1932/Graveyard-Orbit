class_name Navigator extends Node

const PATHFINDER_NAME: String = "Pathfinder"
@onready var parent: Node2D = get_parent()
var pathfinder: Pathfinder
var target_position: Vector2
var _path: Array[TileMapLayerGraph.GraphPoint] = []
var _moving_to: TileMapLayerGraph.GraphPoint = null
var _coming_from: TileMapLayerGraph.GraphPoint = null

func _ready() -> void:
	pathfinder = get_tree().get_first_node_in_group(PATHFINDER_NAME)
	print(pathfinder)
func update_path(target: Node2D) -> void:
	if target != null:
		target_position = target.position
		_path = pathfinder.get_new_path(parent.position, target.position)
		go_to_next_point_in_path()
		

func go_to_next_point_in_path() -> void:
	if _path.size() <= 0:
		_moving_to = null
		_coming_from = null
		return
	
	_coming_from = _moving_to
	_moving_to = _path.pop_back()
