extends Control

@onready var healthBar = $uiBorder/health
#use the values directly from health_component.gd
@export var player : Player

var health_texture_width = 11
var ammo_texture_width = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#load the player's health component
	var healthC = player.health
	#set max and current health to the correct values
	healthBar.max_value = healthC.max_health;
	healthBar.value = healthC.current_health;
	#set health bar width
	_set_bar_width(healthBar, health_texture_width)
	#connect health change signals
	healthC.max_health_changed.connect(_on_max_health_changed)
	healthC.current_health_changed.connect(_on_current_health_changed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_max_health_changed(difference) -> void:
	healthBar.max_value += difference
	#update health bar width to reflect new max
	_set_bar_width(healthBar, health_texture_width)
	
func _on_current_health_changed(difference) -> void:
	healthBar.value += difference
	
func _set_bar_width(bar, texture_w) -> void:
	#change width of bar textures depending on max amount
	#for backing, ceil to even number
	bar.texture_under.region = Rect2(0, 0, (ceil(bar.max_value/2)*texture_w), 0)
	#for fill, do not round
	bar.texture_progress.region = Rect2(0, 0, (bar.max_value/2)*texture_w, 0)
