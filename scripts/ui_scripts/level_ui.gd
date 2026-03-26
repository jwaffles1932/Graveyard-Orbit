extends Control

@onready var healthBar = $uiBorder/health
#use the values directly from health_component.gd
@export var player : Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#load the player's health component
	var healthC = player.health
	#set max and current health to the correct values
	healthBar.max_value = healthC.max_health;
	healthBar.value = healthC.current_health;
	#connect health change signals
	healthC.max_health_changed.connect(_on_max_health_changed)
	healthC.current_health_changed.connect(_on_current_health_changed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_max_health_changed(difference) -> void:
	healthBar.max_value += difference
	
func _on_current_health_changed(difference) -> void:
	healthBar.value += difference
