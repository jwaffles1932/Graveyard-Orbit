extends Control

@onready var healthBar = $uiBorder/hbox/statsContainer/health
@onready var weaponDisplay = $uiBorder/hbox/statsContainer/weaponDisplay
@onready var enemyCount = $uiBorder/hbox/enemyCount
#use the values directly from health_component.gd
@onready var controller = $/root/LevelContainer
var player : Player
var hud : Control

var initial_update = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#connect signal defining player and hud nodes from root
	controller.is_ready.connect(_on_controller_ready)

func _on_controller_ready(p, h) -> void:
	player = p
	hud = h
	#load the player's health component
	var healthC = player.health
	#set max and current health to the correct values
	healthBar.max_value = healthC.max_health;
	healthBar.current_value = healthBar.max_value
	#set health bar width
	healthBar.update_max()
	#connect health change signals
	healthC.max_health_changed.connect(_on_max_health_changed)
	healthC.current_health_changed.connect(_on_current_health_changed)
	#connect enemy count signals
	hud.new_wave.connect(_on_wave_changed)
	hud.enemies_changed.connect(_on_enemies_changed)
	#display current weapon
	_track_weapon()

func _process(delta) -> void:
	#SUBOPTIMAL implementation -> would be ideal to change these to signal responses rather than updating every frame
		#im not going to bother messing with other peoples code for that though
	#update current weapon display
	_track_weapon()

func _on_max_health_changed(difference) -> void:
	healthBar.max_value += difference
	#update health bar width to reflect new max
	healthBar.update_max()
	
func _on_current_health_changed(difference) -> void:
	healthBar.update_current_val(healthBar.current_value + difference)
	#hit effect (animate)
	if (difference < 0):
		player.modulate = Color.RED*2
		healthBar.modulate = Color.WHITE*2
		var tween = get_tree().create_tween()
		tween.tween_property(player, "modulate", Color.WHITE, 0.75)
		tween.tween_property(healthBar, "modulate", Color.WHITE, 0.5)
	
func _on_wave_changed(wave) -> void:
	initial_update = true
	
func _on_enemies_changed(count) -> void:
	#janky solution -> only update max value on the first call of function per wave
	if (initial_update == true):
		#set enemy tracker initial value
		enemyCount.max_value = count
		enemyCount.current_value = 0
		enemyCount.update_max()
		#print("initial")
		initial_update = false
	else:
		#update enemy tracker -> enemies killed = max - current enemy count
		enemyCount.update_current_val(enemyCount.max_value - count)
	
	

func _track_weapon() -> void:
	var weapon = player.current_weapon_index
	match weapon:
		0: 
			#sniper
			weaponDisplay.texture.region = Rect2(0, 22, 32, 10)
		1: 
			#sword
			weaponDisplay.texture.region = Rect2(0, 0, 31, 9)
		2: 
			#shotgun
			weaponDisplay.texture.region = Rect2(0, 12, 19, 8)
			
