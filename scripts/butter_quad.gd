class_name ButterQuad
extends Area2D

signal just_buttered

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D

var is_buttered: bool
var disabled: bool
var _frame_count: int

func _ready():
	_frame_count = animation.sprite_frames.get_frame_count("default")

func butter():
	if disabled:
		return
	is_buttered = true
	animation.show()
	animation.frame = randi_range(0, _frame_count - 1)
	animation.play()
	just_buttered.emit()

func remove_butter():
	is_buttered = false
	animation.hide()
	animation.stop()
