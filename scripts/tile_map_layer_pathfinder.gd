class_name TileMapLayerPathFinder extends TileMapLayer

# filepath for graph point icon scene
const GRAPH_POINT_SCENE_FILEPATH: String = "res://scenes/graph_point.tscn"

class GraphPoint:
	var is_left_edge: bool
	var is_right_edge: bool
	var is_left_wall: bool
	var is_right_wall: bool
	var is_fall_point: bool
	var is_positon_point: bool
	var point_id: int
	var graph_position: Vector2
	
	func _init(_point_id: int, _graph_position: Vector2) -> void:
		self.point_id = _point_id
		self.graph_position = _graph_position
		

# If the graph points and lines should be drawn
@export var _show_debug_graph: bool = true
# Distance between two tiles to count as a jump
@export var _jump_distance: int = 4
# Height between two tiles to connect a jump                       
@export var _jump_height: int = 4
# Map boundary to draw graph in(optional)
@export var _map_boundary: Array[Vector2i]

## Set to 1 when the collision shape of the characters are smalller than the tile size /
## If the collision shape of the characters are larger than the tile size, set it to be larger than
## than the smallest multiple of their ratio, else characters won't fall down when they reach the edge
## e.g. char size is 20px in the x-axis, and tile size is 16px, set this to 2 (16 * 2 > 20)  
@export var fall_tile_horizontal_scan = 1
#=====================================

# The collision layer for the tiles
const COLLISION_LAYER: int = 0 
# TileMap defines an empty space as -1
const CELL_IS_EMPTY: int = -1
# Max number of tiles to scan downwards for a solid tile 
const MAX_TILE_FALL_SCAN_DEPTH = 500

var _astar_graph: AStar2D = AStar2D.new()
var _points_list: Array[GraphPoint]
var _used_tiles: Array[Vector2i]
var _graph_point: PackedScene

func _ready():
	_used_tiles = get_used_cells()
	_graph_point = load(GRAPH_POINT_SCENE_FILEPATH)
	build_graph()

func build_graph() -> void:
	add_graph_points()
	
	if !(_show_debug_graph):
		connect_points()


func draw_debug_line(to: Vector2, from: Vector2, color: Color) -> void:
	if _show_debug_graph:
		draw_line(to, from, color)
		

func _draw():
	# If the debug graph should be visible
	if _show_debug_graph:
		connect_points()

func add_graph_points() -> void:
	for tile in _used_tiles:
		add_left_edge_point(tile)
		add_right_edge_point(tile)
		add_left_wall_point(tile)
		add_right_wall_point(tile)
		add_fall_point(tile)

## HELPER FUNCTIONS ##

func is_tile_in_graph(tile: Vector2i) -> int:
	
	var tile_local_positon: Vector2 = map_to_local(tile)
	
	if _astar_graph.get_point_count() > 0:
		var point_id: int = _astar_graph.get_closest_point(tile_local_positon)
		
		# If tile already exists in the graph return the point's id
		if _astar_graph.get_point_position(point_id) == tile_local_positon:
			return point_id
		
	# Return -1 if the tile has not been made a point in the graph
	return -1

func tile_above_exists(tile: Vector2i) -> bool:
	
	# Check to see if a tile doesn't exist above a given tile (y-1)
	if (get_cell_source_id(Vector2i(tile.x, tile.y - 1)) == CELL_IS_EMPTY):
		return false   # If it's empty, return false
	
	return true

func get_graph_point(tile: Vector2i) -> GraphPoint:
	
	for point in _points_list:
		if point.graph_position == map_to_local(tile):
			
			return point
		
	return null
	
func get_graph_point_at_position(pos: Vector2) -> GraphPoint:
	# Create a new point with a default id of -10000
	var new_graph_point = GraphPoint.new(-10000, pos)
	new_graph_point.is_positon_point = true
	
	var tile: Vector2i = local_to_map(pos)
	
	# Check if there's a tile below
	if get_cell_source_id(Vector2i(tile.x, tile. y + 1)) != CELL_IS_EMPTY:
		
		# Check for wall tiles
		if get_cell_source_id(Vector2i(tile.x - 1, tile.y)) != CELL_IS_EMPTY:
			new_graph_point.is_left_wall = true
		
		if get_cell_source_id(Vector2i(tile.x + 1, tile.y)) != CELL_IS_EMPTY:
			new_graph_point.is_right_wall = true
		
		# Check for edge tiles
		if get_cell_source_id(Vector2i(tile.x - 1, tile.y + 1)) == CELL_IS_EMPTY:
			new_graph_point.is_left_edge = true
		
		if get_cell_source_id(Vector2i(tile.x + 1, tile.y + 1)) == CELL_IS_EMPTY:
			new_graph_point.is_right_egde = true
			
	return new_graph_point
	
