class_name StateMachine extends Node
@export var is_log_enabled: bool = false
var current_state: State
var states: Dictionary = {}
var _parent_node_name: String

func initialize_machine(initial_states: Array[State]) -> void:
	_parent_node_name = get_parent().name
	
	for state in initial_states:
		states[state.get_state_name()] = state
		
	current_state = initial_states[0]
	
	if is_log_enabled:
		print("[%s]: Entering state \"%s\"" % [_parent_node_name, current_state.get_state_name()])
	
	current_state.enter()
	
func _process(delta: float) -> void:
	if current_state:
		current_state.state_process(delta)
	else:
		push_error("Current state is null")
	
func _physics_process(delta: float) -> void:
	if current_state:
		current_state.state_physics_process(delta)
	else:
		push_error("Current state is null")
func transition(new_state_name: String):
	if (current_state == null):
		return
	var new_state: State = states.get(new_state_name)
	
	if new_state == null:
		push_error("The state: (%s) being transitioned to does not exist." % new_state_name)
	elif new_state != current_state:
		current_state.exit()
		
		if is_log_enabled:
			print("[%s]: Exiting state \"%s\"" % [_parent_node_name, current_state.get_state_name()])
		
		current_state = new_state
		
		if is_log_enabled:
			print("[%s]: Entering state \"%s\"" % [_parent_node_name, current_state.get_state_name()])
		
		current_state.enter()
		current_state.state_entered()
	else:
		return
		#push_warning("State being transitioned to is the current state")
