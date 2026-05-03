extends Control

@onready var wave_label = $CanvasLayer/VBoxContainer/WaveCount
@onready var enemy_label = $CanvasLayer/VBoxContainer/EnemyCount
@onready var wave_announcement = $CanvasLayer/WaveAnnouncement


signal new_wave(wave : int)
signal enemies_changed(current_num : int)

func update_wave(wave: int):
	wave_label.text = "Wave: " + str(wave)
	show_wave_announcement(wave)
	new_wave.emit(wave)

func update_enemies(count: int):
	enemy_label.text = "Enemies: " + str(count)
	enemies_changed.emit(count)

func show_wave_announcement(wave: int):
	wave_announcement.text = "WAVE " + str(wave)
	wave_announcement.modulate.a = 1.0  # fully visible
	
	var tween = create_tween()
	tween.tween_interval(1.5)  # stay visible for 1.5 seconds
	tween.tween_property(wave_announcement, "modulate:a", 0.0, 1.0)  # fade out over 1 second
	
	
