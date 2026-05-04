extends Node

# Add all 4 enemy scenes in the Inspector (normal, armor, shield, tanky)
@export var enemy_scenes: Array[PackedScene] = []
# Ratios must add up to 1.0 — adjust to taste
@export var enemy_ratios: Array[float] = [0.7, 0.1, 0.1, 0.1]
@export var spawn_points: Array[Marker2D] = []
@export var min_spawn_distance: float = 200.0
@export var max_on_screen: int = 20
@export var wave_cap: int = 100

var current_wave = 0
var enemies_alive = 0
var enemies_remaining_to_spawn = 0

@onready var controller = $/root/LevelContainer
var hud : Control

func _ready():
	controller.is_ready.connect(_on_controller_ready)

func _on_controller_ready(p, h) -> void:
	hud = h
	call_deferred("start_wave")

func start_wave():
	current_wave += 1
	var total = min(4 + (current_wave - 1) * 2, wave_cap)
	enemies_remaining_to_spawn = total
	enemies_alive = 0
	hud.update_wave(current_wave)
	hud.update_enemies(total)
	print("Starting wave ", current_wave, " — total enemies: ", total)
	spawn_batch()

func spawn_batch():
	while enemies_alive < max_on_screen and enemies_remaining_to_spawn > 0:
		await get_tree().create_timer(1).timeout
		spawn_enemy(get_spawn_position())

func get_spawn_position() -> Vector2:
	var pl = get_parent().player
	var player_pos = pl.global_position
	var valid_points = spawn_points.filter(func(p):
		return p.global_position.distance_to(player_pos) >= min_spawn_distance
	)
	if valid_points.is_empty():
		valid_points = spawn_points
	return valid_points[randi() % valid_points.size()].global_position

func pick_enemy_scene() -> PackedScene:
	var roll = randf()
	var cumulative = 0.0
	for i in range(enemy_scenes.size()):
		cumulative += enemy_ratios[i]
		if roll < cumulative:
			return enemy_scenes[i]
	return enemy_scenes[0]

func spawn_enemy(pos: Vector2):
	var enemy = pick_enemy_scene().instantiate()
	enemy.global_position = pos
	get_parent().add_child.call_deferred(enemy)
	enemy.health.health_depleted.connect(enemy_died)
	enemies_alive += 1
	enemies_remaining_to_spawn -= 1
	hud.update_enemies(enemies_alive + enemies_remaining_to_spawn)

func enemy_died():
	enemies_alive -= 1
	hud.update_enemies(enemies_alive + enemies_remaining_to_spawn)
	print("Alive: ", enemies_alive, " | Still to spawn: ", enemies_remaining_to_spawn)
	#if enemies_remaining_to_spawn > 0:
		#await get_tree().create_timer(1).timeout
		#spawn_enemy(get_spawn_position())
	if enemies_alive <= 0:
		print("Wave ", current_wave, " complete!")
		await get_tree().create_timer(2.0).timeout
		start_wave()
