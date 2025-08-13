extends Window

func _ready() -> void:
	$Ui/Quit.pressed.connect(_on_quit_pressed)


func _on_quit_pressed() -> void:
	get_tree().quit()


func set_score(score: int):
	$Ui/ScoreBox/Score.text = "%03d" % score
