class_name FridgeItem
extends Control

@onready var icon: TextureRect = $TextureRect
@onready var label: Label = $Name
@onready var quantity: Label = $Quantity

@export var container: IngredientContainer

var _ingredient: Ingredient
var disabled: bool
var entered: bool

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	SignalBus.ingredient_used.connect(_check_update)
	_ingredient = container.ingredient_scene.instantiate()
	_update_text()

func _on_mouse_entered():
	entered = true

func _on_mouse_exited():
	entered = false

func _input(event: InputEvent) -> void:
	if disabled: return
	if entered and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		container.amount = min(container.amount + (container.capacity / 2), container.capacity)
		_update_text()

func _check_update(container: IngredientContainer):
	if self.container == container:
		_update_text()

func _update_text():
	var diff = container.capacity - container.amount
	icon.texture = _ingredient.icon_sprite
	label.text = _ingredient.label
	quantity.text = "%d / X" % diff
	disabled = diff == 0
	if disabled:
		modulate = Color(modulate, .5)
	else:
		modulate = Color(modulate, 1.0)
