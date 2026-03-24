extends Button

func _on_mouse_entered():
	self.scale *= Vector2(1.2, 1.2)
func _on_mouse_exited():
	self.scale = Vector2(1, 1)
