extends Control


func _on_retry_pressed() -> void:
	#may not work properly, as this scene is instantiated into the level_container scene, which is where this path leads
	# go to scene function does free current scene and instance the called one, though, so may be fine
	SceneManager.goto_scene(SceneManager.level_load)
	get_tree().paused = false

func _on_main_menu_pressed() -> void:
	SceneManager.goto_scene(SceneManager.start_menu)
	get_tree().paused = false
