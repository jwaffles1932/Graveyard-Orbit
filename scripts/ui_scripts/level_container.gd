extends Control

#ALSO -> store child node paths here rather than grabbing them in sibling nodes using export
@onready var player = find_child("Player")
@onready var hud = find_child("HUD")
@onready var gameOver = find_child("gameOver")
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

var TILESIZE = 32

signal is_ready(p, h)

func _ready() -> void:
	is_ready.emit(player, hud)
	#start with gameover overlay set to invisible, connect player death signal to loss function
	gameOver.visible = false
	player.health.health_depleted.connect(_trigger_loss)
	hud.new_wave.connect(_check_for_win)
	
	#limit player cam to level borders
	player.cam.limit_left = -52*TILESIZE
	player.cam.limit_right = 52*TILESIZE
	player.cam.limit_top = -52*TILESIZE
	player.cam.limit_bottom = 3*TILESIZE
	
	audio_player.play()
	
func _check_for_win(wave) -> void:
	if (wave > 10):
		_trigger_win()
		
# handle player win -> triggered when max wave is reached and all enemies have been killed
	
	# either make game over node visible/interactible and pop up victory text
	# or -> if have time (ideal)
		# make win scene
func _trigger_win() -> void:
	gameOver.visible = true
	gameOver.find_child("win").visible = true
	get_tree().paused = true
	
# handle game over -> triggered when player health reaches 0
	# zoom on player character
		# may use additional cam rather than modifying player cam
	# either fade out player ui or move it so only enemy kill counter is visible
	# make hud display current wave
	
	# want -> player character to play death animation
		# -> enemies swarm and either play win animation or continue attacking player 

	# make game over node visible/interactible
func _trigger_loss() -> void:
	#zoom
	$resContainer.stretch_shrink = 10
	player.cam.offset = Vector2(7, -10)
	#fade in 
	hud.wave_announcement.modulate.a = 1.0  # fully visible
	hud.wave_announcement.scale = Vector2(2, 2)
	gameOver.visible = true
	#pop in
	var playerUI = $resContainer/uiPort/playerUI
	playerUI.position.x = -384/2

	
	
