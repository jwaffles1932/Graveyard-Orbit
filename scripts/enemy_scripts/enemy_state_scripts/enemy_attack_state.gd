class_name EnemyAttackState extends EnemyState
static var state_name = "EnemyAttackState"
var attack_cooldown: float = 1.0
var time_since_last_attack: float = 0.0

func get_state_name() -> String:
	return state_name
	
func state_entered() -> void:
	time_since_last_attack = attack_cooldown
	enemy.velocity.x = 0
	
func state_process(delta: float) -> void:
	animation_player.play("enemy_attack")
	
	var dist = enemy.global_position.distance_to(enemy._player.global_position)
	if dist > enemy.attack_range:
		state_machine.transition("EnemyMoveState")
		return
	
	time_since_last_attack += delta
	if time_since_last_attack >= attack_cooldown:
		time_since_last_attack = 0.0
		enemy._player.take_damage(enemy.attack_damage)
		
func state_physics_process(_delta: float) -> void:
	pass
