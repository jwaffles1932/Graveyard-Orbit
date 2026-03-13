# wave_manager.gd
extends Node

@export var enemy_scene: PackedScene
@export var spawn_points: Array[Marker2D] = []

var current_wave = 0
var enemies_alive = 0

func _ready():
	start_wave()

func start_wave():
	current_wave += 1
	print("Starting wave ", current_wave)
	var enemy_count = 4 + (current_wave - 1) * 2  # adds 2 enemies per wave
	for i in enemy_count:
		var point = spawn_points[i % spawn_points.size()]
		spawn_enemy(point.global_position)

func spawn_enemy(pos: Vector2):
	var enemy = enemy_scene.instantiate()
	enemy.global_position = pos
	get_parent().add_child.call_deferred(enemy)
	enemies_alive += 1
	enemy.health.health_depleted.connect(enemy_died)

func enemy_died():
	enemies_alive -= 1
	print("Enemy died, ", enemies_alive, " remaining")
	if enemies_alive <= 0:
		print("Wave ", current_wave, " complete!")
		await get_tree().create_timer(2.0).timeout  # 2 second break between waves
		start_wave()
