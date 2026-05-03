extends Node2D
#this script was created to allow specification of the player node from the top node of the level scene
#needed for separating the level container from the original test level scene
@onready var controller = $/root/LevelContainer
var player : Player
var hud : Control

func _ready() -> void:
	controller.is_ready.connect(_on_controller_ready)

func _on_controller_ready(p, h) -> void:
	player = p
	hud = h
