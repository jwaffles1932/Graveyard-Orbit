class_name EnemyArmor extends Node

func reduce_damage(is_armor_piercing: bool, damage: int, health: HealthComponent):
	if is_armor_piercing:
		health.set_current_health(health.current_health - damage)
	else:
		damage *= 0.8
		health.set_current_health(health.current_health - damage)
	
	
