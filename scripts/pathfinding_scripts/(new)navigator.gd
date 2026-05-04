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
	
func update_path(target: Node2D) -> void:
	if target != null:
		target_position = target.position
		
		var new_path = pathfinder.get_new_path(parent.position, target_position)
		
		if new_path.is_empty():
			return
			
		_path = new_path
		
		_coming_from = null
		_moving_to = null
		
		go_to_next_point_in_path()

func go_to_next_point_in_path() -> void:
	if _path.size() <= 0:
		_moving_to = null
		_coming_from = null
		return
	
	_coming_from = _moving_to
	_moving_to = _path.pop_back()
	
func is_jump_gap() -> bool:
	if _moving_to == null or _coming_from == null:
		return false

	var from = _coming_from.graph_position
	var to = _moving_to.graph_position

	var dx = abs(to.x - from.x)
	var dy = to.y - from.y

	# Only jump if:
	# 1. There's horizontal movement
	# 2. And either:
	#    - gap (no floor)
	#    - or upward movement

	if dx == 0:
		return false

	# upward or diagonal jump
	if dy < 0:
		return true

	# horizontal gap (same height but not adjacent)
	if dy == 0 and dx > 32: # or tile_size
		return true

	return false
