class_name EnemyShield extends Area2D

func _on_area_entered(area: Area2D) -> void:
	
	if area.is_class("Area2D") and area.has_method("projectile_deflected"):
		area.projectile_deflected()
		
