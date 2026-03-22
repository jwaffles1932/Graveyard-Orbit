extends Area2D

var damage = 10
var max_distance = 500.0
var _distance_travelled = 0.0
var speed = 300.0

func _physics_process(delta: float) -> void:
	var movement = transform.x * speed * delta
	position += movement
	_distance_travelled += movement.length()
	
	if _distance_travelled >= max_distance:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
