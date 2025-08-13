extends Control

@export var rank_colors: PackedColorArray

@onready var score_label: Label = %Score/Value
@onready var rank_label: Label = %Rank/Value


func _ready() -> void:
	self.visible = false


func set_score(score: int) -> void:
	score_label.text = "%04d" % score


func set_rank(rank: Rank.rank) -> void:
	var color := Rank.color(rank)
	var string := Rank.string(rank)

	rank_label.text = string
	rank_label.add_theme_color_override(&"font_color", color)