func get_graph_point_by_id(point_id: int) -> GraphPoint:
	for point in _points_list:
		if point.point_id == point_id:
			return point
	return null

func add_visual_point(tile: Vector2i, color: Color = Color.TRANSPARENT, scale_factor: float = 1.0) -> void:
	#If the graph should not be shown, return out of the method
	if (!_show_debug_graph): return
	
	var visual_point: Sprite2D = _graph_point.instantiate() as Sprite2D
	
	# If a custom color has been passed in change the point color to custom color
	if (color !=  Color.TRANSPARENT):
		visual_point.modulate = color;    
		
	# If a custom scale has been passed in, and it is within valid range
	if (scale_factor != 1.0 && scale_factor > 0.1):
		visual_point.scale = Vector2(scale_factor, scale_factor) 
		
	visual_point.position = map_to_local(tile);    
	add_child(visual_point) 
					 
## PATHFINDING ##

func reverse_path_stack(path_stack: Array[GraphPoint]) -> Array[GraphPoint]:
	var copy_of_stack: Array[GraphPoint] = path_stack.duplicate()
	var path_stack_reversed: Array[GraphPoint]

	while copy_of_stack.size() > 0:
		path_stack_reversed.append(copy_of_stack.pop_back())

	return path_stack_reversed
		

func get_platform_2d_path(start: Vector2, target: Vector2) -> Array[GraphPoint]:
	var path_stack: Array[GraphPoint]
	
	# Find the ID path from the AStar graph
	var id_path: Array = _astar_graph.get_id_path(
		_astar_graph.get_closest_point(start),
		_astar_graph.get_closest_point(target))
	
	# Return empty path if no path is found
	if id_path.size() <= 0:
		return path_stack
		
	var start_point: GraphPoint = get_graph_point_at_position(start)
	var target_point: GraphPoint = get_graph_point_at_position(target)
	var num_points_in_path: int = id_path.size()
	
	for i in range(num_points_in_path):
		var current_point: GraphPoint = get_graph_point_by_id(id_path[i])
		
		if num_points_in_path == 1:
			continue
		
		if i == 0 and num_points_in_path >= 2:
			var second_point: GraphPoint = get_graph_point_by_id(id_path[i + 1])
			if (
					start_point.graph_position.distance_to(second_point.graph_position) 
					< current_point.graph_position.distance_to(second_point.graph_position)
			):
				path_stack.append(start_point)
				continue
				
		elif i == num_points_in_path - 1 and num_points_in_path >= 2:
			var second_to_last_point: GraphPoint = get_graph_point_by_id(id_path[i - 1])
			if (
					target_point.graph_position.distance_to(second_to_last_point.graph_position)
					< current_point.graph_position.distance_to(second_to_last_point.graph_position)
			):
				continue
			else:
				path_stack.append(current_point)
				break
				
		path_stack.append(current_point)
	
	path_stack.append(target_point)
	return reverse_path_stack(path_stack)

## ADD TILE EDGE AND WALL POINTS ##

func add_left_edge_point(tile: Vector2i) -> void:
	# If there is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Check to see if tile to the left is empty
	if get_cell_source_id(Vector2i(tile.x - 1, tile.y)) == CELL_IS_EMPTY:
		var walkable_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(walkable_tile)
		
		# If tile has not been added get next available point and the tile
		if existing_point_id == -1:
			var point_id: int = _astar_graph.get_available_point_id()
			var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(walkable_tile) as Vector2i)
			
			graph_point.is_left_edge = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(walkable_tile) as Vector2i)
			
			add_visual_point(walkable_tile)
		else:
			#flag that it's a left edge
			for point in _points_list:
				if point.point_id == existing_point_id:
					point.is_left_edge = true
			
			add_visual_point(walkable_tile, Color("#73eff7"))


func add_right_edge_point(tile: Vector2i) -> void:
	# If there is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Check to see if tile to the right is empty
	if get_cell_source_id(Vector2i(tile.x + 1, tile.y)) == CELL_IS_EMPTY:
		var walkable_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(walkable_tile)
		
		# If tile has not been added get next available point and the tile
		if existing_point_id == -1:
			var point_id: int = _astar_graph.get_available_point_id()
			var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(walkable_tile) as Vector2i)
			
			graph_point.is_right_edge = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(walkable_tile) as Vector2i)
			
			add_visual_point(walkable_tile, Color("#94b0c2"))
		else:
			# Flag that it's a right edge
			for point in _points_list:
				if point.point_id == existing_point_id:
					point.is_right_edge = true
			
			add_visual_point(walkable_tile, Color("#ffcd75"))


