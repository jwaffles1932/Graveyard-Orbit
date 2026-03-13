extends Node

@export var enemy_scene: PackedScene
@export var spawn_points: Array[Marker2D] = []
@export var min_spawn_distance: float = 200.0

var current_wave = 0
var enemies_alive = 0

func _ready():
	start_wave()

func start_wave():
	current_wave += 1
	print("Starting wave ", current_wave)
	var enemy_count = 4 + (current_wave - 1) * 2
	for i in enemy_count:
		spawn_enemy(get_spawn_position())

func get_spawn_position() -> Vector2:
	var player = get_tree().get_first_node_in_group("player")
	var player_pos = player.global_position
	
	# Filter spawn points far enough from player
	var valid_points = spawn_points.filter(func(p):
		return p.global_position.distance_to(player_pos) >= min_spawn_distance
	)
	
	# Fall back to all points if none are valid
	if valid_points.is_empty():
		valid_points = spawn_points
	
	return valid_points[randi() % valid_points.size()].global_position

func spawn_enemy(pos: Vector2):
	var enemy = enemy_scene.instantiate()
	enemy.global_position = pos
	get_parent().add_child.call_deferred(enemy)
	enemies_alive += 1
	enemy.health.health_depleted.connect(enemy_died)
	enemy.health.health_depleted.connect(enemy.die)

func enemy_died():
	enemies_alive -= 1
	print("Enemy died, ", enemies_alive, " remaining")
	if enemies_alive <= 0:
		print("Wave ", current_wave, " complete!")
		await get_tree().create_timer(2.0).timeout
		start_wave()
