class_name PlayerJumpState extends PlayerState

static var state_name = "PlayerJumpState"

var _is_jumping: bool = false

func get_state_name() -> String:
	return state_name
	
func enter() -> void:
	if player.is_on_floor():
		player.velocity.y = -movement_stats.jump_force
	
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	animation_player.play("player_jump")
	player.handle_direction_facing()

func state_physics_process(_delta: float) -> void:
	var input: float = player.horizontal_input * movement_stats.aerial_acceleration
	
	# If player is on the ground exit state
	if player.is_on_floor() and _is_jumping:
		if input == 0:
			state_machine.transition(PlayerIdleState.state_name)
		else:
			state_machine.transition(PlayerMoveState.state_name)
		pass
	
	# Process mid-air horizontal movement	
	if abs(input) < movement_stats.aerial_acceleration * 0.2:
		player.velocity.x = move_toward(player.velocity.x, 0, movement_stats.aerial_deceleration)
	else:
		player.velocity.x += input
	
	player.velocity.x = clamp(player.velocity.x, -movement_stats.max_move_speed, movement_stats.max_move_speed)
	
func exit() -> void:
	_is_jumping = false
