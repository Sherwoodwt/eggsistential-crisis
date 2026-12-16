class_name TooltipCookMethod
extends Tooltip

@onready var result: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/PanelContainer/Result
@onready var tooltip: Tooltip = $MarginContainer2/VBoxContainer/HBoxContainer/PanelContainer/Result/HoverShow/Tooltip

func set_method(method: CookMethod):
	var inst = method.cooked_ingredient.instantiate() as Ingredient
	result.texture = inst.icon_sprite
	tooltip.title_label.text = inst.label
	inst.queue_free()
