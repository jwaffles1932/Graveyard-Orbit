extends Control

@onready var healthBar = $uiBorder/statsContainer/health
@onready var weaponDisplay = $uiBorder/statsContainer/weaponDisplay
@onready var enemyCount = $uiBorder/enemiesCount
#use the values directly from health_component.gd
@export var player : Player
@export var hud : Node

var health_texture_width = 11
var ammo_texture_width = 5
var enemy_texture_width = 11

var initial_update = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#load the player's health component
	var healthC = player.health
	#set max and current health to the correct values
	healthBar.max_value = healthC.max_health;
	healthBar.value = healthC.current_health;
	#set health bar width
	_set_bar_width(healthBar, health_texture_width, healthBar.max_value)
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
	_set_bar_width(healthBar, health_texture_width, healthBar.max_value)
	
func _on_current_health_changed(difference) -> void:
	healthBar.value += difference
	
func _on_wave_changed() -> void:
	initial_update = true
	
func _on_enemies_changed(count) -> void:
	#janky solution -> only update max value on the first call of function per wave
	if (initial_update == true):
		#set enemy tracker initial value (mult by 2 bc texture increments by full instead of half like health)
		_set_bar_width(enemyCount, enemy_texture_width, count*2)
		#set max value to initial value
		enemyCount.max_value = count
		initial_update = false
	#update enemy tracker -> enemies killed = initial number of enemies - current number of enemies
	enemyCount.value = enemyCount.max_value - count
	#print(hud.enemy_count)
	
func _set_bar_width(bar, texture_w, max_value) -> void:
	#change width of bar textures depending on max amount
	#for backing, ceil to even number
	bar.texture_under.region.size = Vector2(ceil((max_value/2)*texture_w), bar.texture_under.region.size.y)#change only width value
	#for fill, do not round
	bar.texture_progress.region.size = Vector2((max_value/2)*texture_w, bar.texture_under.region.size.y) #change only width value of texture
	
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
			
