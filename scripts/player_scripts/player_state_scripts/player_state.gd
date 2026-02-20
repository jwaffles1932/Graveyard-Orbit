class_name PlayerState extends State

var player: Player
var animation_player: AnimationPlayer
var state_machine: StateMachine
var movement_stats: MovementStats

func _init(_player: Player) -> void:
	player = _player
	animation_player = _player.animation_player
	state_machine = _player.state_machine
	movement_stats = _player.movement_stats
