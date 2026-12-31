class_name FridgeItem
extends PanelContainer

@onready var icon: TextureRect = $Hbox/TextureRect
@onready var label: Label = $Hbox/Name
@onready var will_take_amount: Label = $Hbox/WillTake
@onready var quantity: Label = $Hbox/Quantity

@export var ingredient_scene: PackedScene # could be different than container
@export var container: IngredientContainer
@export var data: IngredientData
@export var prep_zone: CuttingBoard # if set, put ingredient here instead. Block if occupied. NOT A REAL prep_zone, RENAME THOSE
@export var arcade_mode: bool = true # TODO: Eventually have non-arcade modes

var disabled: bool
var entered: bool

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	SignalBus.ingredient_used.connect(_check_update)
	SignalBus.ingredient_refilled.connect(_check_update)
	SignalBus.inventory_purchased.connect(func(_a): _check_update(container))
	SignalBus.sale_made.connect(func(_a): _update_text())
	# TODO: idfk
	Globals.inventory.item_stock[data.id].amount = data.refill_amount * 4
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
				inst.data = data
				add_child(inst)
				prep_zone.container = container
				prep_zone.place_ingredient(inst)
		else:
			if arcade_mode:
				var amount = data.cost * data.refill_amount
				if Globals.money >= amount or true:
					Globals.money -= amount
					# TODO: Move this to just happen at money in main HUD
					var text = GuiLogger.print("-%.2f" % amount, Color.RED)
					text.global_position = global_position
					get_tree().root.add_child(text)
					container.refill()
					SignalBus.inventory_purchased.emit(amount)
			else:
				container.refill()
				Globals.inventory.item_stock[data.id].amount -= data.refill_amount
				var stock = Globals.inventory.item_stock[data.id]
				SignalBus.inventory_updated.emit(data.id, stock.amount)
			_update_text()

func _check_update(affected_container: IngredientContainer):
	if self.container == affected_container:
		_update_text()

func _update_text():
	var diff = container.capacity - container.amount
	icon.texture = data.icon_sprite
	label.text = data.label
	will_take_amount.text = ""
	if arcade_mode:
		quantity.text = "$%.2f" % (data.cost * data.refill_amount)
	else:
		quantity.text = "%d" % Globals.inventory.item_stock[container.data.id].amount
		if diff >= data.refill_amount:
			will_take_amount.text = "-%d" % data.refill_amount
	# disable if container not empty enough, or if too poor to buy 
	disabled = container.amount == container.capacity or Globals.money < data.cost * data.refill_amount
	if disabled:
		modulate = Color(modulate, .5)
		_set_highlight(false)
	else:
		modulate = Color(modulate, 1.0)

func _set_highlight(on: bool):
	var style = get_theme_stylebox("panel").duplicate() as StyleBoxTexture
	style.modulate_color = Color(style.modulate_color, 1.0 if on else 0.0)
	add_theme_stylebox_override("panel", style)
