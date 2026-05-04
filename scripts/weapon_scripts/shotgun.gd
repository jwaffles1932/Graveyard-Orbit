extends Node2D

const bullet_scene = preload("res://scenes/bullet.tscn")
@export var damage: int = 20
@export var bullet_speed: float = 200.0
@export var max_distance: float = 500.0
@export var fire_cooldown: float = 0.4
@export var bullet_num: int = 5
@export var spread: float = 0.2
@export var knockback_strength: int = 500

@onready var sprite = $Sprite2D
@onready var player = $"../.."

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
	
	var from_position = $Muzzle.global_position
	var to_position = get_global_mouse_position()
	
	# Calculating the knockback for the shotgun
	var from_player_position = player.global_position
	var knockback_direction = (to_position - from_player_position).normalized()
	
	var knockback = -knockback_direction * knockback_strength
	
	player.velocity += knockback
		
	# Clamp the minimum distance to stabilize direction
	if to_position.distance_to(from_position) < 100:
		to_position = from_position + (to_position - from_position).normalized() * 100
	
	var direction = (to_position - from_position).normalized()
	
	# Rotating the bullets to be able to shoot multiple
	for index in range(bullet_num):
		var bullet = bullet_scene.instantiate()
		bullet.damage = damage
		bullet.max_distance = max_distance
		
		print("Shooting bullet ", index)
		
		# Enable shooting multiple bullets in different directions
		var a = -spread + index * (2 * spread) / max(1, bullet_num - 1)
		var bullet_direction = direction.rotated(a)
		bullet.direction = bullet_direction
		bullet.speed = bullet_speed
		bullet.global_position = from_position
		bullet.rotation = bullet_direction.angle()
		
		owner.add_child(bullet)
		bullet.global_transform = $Muzzle.global_transform
