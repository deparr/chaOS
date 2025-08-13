extends GameNode

enum State {
	## game ready to start
	ready,
	## ball on paddle, about to start play
	tee,
	## ball is in motion
	play,
	## ball has been missed, game over
	gameover,
}

const block_scene: PackedScene = preload("res://scenes/breakout_block.tscn")
const block_width := 24
const block_height := 12

@export var ball_speed := 85.0
@export var max_ball_speed := 110.0
@export var paddle_speed := 230.0
@export var paddle_angle_influence := 0.18
@export var padding_bottom := 30.0
@export var tee_offset := Vector2(0.0, -16.0)
@export var block_colors: PackedColorArray
@export var block_padding := 8.0
@export var score_per_block := 2
@export var full_clear_bonus := 30

var state := State.ready
var board_cleared := false

@onready var paddle: AnimatableBody2D = $Paddle
@onready var ball: CharacterBody2D = $Ball
@onready var blocks: Node = $Blocks
@onready var tee_timer: Timer = $TeeTimer
@onready var top_wall: StaticBody2D = $Walls/Top
@onready var bot_wall: StaticBody2D = $Walls/Bottom
@onready var left_wall: StaticBody2D = $Walls/Left
@onready var right_wall: StaticBody2D = $Walls/Right
@onready var block_sound: AudioStreamPlayer2D = $BlockSound
@onready var wall_sound: AudioStreamPlayer2D = $WallSound


func _ready() -> void:
	assert(block_colors.size() >= 5, "Breakout needs 5 colors to color blocks with")
	super()
	self.get_viewport().size_changed.connect(_on_window_resize)
	_on_window_resize()

	for i in 5:
		for j in 7:
			var block := block_scene.instantiate()
			block.modulate = block_colors[i]
			block.position = Vector2(
					52.0 + j * self.block_padding + j * self.block_width,
					24.0 + i * self.block_padding + i * self.block_height
			)
			blocks.add_child(block)


func _physics_process(delta: float) -> void:
	var paddle_movement := Input.get_axis(&"move_left", &"move_right")
	var paddle_motion := Vector2.RIGHT * self.paddle_speed * paddle_movement * delta
	paddle.move_and_collide(paddle_motion)

	if self.state <= State.tee:
		ball.position = paddle.position + tee_offset
	else:
		ball.velocity = ball.velocity.limit_length(self.max_ball_speed)
		var ball_motion := ball.velocity * ball_speed * delta
		var coll := ball.move_and_collide(ball_motion)
		if coll:
			var other := coll.get_collider()
			if other == self.bot_wall and not self.board_cleared:
				self.end_game()
				return

			ball.velocity = ball.velocity.bounce(coll.get_normal())

			var hit_sound := wall_sound
			if other == self.paddle:
				ball.velocity += (paddle_motion * self.paddle_angle_influence)
			elif other.is_in_group(&"breakout_blocks"):
				other.collision_layer = 0
				other.hide()
				blocks.remove_child(other)
				other.queue_free()

				Events.global_score_update.emit(self.score_per_block)
				self.score += score_per_block

				hit_sound = block_sound

				if blocks.get_child_count() == 0:
					self.score += self.full_clear_bonus
					Events.global_score_update.emit(self.full_clear_bonus)
					self.end_game()

			hit_sound.play()


func start_game() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	var rect := viewport.get_visible_rect()

	paddle.position = Vector2(float(rect.size.x / 2), float(rect.size.y) - self.padding_bottom) 
	ball.position = paddle.position + self.tee_offset

	top_wall.position = Vector2(float(rect.size.x / 2), 0.0)
	bot_wall.position = Vector2(float(rect.size.x / 2), float(rect.size.y))
	left_wall.position = Vector2(0.0, float(rect.size.y / 2))
	right_wall.position = Vector2(float(rect.size.x), float(rect.size.y / 2))

	tee_timer.start()
	self.state = State.tee


func end_game() -> void:
	self.state = State.gameover
	ball.velocity = Vector2.ZERO
	ball.hide()

	var gameover = $Ui/GameoverDisplay
	gameover.set_score(self.score)
	gameover.set_rank(Rank.A)
	gameover.show()

	Events.mini_game_over.emit(self, false)


func _on_tee_timeout() -> void:
	self.state = State.play
	ball.velocity = Vector2.from_angle(randf_range(-PI * 5 / 6, -PI / 6))
