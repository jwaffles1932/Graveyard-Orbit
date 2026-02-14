class_name HealthComponent extends Node

# Signal used to report amount max health has changed by
signal max_health_changed(difference: int)

# Signal used to report amount current health has changed by
signal current_health_changed(difference: int) 

# Signal for relaying that current health of entity has reached zero
signal health_depleted

# Allows max health to be set in editor for any HealthComponent instance
@export var max_health: int = 10 : set = set_max_health, get = get_max_health
var current_health: int : set = set_current_health, get = get_current_health

func _ready() -> void:
	current_health = max_health

func set_max_health(value: int):
	# Ensures max health is at least a value of one
	var clamped_value = 1 if value <= 0 else value
	
	# Check to see if new value for max health is different before setting the value and emitting a signal
	if max_health != clamped_value:
		var difference = clamped_value - max_health
		max_health = clamped_value
		max_health_changed.emit(difference)
		
		if max_health < current_health:
			current_health = max_health


func get_max_health() -> int:
	return max_health


func set_current_health(value: int):
	# Ensures current health can't be a negative value or a value greater than max health
	var clamped_value = clampi(value, 0, max_health)
	
	# Check to see if new value for current health is different before setting the value and emitting a signal
	if current_health != clamped_value:
		var difference = clamped_value - current_health
		current_health = clamped_value
		current_health_changed.emit(difference)
		
		if current_health == 0:
			health_depleted.emit()
	

func get_current_health() -> int:
	return current_health
	
