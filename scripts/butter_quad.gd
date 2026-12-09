class_name ButterQuad
extends Area2D

signal just_buttered

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D

var is_buttered: bool
var disabled: bool

func butter():
	if disabled:
		return
	is_buttered = true
	animation.show()
	animation.play()
	just_buttered.emit()

func remove_butter():
	is_buttered = false
	animation.hide()
	animation.stop()