func add_left_wall_point(tile: Vector2i) -> void:
	# If there is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Cell to the left of the walkable space is filled then it is next to a wall 
	if get_cell_source_id(Vector2i(tile.x - 1, tile.y - 1)) != CELL_IS_EMPTY:
		var  walkable_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(walkable_tile)
		
		# If tile has not been added get next available point and add the tile
		if existing_point_id == -1:
			var point_id = _astar_graph.get_available_point_id()
			var graph_point = GraphPoint.new(point_id, map_to_local(walkable_tile) as Vector2i)
			
			graph_point.is_left_wall = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(walkable_tile) as Vector2i)
			
			add_visual_point(walkable_tile, Color(0, 0, 0, 1))
		else:
			for point in _points_list:
				# Flag that it's a left wall
				if point.point_id == existing_point_id:
					point.is_left_wall = true
			
			add_visual_point(walkable_tile, Color(0, 0, 1, 1), .45) # Add a blue small point


func add_right_wall_point(tile: Vector2i) -> void:
	# If there is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Cell to the right of the walkable space is filled then it is next to a wall 
	if get_cell_source_id(Vector2i(tile.x + 1, tile.y - 1)) != CELL_IS_EMPTY:
		var  walkable_tile: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(walkable_tile)
		
		# If tile has not been added get next available point and add the tile
		if existing_point_id == -1:
			var point_id = _astar_graph.get_available_point_id()
			var graph_point = GraphPoint.new(point_id, map_to_local(walkable_tile) as Vector2i)
			
			graph_point.is_right_wall = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(walkable_tile) as Vector2i)
			
			add_visual_point(walkable_tile, Color(0, 0, 0, 1))
		else:
			for point in _points_list:
				# Flag that it's a right wall
				if point.point_id == existing_point_id:
					point.is_right_wall = true
					
			add_visual_point(walkable_tile, Color("#566c86"), .65)

## ADD FALL POINTS ##

func get_fall_point_scan_start(tile: Vector2i) -> Vector2i:
	var tile_above: Vector2i = Vector2i(tile.x, tile.y - 1)
	var point: GraphPoint = get_graph_point(tile_above)
	
	
	if point == null:
		return Vector2i.MAX # This represents the not found state
	
	var tile_scan: Vector2i = Vector2i.ZERO
	
	if point.is_left_edge:
		# Start scan to the left of the edge
		tile_scan = Vector2i(tile.x - fall_tile_horizontal_scan, tile.y - 1)
		return tile_scan
	elif point.is_right_edge:
		# Start scan to the right of the edge
		tile_scan = Vector2i(tile.x + fall_tile_horizontal_scan, tile.y - 1)
		return tile_scan
		
	return Vector2i.MAX


func find_fall_point(tile: Vector2i) -> Vector2i:
	var scan = get_fall_point_scan_start(tile)
	
	if scan == Vector2i.MAX:
		return Vector2i.MAX
	
	var fall_tile: Vector2i = Vector2i.MAX
	
	for i in MAX_TILE_FALL_SCAN_DEPTH:
		if get_cell_source_id(Vector2i(scan.x, scan.y + 1)) != CELL_IS_EMPTY:
			fall_tile = scan
			break
		
		scan.y += 1
		
	return fall_tile


func add_fall_point(tile: Vector2i) -> void:
	var fall_tile: Vector2i = find_fall_point(tile) 
	
	if fall_tile == Vector2i.MAX:
		return
	
	var exsiting_point_id: int = is_tile_in_graph(fall_tile)
	
	if exsiting_point_id == -1:
		var point_id: int = _astar_graph.get_available_point_id()
		var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(fall_tile) as Vector2i)
		
		graph_point.is_fall_point = true
		
		_points_list.append(graph_point)
		_astar_graph.add_point(point_id, map_to_local(fall_tile) as Vector2i)
		add_visual_point(fall_tile, Color(1, .35, .1, 1), .35)
	else:
		for point in _points_list:
			if point.point_id == exsiting_point_id:
				point.is_fall_point = true
		
			add_visual_point(fall_tile, Color("#ef7d57"), .3)

## CONNECT GRAPH POINTS ##

func connect_points() -> void:
	for point in _points_list:
		connect_horizontal_points(point)
		connect_jump_points(point)
		connect_fall_point(point)


func connect_horizontal_points(p1: GraphPoint) -> void:

	if (p1.is_left_edge or p1.is_left_wall or p1.is_fall_point):
		
		var closest_point: GraphPoint = null
		
		for p2 in _points_list:
			if p1.point_id == p2.point_id:
				continue
			
			if (
					(p2.is_right_edge or p2.is_right_wall or p2.is_fall_point) 
					and (p2.graph_position.y == p1.graph_position.y 
					and p2.graph_position.x > p1.graph_position.x)
			):
				
				if closest_point == null:
					closest_point = GraphPoint.new(p2.point_id, p2.graph_position)
				
				if p2.graph_position.x < closest_point.graph_position.x:
					closest_point.graph_position = p2.graph_position
					closest_point.point_id = p2.point_id
					
			if closest_point != null:
					
				if (!horizontal_connection_cannot_be_made(p1.graph_position as Vector2i, 
					closest_point.graph_position as Vector2i)):
			
					_astar_graph.connect_points(p1.point_id, closest_point.point_id)
					draw_debug_line(p1.graph_position, closest_point.graph_position, Color(0, 1, 0, 1))


