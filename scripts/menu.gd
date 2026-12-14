class_name Menu
extends Area2D

@onready var path: String = "res://scenes/food/"
@onready var highlight_menu: Control = $HighlightMenu
@onready var grid_container: GridContainer = $HighlightMenu/Ticket/MarginContainer/ScrollContainer/GridContainer
@onready var tooltip_ingredient: TooltipIngredient = $TooltipIngredient

@export var generic_ingredient_icon: PackedScene

var ingredient_icons: Array[Control]

func _ready():
	ingredient_icons = []
	_load_dir(path)

func _process(delta: float) -> void:
	if not highlight_menu.visible and tooltip_ingredient.visible:
		tooltip_ingredient.hide()

func show_ingredient(ing: Ingredient):
	if not ing:
		tooltip_ingredient.hide()
	else:
		tooltip_ingredient.show()
		tooltip_ingredient.set_ingredient(ing)

func _load_dir(path: String) -> void:
	var dir = DirAccess.open(path)
	dir.list_dir_begin()
	var filename = dir.get_next()
	while filename != "":
		var full_path = path.path_join(filename)
		if DirAccess.dir_exists_absolute(full_path):
			_load_dir(full_path)
		elif FileAccess.file_exists(full_path):
			var inst = load(full_path) as PackedScene
			if inst:
				var ing = inst.instantiate() as Ingredient
				var icon = generic_ingredient_icon.instantiate() as GenericIngredientIcon
				icon.ingredient = ing
				icon.add_child(ing)
				ing.hide()
				icon.menu = self
				icon.global_position = get_global_mouse_position()
				grid_container.add_child(icon)
		filename = dir.get_next()
	dir.list_dir_end()
