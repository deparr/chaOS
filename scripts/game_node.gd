class_name GameNode
extends Node2D

@export var title := "GameNode"
@export var min_size := Vector2i(300, 300)
@export var background_color := Color.WHITE

var score := 0

@onready var background: Polygon2D = $Background

func _ready() -> void:
	Events.games_start.connect(self.start_game)


func get_title() -> String:
	return self.title


func get_min_size() -> Vector2i:
	return self.min_size


func start_game() -> void:
	push_error("game nodes must override start_game()")


func end_game() -> void:
	push_error("game nodes must override start_game()")


func _on_window_resize() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return

	var rect := viewport.get_visible_rect()
	if self.background.polygon.size() < 4:
		self.background.polygon = PackedVector2Array([Vector2(), Vector2(), Vector2(), Vector2()])
	
	self.background.polygon[0] = Vector2(rect.size.x, 0.0)
	self.background.polygon[1] = Vector2(rect.size.x, rect.size.y)
	self.background.polygon[2] = Vector2(0.0, rect.size.y)
	self.background.polygon[3] = Vector2(0.0, 0.0)
	self.background.color = background_color
