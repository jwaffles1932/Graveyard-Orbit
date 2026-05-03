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
	
	func _init(point_id: int, graph_position: Vector2i, point_type: int = 0) -> void:
		self.point_id = point_id
		self.graph_position = graph_position
		self.point_type = point_type
		

# Path for the graph point visuals
const GRAPH_POINT_SCENE_FILEPATH: String = "res://scenes/graph_point.tscn"

# TileMap defines an empty space as -1
const CELL_IS_EMPTY: int = -1

# Toggles visibity of debug graph
@export var show_debug_graph: = true
# Distance between two tiles to count as a jump
@export var _jump_distance: int = 5
# Height between two tiles to connect a jump                       
@export var _jump_height: int = 5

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
		connect_points()
		
func draw_debug_line(from: Vector2, to: Vector2, color: Color) -> void:
	if show_debug_graph:
		draw_line(from, to, color)

func _draw():
	if show_debug_graph:
		connect_points()
	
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
	var boundary: TileData = get_cell_tile_data(tile)
	if boundary and boundary.get_custom_data("map_boundary"):
		return true
	
	return false
	
func is_valid_jump(start_point: Vector2, end_point: Vector2) -> bool:
	var start: Vector2i = local_to_map(start_point)
	var end: Vector2i = local_to_map(end_point)
	
	if start.distance_to(end) < _jump_distance:
		return true
		
	return false
	
func connection_can_be_made(p1: Vector2, p2: Vector2) -> bool:
	var start: Vector2i = local_to_map(p1)
	var end: Vector2i = local_to_map(p2)

	var dx = end.x - start.x
	var dy = end.y - start.y
	var steps = max(abs(dx), abs(dy))

	if steps == 0:
		return true

	for i in range(steps + 1):
		var t = float(i) / float(steps)
		var x = round(lerp(start.x, end.x, t))
		var y = round(lerp(start.y, end.y, t))

		if get_cell_source_id(Vector2i(x, y)) != CELL_IS_EMPTY:
			return false

	return true

func add_visual_point(tile: Vector2i, color: Color = Color.TRANSPARENT, scale_factor: float = 1.0) -> void:
	#If the graph should not be shown, return out of the method
	if (!show_debug_graph): return
	
	var visual_point: Sprite2D = _graph_point.instantiate() as Sprite2D
	
	# If a custom color has been passed in change the point color to custom color
	if (color != Color.TRANSPARENT):
		visual_point.modulate = color   
		
	# If a custom scale has been passed in, and it is within valid range
	if (scale_factor != 1.0 and scale_factor > 0.1):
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
		find_fall_points(graph_point)
		
	if is_left_edge and get_cell_source_id(Vector2i(tile.x - 1, tile.y - 1)) == CELL_IS_EMPTY:
		graph_point.point_type |= GraphPoint.PointType.LEFT_EDGE
		add_visual_point(surface_tile, Color(0.0, 0.875, 0.876, 1.0))
		find_fall_points(graph_point)

func find_fall_points(graph_point: GraphPoint) -> void:
	var tile: Vector2i = local_to_map(graph_point.graph_position)
	
	if graph_point.point_type & GraphPoint.PointType.RIGHT_EDGE:
		var right_tile = Vector2i(tile.x + 1, tile.y)
		add_fall_point(right_tile)
		
	if graph_point.point_type & GraphPoint.PointType.LEFT_EDGE:
		var left_tile = Vector2i(tile.x - 1, tile.y)
		add_fall_point(left_tile)

func add_fall_point(tile: Vector2i):
	var point_id: int = _astar_graph.get_available_point_id()
	var fall_point: GraphPoint = GraphPoint.new(point_id, map_to_local(tile) as Vector2i)
	fall_point.point_type |= GraphPoint.PointType.FALL
	
	_graph_points_by_id[fall_point.point_id] = fall_point
	_graph_points_by_position[fall_point.graph_position] = fall_point
	
	_astar_graph.add_point(fall_point.point_id, map_to_local(tile) as Vector2i)
	
	add_visual_point(tile, Color(0.576, 0.521, 0.0, 1.0))

## CONNECT GRAPH POINTS ##
func connect_points() -> void:
	for position in _graph_points_by_position:
		var point: GraphPoint = _graph_points_by_position[position]
		connect_surface_points(point, local_to_map(position))
		connect_jump_points(point)
		
		
func connect_surface_points(point: GraphPoint, point_position: Vector2i) -> void:
	var left_point_position: Vector2i = map_to_local(Vector2i(point_position.x - 1, point_position.y))
	var right_point_position: Vector2i = map_to_local(Vector2i(point_position.x + 1, point_position.y))
	
	# Connections are bidirectional so only need to connect surface points from the left
	if _graph_points_by_position.has(left_point_position):
		var left_point: GraphPoint = _graph_points_by_position[left_point_position]
		
		if left_point.point_type & GraphPoint.PointType.FALL:
			_astar_graph.connect_points(point.point_id, left_point.point_id, false)
			draw_debug_line(point.graph_position, left_point.graph_position, Color(0.99, 0.681, 0.008, 1.0))
			connect_fall_points(left_point, local_to_map(left_point.graph_position))
		elif left_point.point_type & GraphPoint.PointType.SURFACE and !(point.point_type & GraphPoint.PointType.FALL):
			_astar_graph.connect_points(point.point_id, left_point.point_id)
			draw_debug_line(point.graph_position, left_point.graph_position, Color(1.0, 0.0, 0.141, 1.0))
			
	if _graph_points_by_position.has(right_point_position):
		var right_point: GraphPoint = _graph_points_by_position[right_point_position]
		
		if right_point.point_type & GraphPoint.PointType.FALL:
			_astar_graph.connect_points(point.point_id, right_point.point_id, false)
			draw_debug_line(point.graph_position, right_point.graph_position, Color(0.99, 0.681, 0.008, 1.0))
			connect_fall_points(right_point, local_to_map(right_point.graph_position))

