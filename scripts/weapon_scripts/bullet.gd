class_name Bullet extends Area2D

var direction: Vector2
var damage = 10
var max_distance = 500.0
var _distance_travelled = 0.0
var speed = 300.0
var penetration = 1
var knockback_strength = 100
var armorpiercing = false

func _physics_process(delta: float) -> void:
	var movement = direction * speed * delta
	position += movement
	_distance_travelled += speed * delta
	
	if _distance_travelled >= max_distance:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, armorpiercing)
		penetration -= 1
		body.velocity += direction.normalized() * knockback_strength
	
	if penetration == 0:
		queue_free()
	
	if body is TileMapLayer:
		queue_free()
	
func projectile_deflected() -> void:
	queue_free()
