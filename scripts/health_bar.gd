extends Node2D

@export var health: HealthComponent
@export var bar_width: float = 25.0
@export var bar_height: float = 4.0
@export var hide_delay: float = 4.0

@onready var background: ColorRect = $Background
@onready var fill: ColorRect = $Fill
var hide_timer: SceneTreeTimer

func _ready():
	# Outline (slightly bigger than background, black)
	var outline = ColorRect.new()
	outline.color = Color(0, 0, 0)
	outline.size = Vector2(bar_width + 2, bar_height + 2)
	outline.position = Vector2(-1, -1)
	add_child(outline)
	move_child(outline, 0)

	background.size = Vector2(bar_width, bar_height)
	background.color = Color(0.2, 0.2, 0.2)
	fill.size = Vector2(bar_width, bar_height)
	fill.color = Color(0, 1, 0)
	hide()
	health.current_health_changed.connect(_on_health_changed)

func _on_health_changed(_difference: int):
	var ratio = float(health.current_health) / float(health.max_health)
	fill.size.x = bar_width * ratio
	show()
	if hide_timer:
		hide_timer.timeout.disconnect(_on_hide_timer)
	hide_timer = get_tree().create_timer(hide_delay)
	hide_timer.timeout.connect(_on_hide_timer)

func _on_hide_timer():
	hide()

func _process(_delta):
	position = Vector2(-bar_width / 2, -30)
