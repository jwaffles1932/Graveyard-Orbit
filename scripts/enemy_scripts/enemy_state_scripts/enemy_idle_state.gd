class_name EnemyIdleState extends EnemyState

static var state_name = "EnemyIdleState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	animation_player.play("enemy_idle")
	enemy.handle_direction_facing()

func state_physics_process(_delta: float) -> void:
	if navigator._moving_to != null:
		state_machine.transition(EnemyMoveState.state_name)
		return
	
	if enemy.velocity.x != 0:
		enemy.velocity.x = move_toward(enemy.velocity.x, 0, movement_stats.move_speed)
