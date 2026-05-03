class_name EnemyState extends State
var enemy: Enemy
var animation_player: AnimationPlayer
var state_machine: StateMachine
var movement_stats: MovementStats
var navigator: Navigator
func _init(_enemy: Enemy) -> void:
	enemy = _enemy
	animation_player = _enemy.animation_player
	state_machine = _enemy.state_machine
	movement_stats = _enemy.movement_stats
	navigator = _enemy.navigator
func state_entered() -> void:
	pass
