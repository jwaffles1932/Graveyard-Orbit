class_name EnemyAttackState extends EnemyState

static var state_name = "EnemyAttackState"

func get_state_name() -> String:
	return state_name

func state_process(_delta: float) -> void:
	#animation_player.play("enemy_attack")
	pass

func state_physics_process(_delta: float) -> void:
	pass
