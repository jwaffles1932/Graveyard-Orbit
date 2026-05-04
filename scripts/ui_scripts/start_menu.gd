extends Node2D
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	audio_player.play()

func _process(delta) -> void:
	if(Input.is_action_just_pressed("debug_level")):
		SceneManager.goto_scene(SceneManager.test_level)

func _on_start_button_pressed() -> void:
	SceneManager.goto_scene(SceneManager.level_load)

func _on_option_button_pressed() -> void:
	SceneManager.toggle_pause()

func _on_quit_button_pressed() -> void:
	SceneManager.quit()
