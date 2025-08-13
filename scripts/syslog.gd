extends TextEdit

const log_fmt = "[%02d:%02d:%02d] [%s] %s"

func _ready() -> void:
	Events.password_result.connect(_on_password_result)
	get_tree().create_timer(0.25).timeout.connect(self.generate_logfile)


func _on_password_result(success: bool) -> void:
	var time := Time.get_time_dict_from_system()
	var line: String
	if success:
		line = log_fmt % [time.hour, time.minute, time.second, " OK  ", "password accepted"]
	else:
		line = log_fmt % [time.hour, time.minute, time.second, " ERR ", "password denied"]

	self.text += "\n" + line


func generate_logfile() -> void:
	var time := Time.get_time_dict_from_system()
	var password: String = get_parent().get_parent().password
	var lines := PackedStringArray([
		(log_fmt % [time.hour, time.minute, time.second, " OK  ", "sysinit" ]),
		(log_fmt % [time.hour, time.minute, time.second, " OK  ", "scanning drives... "]),
		(log_fmt % [time.hour, time.minute, time.second + 1, " OK  ", "found boot partition on dev/sda0: cha-OS. booting..."]),
		(log_fmt % [time.hour, time.minute, time.second + 2, " OK  ", "chaos: initializing input devices..."]),
		(log_fmt % [time.hour, time.minute, time.second + 3, " OK  ", "chaos: initializing output devices..."]),
		(log_fmt % [time.hour, time.minute, time.second + 3, " OK  ", "chaos: generated daily PASSWORD: " + password]),
		(log_fmt % [time.hour, time.minute, time.second + 4, " OK  ", "chaos: done. ready for login"]),
	])

	self.text = "\n".join(lines)
