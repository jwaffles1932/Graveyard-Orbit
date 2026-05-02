class_name EnemyJumpState extends EnemyState

static var state_name = "EnemyJumpState"

var _is_jumping: bool = false

func get_state_name() -> String:
	return state_name

func enter() -> void:
	
	if enemy.is_on_floor():
		var jump_vector: Vector2 = jump_calculation()
		print(jump_vector)
		enemy.velocity = jump_vector
		
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	#animation_player.play("enemy_jump")
	pass
	
func state_physics_process(_delta: float) -> void:
	
	if enemy.is_on_floor() and _is_jumping:
		if navigator._moving_to == null:
			state_machine.transition(EnemyIdleState.state_name)
		else:
			state_machine.transition(EnemyMoveState.state_name)

func exit() -> void:
	_is_jumping = false
	
func jump_calculation() -> Vector2:
	var start: Vector2 = navigator._coming_from.graph_position
	var end: Vector2 = navigator._moving_to.graph_position
	
	var g = 980
	
	var x_distance: float = end.x - start.x
	var y_distance: float = end.y  - start.y 
	var theta: float = atan2(-y_distance, x_distance)
	print(theta)
	
	var denom: float = 2 * (x_distance * tan(theta) - y_distance)
	var initial_velocity: float = (x_distance / cos(theta)) * sqrt(g / denom)
	var time: float = x_distance / (initial_velocity * cos(theta))
 	
	var x_velocity: float = initial_velocity * cos(theta)
	var y_velocity: float = initial_velocity * sin(theta) - g * time
	
	return Vector2(x_velocity, y_velocity)
	
	
func jump_calculation2() -> Vector2:
	var start: Vector2 = navigator._coming_from.graph_position
	var end: Vector2 = navigator._moving_to.graph_position
	
	var g = enemy._gravity
	
	var y_distance = 0
	
	return Vector2.ZERO
