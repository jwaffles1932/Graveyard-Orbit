class_name TileMapLayerPathFinder extends TileMapLayer

const GRAPH_POINT_SCENE_FILEPATH: String = "res://scenes/tilemap/graph_point.tscn"

class PointInfo:
	var is_point_left_edge: bool
	var is_point_right_edge: bool
	var is_point_left_wall: bool
	var is_point_right_wall: bool
	var is_fall_point: bool
	var is_positon_point: bool
	var is_position_point: bool
	var point_id: int
	var graph_position: Vector2
	
	func _init(point_id: int, graph_position: Vector2) -> void:
		self.point_id = point_id
		self.graph_position = graph_position
		

# If the graph points and lines should be drawn
@export var _show_debug_graph: bool = true
# Distance between two tiles to count as a jump
@export var _jump_distance: int = 4
# Height between two tiles to connect a jump                       
@export var _jump_height: int = 4

# The collision layer for the tiles
const COLLISION_LAYER: int = 0 
# TileMap defines an empty space as -1
const CELL_IS_EMPTY: int = -1
# Max number of tiles to scand downwards for a solid tile 
const MAX_TILE_FALL_SCAN_DEPTH = 500

var _astar_graph: AStar2D = AStar2D.new()
var _points_list: Array[PointInfo]
var _used_tiles: Array[Vector2i]
var _graph_point_icon: PackedScene

func _ready():
	_used_tiles = get_used_cells()
	_graph_point_icon = load(GRAPH_POINT_SCENE_FILEPATH)

func build_graph() -> void:
	pass

func draw_debug_line() -> void:
	pass
	
func add_graph_points() -> void:
	pass

 
