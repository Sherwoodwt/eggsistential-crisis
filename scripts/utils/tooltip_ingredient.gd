class_name TooltipIngredient
extends Tooltip

@onready var props_space: Control = $MarginContainer2/VBoxContainer/Props
@onready var cook_method_space: Control = $MarginContainer2/VBoxContainer/HBoxContainer2
@onready var icon: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/Icon

# Would make sense to associate with cook_methods, but because they don't persist
# it would have to be manually set each time
@export var methods: Dictionary[String, PackedScene]
@export var raw_icon: PackedScene
@export var sauce_icon: PackedScene
@export var stuck_icon: PackedScene
var ingredient: Ingredient

func set_ingredient(ing: Ingredient):
	ingredient = ing
	icon.texture = ingredient.icon_sprite
	title_label.text = ingredient.label
	# set props
	for c in props_space.get_children():
		props_space.remove_child(c)
	if not ingredient.is_edible:
		props_space.add_child(raw_icon.instantiate())
	if ingredient.is_sauce:
		props_space.add_child(sauce_icon.instantiate())
	if ingredient.is_stuck:
		props_space.add_child(stuck_icon.instantiate())
	# set cook methods
	for c in cook_method_space.get_children():
		cook_method_space.remove_child(c)
	for method in ingredient.cook_methods:
		var key = method.cooker
		if method.alternative:
			key += "_disabled"
		var inst = methods[key].instantiate()
		cook_method_space.add_child(inst)
