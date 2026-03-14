class_name Player extends CharacterBody2D

const bulletPath = preload('res://scenes/bullet.tscn')

@export var health: HealthComponent
@export var movement_stats: MovementStats
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine

var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

var horizontal_input: float  = 0

enum Facing {
	Left,
	Right
}

var _direction_facing = Facing.Right

# Create list of player states and pass in self to set value in PlayerState constructor
func _ready() -> void:
	var player_states: Array[State] = [PlayerIdleState.new(self), PlayerMoveState.new(self), PlayerJumpState.new(self)]
	state_machine.initialize_machine(player_states)

func _physics_process(delta: float) -> void:
	horizontal_input = Input.get_axis("move_left", "move_right")
	
	# Always apply gravity reguardless of state
	if not is_on_floor():
		velocity.y += _gravity * delta
		state_machine.transition(PlayerJumpState.state_name)
		
	
	if Input.is_action_just_pressed("attack"):
		shoot()
	
	move_and_slide()
	
func handle_direction_facing() -> void:
	var flip: int = 0
	
	if horizontal_input < 0:
		flip = 1
	elif horizontal_input > 0:
		flip = -1
		
	# Flip the player sprite
	if flip == -1:
		sprite.flip_h = false
		_direction_facing = Facing.Right
	elif flip == 1:
		sprite.flip_h = true
		_direction_facing = Facing.Left
		

func shoot():
	var bullet = bulletPath.instantiate()
	owner.add_child(bullet)
	bullet.transform = $Weapon.global_transform
