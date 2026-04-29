class_name EnemyFallState extends EnemyState

static var state_name = "EnemyFallState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	pass
	
func state_physics_process(_delta: float) -> void:
	if enemy.is_on_floor():
		if navigator._moving_to == null:
			state_machine.transition(EnemyIdleState.state_name)
		else:
			state_machine.transition(EnemyMoveState.state_name)
		
