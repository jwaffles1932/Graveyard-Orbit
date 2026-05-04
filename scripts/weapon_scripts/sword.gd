extends Node2D

@onready var hitbox = $Area2D
@onready var animation_player = $AnimationPlayer
@export var damage: int = 20
@export var attack_cooldown: float = 0.5
@export var knockback_strength: int = 300

@onready var player = $"../.."
@onready var sprite = $Sprite2D
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer
var can_attack: bool = true

func _ready() -> void:
	hitbox.monitoring = false

func attack():
	if !can_attack:
		return
	
	can_attack = false
	animation_player.play("attack")
	audio_player.play()
	hitbox.monitoring = true
	await get_tree().create_timer(0.2).timeout
	hitbox.monitoring = false
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
	

func _on_area_2d_body_entered(body):
	if body.has_method("take_damage"):
		var player_current_health = player.get_node("HealthComponent").get_current_health()
		var player_max_health = player.get_node("HealthComponent").get_max_health()
		
		# Knockback for enemies with the sword
		var from_player_position = player.global_position
		var to_position = get_global_mouse_position()
		var knockback_direction = (to_position - from_player_position).normalized()
		var knockback = knockback_direction * knockback_strength
		
		body.velocity += knockback
		
		#false on armorpiercing
		body.take_damage(damage, false)
		
		var enemy_health = body.get_node("HealthComponent").get_current_health()   

		if enemy_health <= 0 and player_current_health < player_max_health:
			player.get_node("HealthComponent").set_current_health(player_current_health + 1)
