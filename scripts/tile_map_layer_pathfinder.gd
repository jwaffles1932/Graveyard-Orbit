class_name TileMapLayerPathFinder extends TileMapLayer

# filepath for graph point icon scene
const GRAPH_POINT_SCENE_FILEPATH: String = "res://scenes/graph_point.tscn"

class GraphPoint:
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
# Map boundary to draw graph in(optional)
@export var _map_boundary: Array[Vector2i]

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
		#connect_points()
		pass

func draw_debug_line() -> void:
	pass
	
func add_graph_points() -> void:
	for tile in _used_tiles:
		add_left_edge_point(tile)
		add_right_edge_point(tile)


func is_tile_in_graph(tile: Vector2i) -> int:
	var tile_local_positon: Vector2 = map_to_local(tile)
	
	if _astar_graph.get_point_count() > 0:
		var point_id: int = _astar_graph.get_closest_point(tile_local_positon)
		
		# If tile already exists in the graph return the point's id
		if _astar_graph.get_point_position(point_id) == tile_local_positon:
			return point_id
		
	# Return -1 if the tile has not been made a point in the graph
	return -1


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


## ADD TILE EDGE AND WALL POINTS ##

func add_left_edge_point(tile: Vector2i) -> void:
	# If the is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Check to see if tile to the left is empty
	if get_cell_source_id(Vector2i(tile.x - 1, tile.y)) == CELL_IS_EMPTY:
		var tile_above: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(tile_above)
		
		# If tile has not been added get next available point and the tile
		if existing_point_id == -1:
			var point_id: int = _astar_graph.get_available_point_id()
			var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(tile_above) as Vector2i)
			
			graph_point.is_point_left_edge = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(tile_above) as Vector2i)
			
			add_visual_point(tile_above)
		else:
			#flag that it's a left edge
			for point in _points_list:
				if point.point_id == existing_point_id:
					point.is_point_left_edge = true
			
			add_visual_point(tile_above, Color("#73eff7"))


func add_right_edge_point(tile: Vector2i):
	# If the is a tile above the current tile, not a walkable surface, so return
	if tile_above_exists(tile):
		return
		
	# Check to see if tile to the right is empty
	if get_cell_source_id(Vector2i(tile.x + 1, tile.y)) == CELL_IS_EMPTY:
		var tile_above: Vector2i = Vector2i(tile.x, tile.y - 1)
		
		# Check to see if tile is already in the graph
		var existing_point_id: int = is_tile_in_graph(tile_above)
		
		# If tile has not been added get next available point and the tile
		if existing_point_id == -1:
			var point_id: int = _astar_graph.get_available_point_id()
			var graph_point: GraphPoint = GraphPoint.new(point_id, map_to_local(tile_above) as Vector2i)
			
			graph_point.is_point_right_edge = true
			
			_points_list.append(graph_point)
			_astar_graph.add_point(point_id, map_to_local(tile_above) as Vector2i)
			
			add_visual_point(tile_above, Color("#94b0c2"))
		else:
			# Flag that it's a right edge
			for point in _points_list:
				if point.point_id == existing_point_id:
					point.is_point_right_edge = true
			
			add_visual_point(tile_above, Color("#ffcd75"))




func tile_above_exists(tile: Vector2i) -> bool:
	
	# Check to see if a tile doesn't exist above a given tile (y-1)
	if (get_cell_source_id(Vector2i(tile.x, tile.y - 1)) == CELL_IS_EMPTY):
		return false   # If it's empty, return false
	
	return true

 
