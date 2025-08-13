extends GameNode

enum State {
	## game ready to start
	ready,
	## bro is running
	play,
	## bro fell, game over
	gameover
}

@export var score_per_wall := 4
@export var wall_offset := Vector2(0.0, -45.5)
@export var wall_speed := Vector2(-90.0, 0)
@export var wall_speed_increment := 40.0
@export var min_wall_time := 5.0
@export var max_wall_time := 8.0
@export var jump_impulse := -4000.0
@export var max_jump_frames := 6
@export var max_speed := 1100.0

var wall_active := false
var state := State.ready
var jump_frames := 0
var wall_reset_pos := Vector2()

@onready var bro: CharacterBody2D = $Bro
@onready var wall: AnimatableBody2D = $Wall
@onready var platform: StaticBody2D = $Platform
@onready var caution_sign: AnimatedSprite2D = $CautionSign
@onready var wall_timer: Timer = $WallTimer


func _ready() -> void:
	super()
	self.get_viewport().size_changed.connect(_on_window_resize)
	_on_window_resize()


func _physics_process(delta: float) -> void:

	if bro.is_on_floor():
		jump_frames = 0
		if Input.is_action_just_pressed(&"jump"):
			bro.velocity.y += jump_impulse * delta
	else:
		if Input.is_action_pressed(&"jump") and jump_frames < max_jump_frames:
			bro.velocity.y += jump_impulse * delta
			jump_frames += 1
		else:
			bro.velocity += bro.get_gravity() * delta

	bro.velocity = bro.velocity.limit_length(self.max_speed)
	bro.move_and_slide()

	var col: KinematicCollision2D
	if wall_active:
		# wall.velocity = self.wall_speed
		# wall_collided = wall.move_and_slide()
		col = wall.move_and_collide(self.wall_speed * delta)
		if col != null:
			if col.get_normal().is_equal_approx(Vector2.RIGHT):
				bro.velocity.x = wall_speed.x

	if col == null:
		bro.velocity.x = 0.0


func start_game() -> void:
	var viewport = self.get_viewport()
	if viewport == null:
		return

	var rect := viewport.get_visible_rect()
	self.platform.position.x = rect.size.x / 2
	self.platform.position.y = rect.size.y * 0.7
	
	self.bro.position.x = rect.size.x / 2
	self.bro.position.y = self.platform.position.y - 60.0

	self.caution_sign.position = Vector2(rect.size.x - 40, rect.size.y / 2 - 30)

	self.wall_reset_pos = Vector2(rect.size.x + 80, self.platform.position.y + self.wall_offset.y)
	self.wall.position = self.wall_reset_pos

	wall_timer.wait_time = randf_range(min_wall_time, max_wall_time)
	wall_timer.start()

	$DeathPlane.monitoring = true
	$DeathPlane2.monitoring = true

	self.state = State.play


func end_game() -> void:
	self.state = State.gameover

	wall_timer.stop()

	self.bro.position.x = self.platform.position.x
	self.bro.position.y = self.platform.position.y - 60.0

	$DeathPlane.set_deferred(&"monitoring", false)
	$DeathPlane2.set_deferred(&"monitoring", false)

	var gameover = $Ui/GameoverDisplay
	gameover.set_score(self.score)
	gameover.set_rank(Rank.A)
	gameover.show()
	Events.mini_game_over.emit(self, false)


func _on_death_plane_body_entered(body: Node2D) -> void:
	if body == bro:
		self.end_game()
		return

	if body == wall:
		if self.state == State.play:
			self.score += self.score_per_wall
			Events.global_score_update.emit(self.score_per_wall)
			self.wall_speed.x -= self.wall_speed_increment 
		self.wall_active = false
		self.wall.position = self.wall_reset_pos
		self.wall_timer.wait_time = randf_range(min_wall_time, max_wall_time)
		self.wall_timer.start()


func _on_wall_timeout() -> void:
	$WallIncomingSound.play()
	caution_sign.play()
	self.wall_active = true
