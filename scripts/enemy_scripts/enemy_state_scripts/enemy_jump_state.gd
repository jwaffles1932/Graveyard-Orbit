class_name EnemyJumpState extends EnemyState

static var state_name = "EnemyJumpState"

var _is_jumping: bool = false
var jump_vector: Vector2

func get_state_name() -> String:
	return state_name

func enter() -> void:
	jump_vector = jump_calculation()
	enemy.velocity = jump_vector
	print(enemy.velocity)
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	#animation_player.play("enemy_jump")
	pass
	
func state_physics_process(_delta: float) -> void:
	if enemy.is_on_floor() and navigator._moving_to != null:
		if !(navigator._moving_to.point_type & 1 << 4):
			state_machine.transition(EnemyMoveState.state_name)
			return
	elif navigator._moving_to == null:
		state_machine.transition(EnemyIdleState.state_name)
		return
			
	enemy.velocity = jump_vector
func jump_calculation() -> Vector2:
	var start: Vector2 = navigator._coming_from.graph_position
	var end: Vector2 = navigator._moving_to.graph_position
	var g = 980
	
	var x_distance: float = end.x - start.x
	var y_distance: float = end.y - start.y
	
	var theta: float = atan2(-y_distance, x_distance)
	#var theta: float = deg_to_rad(60)
	
	
	var denom: float = 2 * (x_distance * tan(theta) - y_distance)
	
	
		
	var initial_velocity: float = (x_distance / cos(theta)) * sqrt(g / denom)
	print(initial_velocity)
	
	var x_velocity: float = initial_velocity * cos(theta)
	var y_velocity: float = initial_velocity * sin(theta)
	
	return Vector2(x_velocity, (y_distance))
	
	

func exit() -> void:
	_is_jumping = false
