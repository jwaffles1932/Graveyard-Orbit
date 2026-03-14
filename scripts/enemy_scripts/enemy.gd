class_name Enemy extends CharacterBody2D
@export var health : HealthComponent
@export var movement_stats: MovementStats
@onready var sprite = $Sprite2D
@onready var animation_player = $AnimationPlayer
@onready var state_machine = $StateMachine

func _ready() -> void:
	var enemy_states: Array[State] = [EnemyIdleState.new(self), EnemyFollowState.new(self), 
	EnemyJumpState.new(self), EnemyAttackState.new(self)]
	state_machine.initialize_machine(enemy_states)

#Kill enemies for wave spawning/increasing testing "press P to kill all enemies"
func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_P:
			health.set_current_health(0)

#Clean up enemy sprites after death
func die():
	queue_free()
	
func take_damage(amount: int):
	health.set_current_health(health.current_health - amount)
