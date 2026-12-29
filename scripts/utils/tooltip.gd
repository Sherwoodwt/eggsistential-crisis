class_name Tooltip
extends Control

@export var title_label: Label
@export var text_label: Label
@export var title: String
@export var text: String

func _ready() -> void:
	SignalBus.toggle_tooltips.connect(func(v): visible = v)
	SignalBus.ingredient_grabbed.connect(func(_i): visible = false)
	SignalBus.ingredient_dropped.connect(func(): visible = true)
	if title:
		title_label.text = title
	if text:
		text_label.text = text
