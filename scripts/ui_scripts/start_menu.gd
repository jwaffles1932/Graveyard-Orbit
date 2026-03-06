extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_start_button_pressed() -> void:
	SceneManager.goto_scene(SceneManager.test_level)

func _on_option_button_pressed() -> void:
	SceneManager.goto_scene(SceneManager.options_menu)

func _on_quit_button_pressed() -> void:
	#maybe replace with scene manager function
	get_tree().quit()
