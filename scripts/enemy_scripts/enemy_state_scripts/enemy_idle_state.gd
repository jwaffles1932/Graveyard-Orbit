class_name EnemyIdleState extends EnemyState

static var state_name = "EnemyIdleState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	animation_player.play("enemy_idle")

func state_physics_process(_delta: float) -> void:
	if enemy.horizontal_direction != Vector2.ZERO:
		state_machine.transition(EnemyMoveState.state_name)
