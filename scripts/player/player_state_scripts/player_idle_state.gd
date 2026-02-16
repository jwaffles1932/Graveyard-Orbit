class_name PlayerIdleState extends PlayerState

static var state_name = "PlayerIdleState"
const STOP_FORCE: float = 20

func get_state_name() -> String:
	return state_name
	
# Animations play here
func state_process(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		state_machine.transition(PlayerJumpState.state_name)
		pass
		
	animation_player.play("player_idle")
	player.handle_direction_facing()
	
func state_physics_process(_delta: float) -> void:
	if player.horizontal_input != 0:
		state_machine.transition(PlayerMoveState.state_name)
		
	if player.velocity.x != 0:
		player.velocity.x = move_toward(player.velocity.x, 0, STOP_FORCE)
	
	
