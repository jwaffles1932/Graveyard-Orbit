extends Node2D

const bullet_scene = preload("res://scenes/bullet.tscn")
@export var damage: int = 20
@export var bullet_speed: float = 200.0
@export var max_distance: float = 500.0
@export var fire_cooldown: float = 0.4
@export var bullet_num: int = 5
@export var spread: float = 0.2

@onready var weapon = $".."

var can_shoot: bool = true

func attack():
	if !can_shoot:
		return
	can_shoot = false
	shoot()
	await get_tree().create_timer(fire_cooldown).timeout
	can_shoot = true

func shoot():
	print("Shooting from position: ", global_position)
	
	var from_position = weapon.global_position
	var to_position = get_global_mouse_position()
	var direction = (to_position - from_position).normalized()
	
	# Rotating the bullets to be able to shoot multiple
	for index in range(bullet_num):
		var bullet = bullet_scene.instantiate()
		bullet.speed = bullet_speed
		bullet.damage = damage
		bullet.max_distance = max_distance
		
		print("Shooting bullet ", index)
		
		# Enable shooting multiple bullets in different directions
		var a = -spread + index * (2 * spread) / max(1, bullet_num - 1)
		var bullet_direction = direction.rotated(a)
		bullet.speed = bullet_speed * bullet_direction
		bullet.global_position = weapon.global_position
		bullet.rotation = bullet_direction.angle()
		
		get_tree().current_scene.add_child(bullet)
