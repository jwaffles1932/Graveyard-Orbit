class_name Enemy extends CharacterBody2D
<<<<<<< Updated upstream
@export var health : HealthComponent
=======

@export var health: HealthComponent
>>>>>>> Stashed changes
@export var movement_stats: MovementStats
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine
@onready var pathfinder: PathFinder = $PathFinder
var _player: Player


var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

var horizontal_direction: Vector2 = Vector2.ZERO

enum Facing {
	Left,
	Right
}

var _direction_facing: int = Facing.Right


func _ready() -> void:
	var enemy_states: Array[State] = [EnemyIdleState.new(self), EnemyMoveState.new(self), 
	EnemyJumpState.new(self), EnemyAttackState.new(self)]
	state_machine.initialize_machine(enemy_states)
<<<<<<< Updated upstream

#Kill enemies for wave spawning/increasing testing "press P to kill all enemies"
func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_P:
			health.set_current_health(0)

#Clean up enemy sprites after death
func die():
	queue_free()
=======
	_player = get_tree().get_first_node_in_group("Player") as Player
	pathfinder.start_pathfinding(_player)

func _physics_process(delta: float) -> void:
	
	# Always apply gravity reguardless of state
	if not is_on_floor():
		velocity.y += _gravity * delta
		#state_machine.transition(EnemyJumpState.state_name)
	
	if pathfinder._target_point != null:
		
		if pathfinder._target_point.graph_position.x - 5 > position.x:
			horizontal_direction.x = 1.0
		elif pathfinder._target_point.graph_position.x + 5 < position.x:
			horizontal_direction.x = -1.0
		else:
			if is_on_floor():
				pathfinder.go_to_next_point_in_path()
	
	if horizontal_direction != Vector2.ZERO:
		velocity.x = horizontal_direction.x * movement_stats.move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, movement_stats.move_speed)
	
	if is_on_floor():
		pathfinder.start_pathfinding(_player)
		
	move_and_slide()
	
func jump() -> void:
	if (
			pathfinder._prev_target_point == null
			or pathfinder._target_point == null
			or pathfinder._prev_target_point.is_position_point
			or pathfinder._target_point.is_positon_point
	):
		return
		
	# Skip jump if previous target is above the target position and distance is below threshold
	if (
			pathfinder._prev_target_point.graph_position.y < pathfinder._target_point.graph_position.y
			and pathfinder._prev_target_point.graph_position.distance_to(pathfinder._target_point.graph_position) 
			< 120.0
	):
		return
		
	# Skip jump if target is a fall tile below
	if ( 
			pathfinder._prev_target_point.graph_position.y 
			< pathfinder.target_point.graph_position.y 
			and pathfinder._target_point.is_fall_point
	):
		return

	# Determine if jump is needed
	if (
		pathfinder._prev_target_point.graph_position.y 
		> pathfinder._target_point.graph_position.y
		or pathfinder.is_gap_between_right_edge_to_left_edge()
		or pathfinder.is_gap_between_left_edge_to_right_edge()
	):
		pass
>>>>>>> Stashed changes
