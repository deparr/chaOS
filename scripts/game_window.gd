class_name GameWindow
extends Window


func _ready() -> void:
	# get title from game scene
	assert(self.get_child_count() > 0, "Game window requires a child game node")
	var game_node: GameNode = self.get_child(0)
	self.set_title(game_node.get_title())
	self.min_size = game_node.get_min_size()

	# make sure all windows are renering correctly
	# and playing audio
	self.disable_3d = true
	self.canvas_item_default_texture_filter = DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	self.audio_listener_enable_2d = true
	self.content_scale_aspect = CONTENT_SCALE_ASPECT_KEEP
	# maybe
	# games should at least specify a min size
	# self.unresizable = true
