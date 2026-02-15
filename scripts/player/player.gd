class_name Player extends CharacterBody2D

@export var health : HealthComponent
@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var state_machine = $StateMachine
var horizontal_input: float  = 0

var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# Create list of player states and pass in self to set value in PlayerState constructor
func _ready() -> void:
	var player_states: Array[State] = [PlayerIdleState.new(self), PlayerMoveState.new(self)]
	state_machine.initialize_machine(player_states)

func _physics_process(delta: float) -> void:
	horizontal_input = Input.get_axis("move_left", "move_right")
	
	# Always apply gravity reguardless of state
	if not is_on_floor():
		velocity.y += _gravity * delta
	
	move_and_slide()
