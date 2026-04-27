extends Control

@onready var wave_label = $CanvasLayer/VBoxContainer/WaveCount
@onready var enemy_label = $CanvasLayer/VBoxContainer/EnemyCount
@onready var wave_announcement = $CanvasLayer/WaveAnnouncement

var enemy_count = 0;

func update_wave(wave: int):
	wave_label.text = "Wave: " + str(wave)
	show_wave_announcement(wave)

func update_enemies(count: int):
	enemy_label.text = "Enemies: " + str(count)
	enemy_count = count

func show_wave_announcement(wave: int):
	wave_announcement.text = "WAVE " + str(wave)
	wave_announcement.modulate.a = 1.0  # fully visible
	
	var tween = create_tween()
	tween.tween_interval(1.5)  # stay visible for 1.5 seconds
	tween.tween_property(wave_announcement, "modulate:a", 0.0, 1.0)  # fade out over 1 second
