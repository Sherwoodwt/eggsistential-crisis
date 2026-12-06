class_name FridgeItem
extends PanelContainer

@onready var icon: TextureRect = $Hbox/TextureRect
@onready var label: Label = $Hbox/Name
@onready var will_take_amount: Label = $Hbox/WillTake
@onready var quantity: Label = $Hbox/Quantity

@export var container: IngredientContainer
@export var ingredient_scene: PackedScene # could be different than container
@export var prep_zone: CuttingBoard # if set, put ingredient here instead. Block if occupied. NOT A REAL prep_zone, RENAME THOSE

var _ingredient: Ingredient
var disabled: bool
var entered: bool

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	SignalBus.ingredient_used.connect(_check_update)
	_ingredient = ingredient_scene.instantiate()
	_update_text()

func _on_mouse_entered():
	entered = true
	if not disabled:
		_set_highlight(true)

func _on_mouse_exited():
	entered = false
	if not disabled:
		_set_highlight(false)

func _input(event: InputEvent) -> void:
	if disabled: return
	if entered and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if prep_zone:
			if not prep_zone.ingredient:
				var inst := ingredient_scene.instantiate() as Ingredient
				add_child(inst)
				prep_zone.container = container
				prep_zone.place_ingredient(inst)
		else:
			container.refill()
			_update_text()

func _check_update(container: IngredientContainer):
	if self.container == container:
		_update_text()

func _update_text():
	var diff = container.capacity - container.amount
	icon.texture = _ingredient.icon_sprite
	label.text = _ingredient.label
	var will_take = min(container.refill_amount, container.capacity - container.amount)
	will_take_amount.text = "-%d" % will_take if will_take > 0 else ""
	quantity.text = "%d" % Globals.inventory.item_stock[container.ingredient_id].amount
	disabled = diff == 0
	if disabled:
		modulate = Color(modulate, .5)
		_set_highlight(false)
	else:
		modulate = Color(modulate, 1.0)

func _set_highlight(on: bool):
	var style = get_theme_stylebox("panel").duplicate() as StyleBoxTexture
	style.modulate_color = Color(style.modulate_color, 1.0 if on else 0.0)
	add_theme_stylebox_override("panel", style)