func connect_jump_points(p1: GraphPoint) -> void:
	for p2 in _points_list:
		connect_horizontal_platform_jumps(p1, p2)
		connect_diagonal_jump_right_edge_to_left_edge(p1, p2)
		connect_diagonal_jump_left_edge_to_right_edge(p1, p2)


func connect_horizontal_platform_jumps(p1: GraphPoint, p2: GraphPoint) -> void:
	if p1.point_id == p2.point_id:
		return
	
	if (p1.graph_position.y == p2.graph_position.y) and (p1.is_right_edge and p2.is_left_edge):
		
		if p2.graph_position.x > p1.graph_position.x:
			var p1_map: Vector2i = local_to_map(p1.graph_position)
			var p2_map: Vector2i = local_to_map(p2.graph_position)
			
			if p1_map.distance_to(p2_map) <= _jump_distance:
				_astar_graph.connect_points(p1.point_id, p2.point_id)
				draw_debug_line(p1.graph_position, p2.graph_position, Color(0, 1, 0, 1))


func connect_diagonal_jump_right_edge_to_left_edge(p1: GraphPoint, p2: GraphPoint) -> void:
	if p1.is_right_edge:
		var p1_map: Vector2i = local_to_map(p1.graph_position)
		var p2_map: Vector2i = local_to_map(p2.graph_position)
		
		if (	
				p2.is_left_edge
				and p2.graph_position.x > p1.graph_position.x
				and p2.graph_position.y > p1.graph_position.y
				and p2_map.distance_to(p1_map) < _jump_distance
		):
			_astar_graph.connect_points(p1.point_id, p2.point_id)
			draw_debug_line(p1.graph_position, p2.graph_position, Color(0, 1, 0, 1))


func connect_diagonal_jump_left_edge_to_right_edge(p1: GraphPoint, p2: GraphPoint) -> void:
	if p1.is_left_edge:
		var p1_map: Vector2i = local_to_map(p1.graph_position)
		var p2_map: Vector2i = local_to_map(p2.graph_position)
		
		if (	
				p2.is_right_edge
				and p2.graph_position.x < p1.graph_position.x
				and p2.graph_position.y > p1.graph_position.y
				and p2_map.distance_to(p1_map) < _jump_distance
		):
			_astar_graph.connect_points(p1.point_id, p2.point_id)
			draw_debug_line(p1.graph_position, p2.graph_position, Color(0, 1, 0, 1))


func connect_fall_point(p1: GraphPoint) -> void:
	if p1.is_left_edge or p1.is_right_edge:
		
		# find_fall_points expects the exact tile coordinate. The points in the graph is one tile above: y-1
		# Therefore we adjust the y position with: y += 1
		var tile_pos: Vector2i = local_to_map(p1.graph_position)
		tile_pos.y += 1  # Adjust because graph point is one tile above
		
		var fall_point: Vector2i = find_fall_point(tile_pos)
		if fall_point != Vector2i.MAX:
			
			var graph_point: GraphPoint = get_graph_point(fall_point)
			var p1_map: Vector2i = local_to_map(graph_point.graph_position)
			var p2_map: Vector2i = local_to_map(p1.graph_position)
			
			if p1_map.distance_to(p2_map) <= _jump_height:
				_astar_graph.connect_points(p1.point_id, graph_point.point_id)
				draw_debug_line(p1.graph_position, graph_point.graph_position, Color(0, 1, 0, 1))
			else:
				# Only allow edge -> fall_tile direction
				_astar_graph.connect_points(p1.point_id, graph_point.point_id, false) 
				draw_debug_line(p1.graph_position, graph_point.graph_position, Color(1, 1, 0, 1))


func horizontal_connection_cannot_be_made(p1: Vector2i, p2: Vector2i) -> bool:
	var start_scan: Vector2i = local_to_map(p1)
	var end_scan: Vector2i = local_to_map(p2)
	
	for i in range(start_scan.x, end_scan.x):
		# Checks if the connection will be made through a wall or across a gap
		# Connection will not be made if this is the case
		if (get_cell_source_id(Vector2i(i, start_scan.y)) != CELL_IS_EMPTY or 
			get_cell_source_id(Vector2i(i, start_scan.y + 1)) == CELL_IS_EMPTY):
				
			return true
			
	return false
