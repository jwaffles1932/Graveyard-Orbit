class_name PathFinder extends Node

const TILE_MAP_GROUP_NAME: String = "PathFindingLayer"

@onready var parent: Node2D = get_parent()
var pathfinding_graph: TileMapLayerPathFinder
var target: Node2D
var _path: Array[TileMapLayerPathFinder.GraphPoint] = []
var _target_point: TileMapLayerPathFinder.GraphPoint = null
var _prev_target_point:TileMapLayerPathFinder.GraphPoint = null

func _ready() -> void:
	pathfinding_graph = get_tree().get_first_node_in_group(TILE_MAP_GROUP_NAME) as TileMapLayerPathFinder

func start_pathfinding(target: Node2D) -> void:
	if target != null:
		
		_path = pathfinding_graph.get_platform_2d_path(parent.position, target.position)
		if _path.size() >= 0:
			_target_point = _path.pop_back()
			go_to_next_point_in_path()
		else:
			print("No path found")
			return

func go_to_next_point_in_path() -> void:
	if _path.size() <= 0:
		_prev_target_point = null
		_target_point = null
		return

	_prev_target_point = _target_point
	_target_point = _path.pop_back()
	
func is_gap_between_right_edge_to_left_edge() -> bool:
	if (
			_prev_target_point.is_right_edge and _target_point.is_left_edge
			and _prev_target_point.graph_position.y <= _target_point.graph_position.y
			and _prev_target_point.graph_position.x < _target_point.graph_position.x
	):
		return true
	
	return false

func is_gap_between_left_edge_to_right_edge() -> bool:
	if (
			_prev_target_point.is_left_edge and _target_point.is_right_edge
			and _prev_target_point.graph_position.y <= _target_point.graph_position.y
			and _prev_target_point.graph_position.x > _target_point.graph_position.x
	):
		return true
	
	return false
