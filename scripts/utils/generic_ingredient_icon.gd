class_name GenericIngredientIcon
extends Control

@onready var texture_rect: TextureRect = $TextureRect

var menu: Menu
var ingredient: Ingredient
var entered: bool

func _ready():
	# TODO: Instead set a global ingredient tooltip in menu
	mouse_entered.connect(_handle_entered)
	mouse_exited.connect(_handle_exited)
	texture_rect.texture = ingredient.icon_sprite

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if entered:
			menu.show_ingredient(ingredient)
			self_modulate = Color(self_modulate, 1.0)
		else:
			self_modulate = Color(self_modulate, 0.0)

func _handle_entered():
	entered = true

func _handle_exited():
	entered = false
