class_name PlayerJumpState extends PlayerState

static var state_name = "PlayerJumpState"

const JUMP_FORCE: float = 500
const MAX_JUMP_FORCE: float = 2000


const  ACCELERATION: float = 20
const  MAX_SPEED: float = 350
const  STOP_FORCE: float = 5

var _is_jumping: bool = false

func get_state_name() -> String:
	return state_name
	
func enter() -> void:
	if player.is_on_floor():
		player.velocity.y = -JUMP_FORCE
	
	_is_jumping = true
	
	
func state_process(_delta: float) -> void:
	animation_player.play("player_jump")
	player.handle_direction_facing()

func state_physics_process(_delta: float) -> void:
	var input: float = player.horizontal_input * ACCELERATION
	
	# If player is on the ground exit state
	if player.is_on_floor() and _is_jumping:
		if input == 0:
			state_machine.transition(PlayerIdleState.state_name)
		else:
			state_machine.transition(PlayerMoveState.state_name)
		pass
	
	# Process mid-air horizontal movement	
	if abs(input) < ACCELERATION * 0.2:
		player.velocity.x = move_toward(player.velocity.x, 0, STOP_FORCE)
	else:
		player.velocity.x += input
	
	player.velocity.x = clamp(player.velocity.x, -MAX_SPEED, MAX_SPEED)
	
func exit() -> void:
	_is_jumping = false
