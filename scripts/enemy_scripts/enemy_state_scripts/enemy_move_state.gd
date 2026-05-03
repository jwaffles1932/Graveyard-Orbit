class_name EnemyMoveState extends EnemyState
static var state_name = "EnemyMoveState"

func get_state_name() -> String:
	return state_name
	
func state_process(_delta: float) -> void:
	animation_player.play("enemy_move")
	enemy.handle_direction_facing()
	
	var dist = enemy.global_position.distance_to(enemy._player.global_position)
	if dist <= enemy.attack_range:
		state_machine.transition("EnemyAttackState")
		
func state_physics_process(_delta: float) -> void:
	if navigator._moving_to == null:
		state_machine.transition(EnemyIdleState.state_name)
		return
		
	enemy.velocity.x = enemy.direction * enemy.movement_stats.move_speed
