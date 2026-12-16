class_name TooltipIngredient
extends Tooltip

@onready var icon: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/Icon

var ingredient: Ingredient

func set_ingredient(ing: Ingredient):
	ingredient = ing
	icon.texture = ingredient.icon_sprite
	title_label.text = ingredient.full_name
