class_name EnemyDeathState extends EnemyState

static var state_name = "EnemyDeathState"

func get_state_name() -> String:
	return state_name

func enter() -> void:
	animation_player.play("enemy_death")
	enemy.handle_direction_facing()
	
func state_process(_delta: float) -> void:
	if !animation_player.is_playing():
		enemy.queue_free()

func state_physics_process(_delta: float) -> void:
	if enemy.velocity != Vector2.ZERO:
		enemy.velocity = Vector2.ZERO

func exit() -> void:
	enemy.queue_free()
