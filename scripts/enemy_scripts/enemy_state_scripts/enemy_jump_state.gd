class_name EnemyJumpState extends EnemyState

static var state_name = "EnemyJumpState"

var _is_jumping: bool = false

func get_state_name() -> String:
	return state_name

func enter() -> void:
	_is_jumping = true
	
func state_process(_delta: float) -> void:
	#animation_player.play("enemy_jump")
	pass

func state_physics_process(_delta: float) -> void:
	pass
