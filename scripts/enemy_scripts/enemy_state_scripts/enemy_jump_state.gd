class_name EnemyJumpState extends EnemyState

static var state_name = "EnemyJumpState"

var _is_jumping: bool = false
var backup_velocity: float

func get_state_name() -> String:
	return state_name

func enter() -> void:
	
	if enemy.is_on_floor():
		
		var jump_vector: Vector2 = jump_calculation()
		backup_velocity = jump_vector.x
		enemy.velocity = jump_vector
		
		
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	#animation_player.play("enemy_jump")
	enemy.handle_direction_facing()
	
func state_physics_process(_delta: float) -> void:
	if !enemy.is_on_floor() and enemy.velocity.x == 0 and _is_jumping:
		enemy.velocity.x = backup_velocity
		return
		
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
	
	var g = enemy._gravity
	
	var x_distance: float = end.x - start.x
	var y_distance: float = end.y - start.y
	var max_height: float = y_distance - 64
	
	var theta: float = atan2(-max_height, x_distance)
	theta = clampf(theta, (PI / 4), (3 * PI / 4))
	
	if theta == (PI / 2):
		theta = deg_to_rad(91)
	elif theta == (3 * PI / 2):
		theta = deg_to_rad(271)
	
	var denom: float = 2 * (x_distance * tan(theta) - y_distance)
	var initial_velocity: float = (x_distance / cos(theta)) * sqrt(g / denom)
	var time: float = x_distance / (initial_velocity * cos(theta))
	
	var x_veocity: float = initial_velocity * cos(theta) 
	var y_velocity: float = initial_velocity * sin(theta) - g * time
	
	return Vector2(x_veocity, y_velocity)
