class_name EnemyJumpState extends EnemyState

static var state_name = "EnemyJumpState"

var _is_jumping: bool = false

func get_state_name() -> String:
	return state_name

func enter() -> void:
	if enemy.is_on_floor():
		var jump_velocity = jump_calculation()
		
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	#animation_player.play("enemy_jump")
	pass
	
func state_physics_process(_delta: float) -> void:
	if enemy.is_on_floor() and _is_jumping:
		
		if navigator._moving_to == null:
			state_machine.transition(EnemyIdleState.state_name)
			return
		else:
			state_machine.transition(EnemyMoveState.state_name)

func jump_calculation() -> float:
	var start: Vector2 = enemy.position
	var end: Vector2 = navigator._moving_to.graph_position
	var g = enemy._gravity
	
	var theta: float = atan2(-(end.y - start.y), end.x - start.x)
	print(theta * 180 / PI)
	var x_distance: float = end.x - start.x
	var y_distance: float = start.y - end.y
	var jump_velocity: float = 0
	
	jump_velocity = x_distance / cos(theta) * sqrt(g / (2 * (y_distance - x_distance * tan(theta))))
	
	return jump_velocity
	

func exit() -> void:
	_is_jumping = false
