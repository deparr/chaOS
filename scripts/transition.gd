extends ColorRect

@export var duration := 0.80

func _ready() -> void:
	self.visible = true
	var clear := Color(color, 0.0)

	var tween := self.create_tween()
	tween.tween_property(self, ^"color", clear, duration)
	tween.tween_callback(done)
	tween.play()


func done() -> void:
	Events.login_transition.emit()
	self.visible = false
