class_name EnemyArmor extends Node
@export var damage_reduction_mult: float = 0.5

func reduce_damage(is_armor_piercing: bool, damage: int, health: HealthComponent):
	if is_armor_piercing:
		health.set_current_health(health.current_health - damage)
	else:
		damage *= damage_reduction_mult
		health.set_current_health(health.current_health - damage)
	
	
