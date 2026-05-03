class_name PlayerDeathState extends PlayerState

static var state_name = "PlayerDeathState"

func get_state_name() -> String:
	return state_name

func enter() -> void:
	animation_player.play("player_death", -1, 0.25)
	player.handle_direction_facing()
	
func state_process(_delta: float) -> void:
	pass

func state_physics_process(_delta: float) -> void:
	if player.velocity != Vector2.ZERO:
		player.velocity = Vector2.ZERO
