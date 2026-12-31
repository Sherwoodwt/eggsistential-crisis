class_name TooltipIngredientComplex
extends TooltipIngredient

@onready var money: Label = $MarginContainer2/VBoxContainer/HBoxContainer/Label2
@onready var traits: HBoxContainer = $MarginContainer2/VBoxContainer/Traits
@onready var cook_methods: HBoxContainer = $MarginContainer2/VBoxContainer/CookMethods

@export var raw_scene: PackedScene
@export var sauce_scene: PackedScene
@export var stuck_scene: PackedScene
@export var bread_scene: PackedScene
@export var egg_scene: PackedScene

# cooker or cooker_disabled
@export var method_scenes: Dictionary[String, PackedScene]

func set_ingredient(ing: IngredientData):
	ingredient = ing
	icon.texture = ingredient.icon_sprite
	title_label.text = ingredient.full_name
	money.text = "$%.2f" % ing.base_price
	# traits
	if not ingredient.is_edible:
		traits.add_child(raw_scene.instantiate())
	if ingredient.is_sauce:
		traits.add_child(sauce_scene.instantiate())
	if ingredient.is_stuck:
		traits.add_child(stuck_scene.instantiate())
	if ingredient.is_egg:
		traits.add_child(egg_scene.instantiate())
	if ingredient is BreadData:
		traits.add_child(bread_scene.instantiate())
	# methods
	for method in ingredient.cook_methods:
		var id = method.cooker
		if method.alternative:
			id += "_disabled"
		cook_methods.add_child(method_scenes[id].instantiate())
