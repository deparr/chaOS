extends Control

@export var volume_zero := 44.0

@onready var master_audio: HSlider = %VolumeSlider


func _ready() -> void:
	master_audio.value_changed.connect(_on_volume_changed)


func _on_volume_changed(percent: float) -> void:
	var new_vol := -1.0 * (100.0 - percent) / 100.0 * volume_zero
	AudioServer.set_bus_volume_db(0, new_vol)

