class_name TileMapLayerGraph extends TileMapLayer

class GraphPoint:
	var point_id: int
	var graph_position: Vector2
	
	func _init(point_id: int, graph_position: Vector2) -> void:
		self.point_id = point_id
		self.graph_position = graph_position

# TileMap defines an empty space as -1
const CELL_IS_EMPTY: int = -1
# Toggles visibity of debug graph
@export var show_debug_graph: = true

var _graph_points_by_id: Dictionary = {}
var _graph_points_by_position: Dictionary = {}
var _astar_graph: AStar2D = AStar2D.new()
var _used_tiles: Array[Vector2i]

func _ready() -> void:
	pass

func build_graph() -> void:
	pass
