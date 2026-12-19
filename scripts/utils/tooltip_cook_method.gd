class_name TooltipCookMethod
extends Tooltip

@onready var result: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/PanelContainer/Result
@onready var tooltip: Tooltip = $MarginContainer2/VBoxContainer/HBoxContainer/PanelContainer/Result/HoverShow/Tooltip


func set_method(method: CookMethod):
	result.texture = method.result.icon_sprite
	tooltip.title_label.text = method.result.label
