class_name EnemyMoveState extends EnemyState

static var state_name = "EnemyMoveState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	animation_player.play("enemy_move")

func state_physics_process(_delta: float) -> void:
	if enemy.horizontal_direction == Vector2.ZERO:
		state_machine.transition(EnemyIdleState.state_name)
	pass
	#var horizontal_vector: Vector2 = enemy.horizontal_direction * enemy.movement_stats.move_speed
		
	#if enemy.horizontal_direction != Vector2.ZERO:
		#enemy.velocity.x = horizontal_vector.x
			