func connect_fall_points(point: GraphPoint, point_position: Vector2i) -> void:
	
	while get_cell_source_id(point_position) == CELL_IS_EMPTY and !is_boundary_tile(point_position):
		point_position.y += 1
	
	if is_boundary_tile(point_position):
		return
	
	var drop_position: Vector2i = map_to_local(Vector2i(point_position.x, point_position.y - 1))
	
	# Check if point is in point graph and that if it can be jumped back to
	if _graph_points_by_position.has(drop_position) and !is_valid_jump(drop_position, point.graph_position):
		var drop_point: GraphPoint = _graph_points_by_position[drop_position]
		
		_astar_graph.connect_points(point.point_id, drop_point.point_id, false)
		draw_debug_line(point.graph_position, drop_point.graph_position, Color(0.99, 0.681, 0.008, 1.0))
	elif _graph_points_by_position.has(drop_position) and is_valid_jump(drop_position, point.graph_position):
		var jump_point: GraphPoint = _graph_points_by_position[drop_position]
		jump_point.point_type |= GraphPoint.PointType.JUMP
		
		_astar_graph.connect_points(point.point_id, jump_point.point_id, false)
		#add_visual_point(local_to_map(jump_point.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
		draw_debug_line(point.graph_position, jump_point.graph_position, Color(0.99, 0.681, 0.008, 1.0))
	else:
		print("Drop point not found")
		return
	
func connect_jump_points(point: GraphPoint):
	for position in _graph_points_by_position:
		var point_2: GraphPoint = _graph_points_by_position[position]
		
		if (
				is_valid_jump(point.graph_position, point_2.graph_position)
				and connection_can_be_made(point.graph_position, point_2.graph_position)
		):
		
			connect_horizontal_jumps(point, point_2)
			connect_diagonal_jump_right_edge_to_left_edge(point, point_2)
			connect_diagonal_jump_left_edge_to_right_edge(point, point_2)
	
func connect_horizontal_jumps(point: GraphPoint, point_2: GraphPoint):
	if point.point_id == point_2.point_id:
		return
	
	if (
			(point.point_type & GraphPoint.PointType.RIGHT_EDGE
			and point_2.point_type & GraphPoint.PointType.LEFT_EDGE)
			and (point.graph_position.y == point_2.graph_position.y)
	):
		
		if (
				#is_valid_jump(point.graph_position, point_2.graph_position) 
				point_2.graph_position.x > point.graph_position.x
		):
			point.point_type |= GraphPoint.PointType.JUMP
			point_2.point_type |= GraphPoint.PointType.JUMP
			
			_astar_graph.connect_points(point.point_id, point_2.point_id)
			
			_astar_graph.set_point_weight_scale(point.point_id, 2.0)
			_astar_graph.set_point_weight_scale(point_2.point_id, 2.0)
			
			add_visual_point(local_to_map(point.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			add_visual_point(local_to_map(point_2.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			
			draw_debug_line(point.graph_position, point_2.graph_position, Color(0.077, 0.832, 1.0, 1.0))
			
		

func connect_diagonal_jump_right_edge_to_left_edge(point: GraphPoint, point_2: GraphPoint):
	if point.point_id == point_2.point_id:
		return
	
	if point.point_type & GraphPoint.PointType.RIGHT_EDGE:
		
		if (	
				(point_2.point_type & GraphPoint.PointType.LEFT_EDGE 
				or point_2.point_type & GraphPoint.PointType.JUMP)
				and point_2.graph_position.x > point.graph_position.x
				and point_2.graph_position.y > point.graph_position.y
				#and is_valid_jump(point.graph_position, point_2.graph_position)
		):
			point.point_type |= GraphPoint.PointType.JUMP
			point_2.point_type |= GraphPoint.PointType.JUMP
			
			_astar_graph.connect_points(point.point_id, point_2.point_id)
			
			_astar_graph.set_point_weight_scale(point.point_id, 2.0)
			_astar_graph.set_point_weight_scale(point_2.point_id, 2.0)
			
			add_visual_point(local_to_map(point.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			add_visual_point(local_to_map(point_2.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			
			draw_debug_line(point.graph_position, point_2.graph_position, Color(0.077, 0.832, 1.0, 1.0))
	
func connect_diagonal_jump_left_edge_to_right_edge(point: GraphPoint, point_2: GraphPoint):
	
	if point.point_id == point_2.point_id:
		return
		
	if point.point_type & GraphPoint.PointType.LEFT_EDGE:
		
		if (	
				(point_2.point_type & GraphPoint.PointType.RIGHT_EDGE 
				or point_2.point_type & GraphPoint.PointType.JUMP)
				and point_2.graph_position.x < point.graph_position.x
				and point_2.graph_position.y > point.graph_position.y
				#and is_valid_jump(point.graph_position, point_2.graph_position)
		):
			point.point_type |= GraphPoint.PointType.JUMP
			point_2.point_type |= GraphPoint.PointType.JUMP
			
			_astar_graph.connect_points(point.point_id, point_2.point_id)
			
			_astar_graph.set_point_weight_scale(point.point_id, 2.0)
			_astar_graph.set_point_weight_scale(point_2.point_id, 2.0)
			
			add_visual_point(local_to_map(point.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			add_visual_point(local_to_map(point_2.graph_position), Color(0.416, 0.093, 0.636, 1.0), 0.5)
			
			draw_debug_line(point.graph_position, point_2.graph_position, Color(0.077, 0.832, 1.0, 1.0))
