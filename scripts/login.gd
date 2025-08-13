extends VBoxContainer

func _ready() -> void:
	$LoginButton.pressed.connect(_make_password_attempt)
	$InputFields/LoginFailure.hide()
	Events.password_result.connect(_on_password_result)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_released(&"login"):
		_make_password_attempt()
		get_viewport().set_input_as_handled()


func _on_password_result(success: bool) -> void:
	if success:
		$InputFields/LoginFailure.hide()
	else:
		$PasswordFailSound.play()
		$InputFields/LoginFailure.show()


func _make_password_attempt() -> void:
	var input_field: LineEdit = $InputFields/Password
	var input := input_field.text.strip_edges()
	if input.length() > 0:
		Events.password_attempt.emit(input)
