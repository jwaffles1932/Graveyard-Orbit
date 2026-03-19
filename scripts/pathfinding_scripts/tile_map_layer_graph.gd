class_name TileMapLayerGraph extends TileMapLayer

class GraphPoint:
	enum PointType {
		SURFACE = 1 << 0,
		RIGHT_EDGE = 1 << 1,
		LEFT_EDGE = 1 << 2,
		FALL = 1 << 3,
		JUMP = 1 << 4,
	}
	var point_id: int
	var point_type: int
	var graph_position: Vector2i
	var edges: Array[GraphEdge]
	
	func _init(point_id: int, graph_position: Vector2, point_type: int = 0) -> void:
		self.point_id = point_id
		self.graph_position = graph_position
		self.point_type = point_type
		
class GraphEdge:
	enum EdgeType {
		WALK = 1 << 0,
		JUMP = 1 << 1,
		FALL = 1 << 2,
	}
	
	var edge_type: int
	var from_point: GraphPoint
	var to_point: GraphPoint
	var cost: int
	
	func _init(from: GraphPoint, to: GraphPoint, cost: int) -> void:
		self.from_point = from
		self.to_point = to
		self.cost = cost

# Path for the graph point visuals
const GRAPH_POINT_SCENE_FILEPATH: String = "res://scenes/graph_point.tscn"

# TileMap defines an empty space as -1
const CELL_IS_EMPTY: int = -1
# Toggles visibity of debug graph
@export var show_debug_graph: = true

var _graph_points_by_id: Dictionary = {}
var _graph_points_by_position: Dictionary = {}
var _astar_graph: AStar2D = AStar2D.new()
var _used_tiles: Array[Vector2i]
var _graph_point: PackedScene

func _ready() -> void:
	_used_tiles = get_used_cells()
	_graph_point = load(GRAPH_POINT_SCENE_FILEPATH)
	build_graph()
	
func build_graph() -> void:
	add_graph_points()
	
	if !(show_debug_graph):
		pass
		#connect_points()
		
func draw_debug_line(to: Vector2, from: Vector2, color: Color) -> void:
	pass

func _draw():
	pass
	
func add_graph_points() -> void:
	for tile in _used_tiles:
		if !is_surface_tile(tile) or is_boundary_tile(tile):
			continue
		
		add_surface_points(tile)
		add_edge_and_fall_points(tile)

## Helper Functions

func is_surface_tile(tile: Vector2i) -> bool:
	if get_cell_source_id(Vector2i(tile.x, tile.y -1)) == CELL_IS_EMPTY:
		return true
		
	return false

func is_boundary_tile(tile: Vector2i) -> bool:
	if get_cell_tile_data(Vector2i(tile.x, tile.y)).get_custom_data("map_boundary"):
		return true
	
	return false

func add_visual_point(tile: Vector2i, color: Color = Color.TRANSPARENT, scale_factor: float = 1.0) -> void:
	#If the graph should not be shown, return out of the method
	if (!show_debug_graph): return
	
	var visual_point: Sprite2D = _graph_point.instantiate() as Sprite2D
	
	# If a custom color has been passed in change the point color to custom color
	if (color !=  Color.TRANSPARENT):
		visual_point.modulate = color   
		
	# If a custom scale has been passed in, and it is within valid range
	if (scale_factor != 1.0 && scale_factor > 0.1):
		visual_point.scale = Vector2(scale_factor, scale_factor) 
		
	visual_point.position = map_to_local(tile)  
	add_child(visual_point) 
	
## Graph Building ##

func add_surface_points(tile: Vector2i) -> void:
	var surface_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
	
	var point_id: int = _astar_graph.get_available_point_id()
	var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(surface_tile) as Vector2i)
	graph_point.point_type |= GraphPoint.PointType.SURFACE
	
	_graph_points_by_id[point_id] = graph_point
	_graph_points_by_position[graph_point.graph_position] = graph_point
	
	_astar_graph.add_point(point_id, map_to_local(surface_tile) as Vector2i)
	
	add_visual_point(surface_tile, Color(0.0, 0.647, 0.106, 1.0))
	
func add_edge_and_fall_points(tile: Vector2i) -> void:
	var surface_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
	var is_right_edge: bool = get_cell_source_id(Vector2i(tile.x + 1, tile.y)) == CELL_IS_EMPTY
	var is_left_edge: bool = get_cell_source_id(Vector2i(tile.x - 1, tile.y)) == CELL_IS_EMPTY
	var graph_point: GraphPoint = _graph_points_by_position[map_to_local(surface_tile) as Vector2i]
	
	if is_right_edge and get_cell_source_id(Vector2i(tile.x + 1, tile.y - 1)) == CELL_IS_EMPTY:
		graph_point.point_type |= GraphPoint.PointType.RIGHT_EDGE
		add_visual_point(surface_tile, Color(0.0, 0.875, 0.876, 1.0))
		add_fall_points(graph_point)
	elif is_left_edge and get_cell_source_id(Vector2i(tile.x - 1, tile.y - 1)) == CELL_IS_EMPTY:
		graph_point.point_type |= GraphPoint.PointType.LEFT_EDGE
		add_visual_point(surface_tile, Color(0.0, 0.875, 0.876, 1.0))
		add_fall_points(graph_point)
	else:
		return

func add_fall_points(graph_point: GraphPoint) -> void:
	var tile: Vector2i = local_to_map(graph_point.graph_position)
	
	if graph_point.point_type & GraphPoint.PointType.RIGHT_EDGE:
		tile = Vector2i(tile.x + 1, tile.y)
		
	if graph_point.point_type & GraphPoint.PointType.LEFT_EDGE:
		tile = Vector2i(tile.x - 1, tile.y)
	
	
	var point_id: int = _astar_graph.get_available_point_id()
	var fall_point: GraphPoint = GraphPoint.new(point_id, map_to_local(tile) as Vector2i)
	graph_point.point_type |= GraphPoint.PointType.FALL
	
	_graph_points_by_id[point_id] = fall_point
	_graph_points_by_position[fall_point.graph_position] = fall_point
	
	_astar_graph.add_point(point_id, map_to_local(tile) as Vector2i)
	
	add_visual_point(tile, Color(0.576, 0.521, 0.0, 1.0))
	
	
