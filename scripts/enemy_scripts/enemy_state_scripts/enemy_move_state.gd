class_name EnemyMoveState extends EnemyState

static var state_name = "EnemyMoveState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	animation_player.play("enemy_move")

func state_physics_process(_delta: float) -> void:
	if navigator._moving_to == null:
		state_machine.transition(EnemyIdleState.state_name)
		return
	elif navigator.is_jump_gap():
		state_machine.transition(EnemyJumpState.state_name)
		return
		
	enemy.velocity.x = enemy.direction.x * enemy.movement_stats.move_speed 
