class_name Pathfinder extends Node

const TILE_MAP_GROUP_NAME: String = "PathFindingLayer"
var graph: TileMapLayerGraph

## PATHFINDING LOGIC ##

func _ready() -> void:
	graph = get_tree().get_first_node_in_group(TILE_MAP_GROUP_NAME) as TileMapLayerGraph
 
func get_new_path(start: Vector2, target: Vector2) -> Array:
	if start == null or target == null:
		return []
	
	var start_point: int = graph._astar_graph.get_closest_point(start)
	var target_point: int = graph._astar_graph.get_closest_point(target)
	
	if start_point == -1 or target_point == -1:
		return []
	
	var id_path: PackedInt64Array = graph._astar_graph.get_id_path(start_point, target_point)
	
	var path_stack: Array[TileMapLayerGraph.GraphPoint] = []
	
	if id_path.size() == 0:
		return path_stack
	
	for id in id_path:
		path_stack.append(graph._graph_points_by_id[id])
		
	return reverse_path_stack(path_stack)
	
func reverse_path_stack(path_stack: Array[TileMapLayerGraph.GraphPoint]) -> Array[TileMapLayerGraph.GraphPoint]:
	var copy_of_stack: Array[TileMapLayerGraph.GraphPoint] = path_stack.duplicate()
	var path_stack_reversed: Array[TileMapLayerGraph.GraphPoint] = []

	while copy_of_stack.size() > 0:
		path_stack_reversed.append(copy_of_stack.pop_back())

	return path_stack_reversed
