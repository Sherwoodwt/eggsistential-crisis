extends Control

@export var area: Area2D

func _ready():
	visible = false
	area.mouse_entered.connect(_open)
	area.mouse_exited.connect(_close)

func _open():
	show()

func _close():
	hide()
