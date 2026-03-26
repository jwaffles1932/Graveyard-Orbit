extends Node2D

@onready var screenToggle = $"CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/screen toggle"

var screenMode = 0;
	
func _on_exit_pressed() -> void:
	self.queue_free()

#starts windowed
func _on_screen_toggle_pressed() -> void:
	if(screenMode == 0):
		screenToggle.text = "FULLSCREEN"
		
		screenMode += 1;
	elif(screenMode == 1):
		screenToggle.text = "FS WINDOWED"
		
		screenMode += 1;
	else:
		screenToggle.text = "WINDOWED"
		
		screenMode = 0;

func _on_volume_slide_value_changed(value: float) -> void:
	pass # Replace with function body.
