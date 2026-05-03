extends Node2D

@onready var screenToggle = $"CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/screen toggle"

var screenMode = 0;
	
func _on_exit_pressed() -> void:
	SceneManager.toggle_pause()

func _on_quit_pressed() -> void:
	#let parent scene specify quit behavior
	#quit game for start menu
	if (SceneManager.current_scene.name == "startMenu"):
		SceneManager.quit()
	#return to main menu for level scene
	#possibly
	else:
		SceneManager.goto_scene(SceneManager.start_menu)
		SceneManager.toggle_pause()

#starts maximized
func _on_screen_toggle_pressed() -> void:
	if(screenMode == 0):
		screenToggle.text = "FULLSCREEN"
		get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		screenMode += 1;
	elif(screenMode == 1):
		screenToggle.text = "FS WINDOWED"
		get_window().mode = Window.MODE_MAXIMIZED
		screenMode += 1;
	else:
		screenToggle.text = "WINDOWED"
		get_window().mode = Window.MODE_WINDOWED
		screenMode = 0;

func _on_volume_slide_value_changed(value: float) -> void:
	pass # Replace with function body.
	#may have to wait for some audio to be added
