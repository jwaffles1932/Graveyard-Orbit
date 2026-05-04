class_name Enemy extends CharacterBody2D

@export var attack_range: float = 25
@export var attack_damage: int = 1
@export var health: HealthComponent
@export var movement_stats: MovementStats
@export var tile_size: int = 20
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: StateMachine = $StateMachine
@onready var navigator: Navigator = $Navigator
@onready var timer: Timer = $Timer
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

var damage_source: Node
var _player: Player
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _was_on_floor: bool = false
var direction: float
const KNOCKBACK_DECAY = 20


enum Facing {
	Left,
	Right
}

var _direction_facing: int = Facing.Right


func _ready() -> void:
	var enemy_states: Array[State] = [
		EnemyIdleState.new(self), 
		EnemyMoveState.new(self), 
		EnemyJumpState.new(self),
		EnemyAttackState.new(self),
		EnemyDeathState.new(self)
	]
	
	state_machine.initialize_machine(enemy_states)
	health.health_depleted.connect(die)
	
	_player = get_parent().player
	await get_tree().process_frame
	navigator.update_path(_player)
	
	

func _physics_process(delta: float) -> void:
	
	# Apply knockback decay (reduces velocity over time)
	velocity = velocity.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
	var just_landed: bool = is_on_floor() and !_was_on_floor
	_was_on_floor = is_on_floor()
	
	if just_landed:
		resync_path()
	
	# Always apply gravity reguardless of state
	if not is_on_floor():
		velocity.y += _gravity * delta
		
		if state_machine.current_state.get_state_name() != EnemyDeathState.state_name:
			state_machine.transition(EnemyJumpState.state_name)
		
	if navigator._moving_to != null:
		# If the distance to the next point is less than the tile size go to next point
		
		if navigator._moving_to.graph_position.distance_to(position) <= tile_size:
			navigator.go_to_next_point_in_path()
		else:
			
			direction = sign(navigator._moving_to.graph_position.x - position.x)
			
			if navigator.is_jump_gap():
				state_machine.transition(EnemyJumpState.state_name)
	
	move_and_slide()
	
func handle_direction_facing() -> void:
	var flip: int = 0;
	
	if direction < 0:
		flip = 1
	elif direction > 0:
		flip = -1
	
	if flip == -1:
		sprite.flip_h = false
		_direction_facing = Facing.Right
	elif flip == 1:
		sprite.flip_h = true
		_direction_facing = Facing.Left

func take_damage(damage: int, armorpiercing: bool):
	audio_player.play()
	
	#color effect
	$Sprite2D.modulate = Color.WHITE*2
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.25)
	
	if has_node("EnemyArmor"):
		var armor: Node = get_node("EnemyArmor")
		# Placeholder for the function call, change false to something else
		armor.reduce_damage(armorpiercing, damage, health)
		
		return
		
	health.set_current_health(health.current_health - damage)
	
# Clean up enemy sprites after death
func die():
	state_machine.transition(EnemyDeathState.state_name)
	#state_machine.current_state = null
	#animation_player.play("enemy_death")
	#await get_tree().create_timer(1.0).timeout
	#queue_free()
	#sends signal when finished
	
func resync_path() -> void:
	navigator.update_path(_player)

func _on_timer_timeout() -> void:
	if navigator.target_position != _player.position:
		navigator.update_path(_player)
	elif (navigator._path.size() == 0 and position.distance_to(_player.position) > tile_size):
		navigator.update_path(_player)
	#elif abs(position.x) < abs(navigator._coming_from.graph_position.x):
		#navigator.update_path(_player)
	
# Kill enemies for wave spawning/increasing testing "press P to kill all enemies"
#func _input(event):
	#if event is InputEventKey and event.pressed:
		#if event.keycode == KEY_P:
			#health.set_current_health(0)
