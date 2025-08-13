extends Control

const chaos = preload("res://scenes/chaos.tscn")


func _on_power_button_pressed() -> void:
	$ClickSound.play()
	var trans: ColorRect = $Transition
	var tween := trans.create_tween()
	trans.visible = true
	tween.tween_property(trans, ^"color", Color(trans.color, 1.0), 1.0)
	tween.tween_interval(1.0)
	tween.tween_callback(func(): get_tree().change_scene_to_packed(chaos))
	tween.play()
