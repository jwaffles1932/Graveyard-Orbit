extends Node2D

const bullet_scene = preload("res://scenes/bullet.tscn")
@export var damage: int = 80
@export var bullet_speed: float = 800.0
@export var max_distance: float = 600.0
@export var fire_cooldown: float = 1.5

@onready var sprite = $Sprite2D
@onready var weapon = $".."
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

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
	
	# Implemented this to make it work for shotgun
	var from_position = $Muzzle.global_position
	var to_position = get_global_mouse_position()
	
	# Clamp the minimum distance to stabilize direction
	if to_position.distance_to(from_position) < 100:
		to_position = from_position + (to_position - from_position).normalized() * 100
	
	var direction = (to_position - from_position).normalized()
	
	var bullet = bullet_scene.instantiate()
	bullet.speed = bullet_speed
	bullet.damage = damage
	bullet.direction = direction
	bullet.max_distance = max_distance
	bullet.global_position = from_position
	bullet.rotation = direction.angle()
	bullet.penetration = 3
	bullet.knockback_strength = 500
	bullet.armorpiercing = true
	
	owner.add_child(bullet)
	bullet.global_transform = $Muzzle.global_transform
	audio_player.play()
