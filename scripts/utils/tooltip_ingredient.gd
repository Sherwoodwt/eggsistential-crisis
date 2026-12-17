class_name TooltipIngredient
extends Tooltip

@onready var icon: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/Icon

var ingredient: IngredientData

func set_ingredient(ing: IngredientData):
	ingredient = ing
	icon.texture = ingredient.icon_sprite
	title_label.text = ingredient.full_name
