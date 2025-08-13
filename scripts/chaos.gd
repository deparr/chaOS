extends Node2D

const time_fmt = "%02d:%02d"
const date_fmt = "%04d/%02d/%02d"

@export var win_threshold := 120

var password: String
var score := 0
var games_running := 0
var log_window_shown := false

@onready var settings: Window = $Settings
@onready var login: Window = $Login
@onready var button: GameWindow = $Button
@onready var breakout: GameWindow = $Breakout
@onready var runner: GameWindow = $Runner
@onready var syslog: Window = $Log
@onready var syswin: Window = $Win
@onready var notif_sound: AudioStreamPlayer = $NotifSound
@onready var gameover_sound: AudioStreamPlayer = $GameoverSound
@onready var bootup_sound: AudioStreamPlayer = $BootupSound

func _ready() -> void:
	Events.global_score_update.connect(_on_score_update)
	Events.password_attempt.connect(_on_password_attempt)
	Events.mini_game_over.connect(_on_mini_game_over)
	self.password = PasswordGenerator.generate()
	print(password)


	var date = Time.get_date_dict_from_system()
	%Date.text = date_fmt % [ date.year, date.month, date.day ]
	_on_time_timeout()


	settings.position = Vector2i(-285, -200)
	login.position = Vector2i(1210, 285)
	button.position = Vector2i(15, -395)
	breakout.position = Vector2i(700, -350)
	runner.position = Vector2i(400, -360)

	syslog.visible = false
	syslog.position = Vector2i(-200, -400)

	syswin.visible = false
	syswin.position = Vector2i(-300, 900)
	
	bootup_sound.play()
	await Events.login_transition

	tween_win(settings, Vector2i(300, 80), Vector2i(20, 80))
	tween_win(login, Vector2i(300, 320), Vector2i(815, 284))
	tween_win(button, Vector2i(300, 300), Vector2i(20, 204))
	tween_win(breakout, Vector2i(300, 300), Vector2i(375, 80))
	tween_win(runner, Vector2i(300, 300), Vector2i(710, 80))

	Events.games_start.emit()
	games_running = 4


func tween_win(win: Window, wsize: Vector2i, wposition: Vector2i, duration: float = 0.15) -> void:
	var tween = win.create_tween()
	notif_sound.play()
	tween.tween_callback(win.show)
	tween.tween_property(win, ^"size", wsize, duration)
	tween.tween_property(win, ^"position", wposition, duration)
	tween.play()


func show_password_notif() -> void:
	self.log_window_shown = true
	tween_win(syslog, Vector2i(600, 300), Vector2i(500, 300))


func _on_score_update(delta: int) -> void:
	self.score += delta
	%ScoreValue.text = "%04d" % self.score

	if self.score >= self.win_threshold and !self.log_window_shown:
		show_password_notif.call_deferred()


func _on_password_attempt(input: String) -> void:
	var success := input == self.password
	Events.password_result.emit(success)
	if success:
		syswin.set_score(self.score)
		tween_win(syswin, Vector2i(300, 300), Vector2i(550, 300))


func _on_mini_game_over(_game: GameNode, _something: bool) -> void:
	gameover_sound.play()
	games_running -= 1


func _on_time_timeout() -> void:
	var time := Time.get_time_dict_from_system()
	%Time.text = time_fmt % [ time.hour, time.minute ]
