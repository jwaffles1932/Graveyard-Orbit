class_name PlayerState extends State

var player: Player
var animation_player: AnimationPlayer
var state_machine: StateMachine

func _init(_player: Player) -> void:
	player = _player
	animation_player = _player.animation_player
	state_machine = _player.state_machine
