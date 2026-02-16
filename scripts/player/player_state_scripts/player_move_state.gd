class_name PlayerMoveState extends PlayerState

static var state_name = "PlayerMoveState"
const MAX_SPEED: float = 350
const ACCELERATION: float = 30

func get_state_name() -> String:
	return state_name
	
func state_process(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		state_machine.transition(PlayerJumpState.state_name)
		pass
	
	animation_player.play("player_walk")
	player.handle_direction_facing()

func state_physics_process(_delta: float) -> void:
	var input: float = player.horizontal_input * ACCELERATION
	
	if player.horizontal_input == 0:
		state_machine.transition(PlayerIdleState.state_name)
		pass
	
	player.velocity.x += input
	player.velocity.x = clamp(player.velocity.x, -MAX_SPEED, MAX_SPEED)
	
	
