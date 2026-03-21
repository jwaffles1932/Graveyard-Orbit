class_name Pathfinding extends Node

@export var graph: TileMapLayerGraph

## PATHFINDING LOGIC ##

func get_new_path(start: TileMapLayerGraph.GraphPoint, target: TileMapLayerGraph.GraphPoint) -> Array:
	if start == null or target == null:
		return []
	
	var id_path: PackedInt64Array = graph._astar_graph.get_id_path(start.point_id, target.point_id)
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
