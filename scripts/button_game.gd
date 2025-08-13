extends GameNode

enum State {
	## waiting for game to start
	ready,
	## waiting for alarm to proc
	idle,
	## alarm is going off, button needs to be pressed
	alarm,
	## button has been pressed, reseting alarm
	arming,
	## game over, player failed to press the button fast enough
	gameover,
}

# @export var background_color := Color(0.90, 0.85, 0.79, 1.0)
## minimum possible time before the alarm goes off
@export var alarm_min_wait := 5.0
## maximum possible time before the alarm goes off
@export var alarm_max_wait := 20.0
## how long the player has to click the button after the alarm goes off,
## cummulative
@export var click_wait := 10.0
@export var misclick_penalty := 0.25
@export var score_per_disarm := 1
@export var disarms_for_full_clear := 10
@export var full_clear_bonus := 30

var button_radius2 := 23.0
var button_radius_scale := 23.0
var state := State.ready
var disarms_remaining: int

@onready var button: AnimatedSprite2D = $TheButton
@onready var caution: AnimatedSprite2D = $Ui/CautionSign
@onready var alarm_timer: Timer = $AlarmTimer
@onready var click_timer: Timer = $ClickTimer
@onready var click_time_label: Label = $Ui/ClickTimeLabel
@onready var disarms_remaining_display: TextureProgressBar = $Ui/DisarmsRemaining
@onready var alarm_sound: AudioStreamPlayer2D = $AlarmSound
@onready var click_sound: AudioStreamPlayer2D = $ClickSound


func _ready() -> void:
	super()
	self.get_viewport().size_changed.connect(_on_window_resize)
	_on_window_resize()
	caution.hide()
	self.disarms_remaining = self.disarms_for_full_clear
	disarms_remaining_display.value = disarms_remaining
	disarms_remaining_display.max_value = disarms_remaining
	disarms_remaining_display.min_value = 0.0


func _process(_delta: float) -> void:
	click_time_label.text = "%0.4f" % click_timer.time_left 


func _unhandled_input(event: InputEvent) -> void:
	if self.state == State.gameover:
		return

	if event is InputEventMouseButton:
		if event.is_pressed():
			if event.position.distance_squared_to(button.position) < button_radius2:
				self.click_button()
		else:
			button.play(&"unpressed")


func start_game() -> void:
	click_timer.wait_time = click_wait
	click_timer.paused = true
	click_timer.start()
	button.play(&"unpressed")
	self.reset_alarm()
	self.state = State.idle


func end_game() -> void:
	alarm_timer.stop()
	alarm_sound.stop()

	click_timer.paused = true
	self.state = State.gameover

	if self.disarms_remaining <= 0:
		self.score += self.full_clear_bonus
		Events.global_score_update.emit(self.full_clear_bonus)

	var gameover = $Ui/GameoverDisplay
	gameover.set_score(self.score)
	gameover.set_rank(Rank.A)
	gameover.show()
	Events.mini_game_over.emit(self, false)


func click_button() -> void:
	button.play(&"pressed")
	click_sound.play()
	match self.state:
		State.ready, State.arming, State.gameover:
			pass
		State.idle:
			var new_time = max(click_timer.time_left - self.misclick_penalty, 0.005)
			click_timer.start(new_time)
		State.alarm:
			self.state = State.arming
			self.reset_alarm()

			self.score += self.score_per_disarm
			Events.global_score_update.emit(self.score_per_disarm)

			self.disarms_remaining -= 1
			self.disarms_remaining_display.value = disarms_remaining
			if self.disarms_remaining <= 0:
				self.end_game.call_deferred()

			self.state = State.idle


func reset_alarm() -> void:
	click_timer.paused = true
	caution.stop()
	caution.hide()
	alarm_sound.stop()

	alarm_timer.wait_time = max(randf() * self.alarm_max_wait, self.alarm_min_wait)
	alarm_timer.start()


func state_name() -> String:
	var res := "invalid"
	match self.state:
		State.idle:
			res = "idle"
		State.alarm:
			res = "alarm"
		State.ready:
			res = "ready"
		State.gameover:
			res = "gameover"
		State.arming:
			res = "arming"
	return res


func _on_alarm_timeout() -> void:
	click_timer.paused = false
	caution.play()
	caution.show()
	alarm_sound.play()
	self.state = State.alarm


func _on_window_resize() -> void:
	super()
	var viewport := get_viewport()
	if viewport == null:
		return
	var rect := viewport.get_visible_rect()

	self.button.position = rect.size / 2.0
	self.button_radius2 = self.button_radius_scale * self.button.scale.x

	click_time_label.position = self.button.position + Vector2(-click_time_label.size.x / 2, button_radius2 + 30)

	self.button_radius2 *= self.button_radius2

	self.caution.position = rect.size * 0.2
