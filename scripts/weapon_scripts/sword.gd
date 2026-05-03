extends Node2D

@onready var hitbox = $Area2D
@onready var animation_player = $AnimationPlayer
@export var damage: int = 20
@export var attack_cooldown: float = 0.5

@export var health_component_path: NodePath
@onready var health_component := get_node(health_component_path)

#@export var enemy_health_component_path: NodePath
#@onready var enemy_health_component := get_node(enemy_health_component_path)

@onready var sprite = $Sprite2D
var can_attack: bool = true

func _ready() -> void:
	hitbox.monitoring = false

func attack():
	if !can_attack:
		return
	can_attack = false
	animation_player.play("attack")
	hitbox.monitoring = true
	await get_tree().create_timer(0.2).timeout
	hitbox.monitoring = false
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func _on_area_2d_body_entered(body):
	if body.has_method("take_damage"):
		var initial_health = body.get_node("HealthComponent").get_current_health()   
		
		var player = get_parent().get_parent()
		var player_current_health = player.get_node("HealthComponent").get_current_health()
		var player_max_health = player.get_node("HealthComponent").get_max_health()
		
		body.take_damage(damage)
		
		if initial_health <= 0 and player_current_health < player_max_health:			
			player.get_node("HealthComponent").set_current_health(player_current_health + 2)
