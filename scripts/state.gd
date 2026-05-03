@abstract class_name State

# Called by the state machine when this state is transtioned to
func enter() -> void:
	pass
	
# Called when this state ends
func exit() -> void:
	pass

# Called every frame during godot's main update cycle
func state_process(_delta: float) -> void:
	pass

# Called every physics tick during godot's physics update cycle
func state_physics_process(_delta: float) -> void:
	pass
	
func state_entered() -> void:
	pass

# Returns the name of the state
func get_state_name() -> String:
	push_error("You are using the undefined version of the get_state_name() method.")
	return ""
