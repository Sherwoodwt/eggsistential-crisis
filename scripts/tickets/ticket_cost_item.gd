class_name TicketCostItem
extends TicketItem

@onready var label: Label = $Hbox/Name
@onready var cost: Label = $Hbox/Cost

func _ready():
	super()
	_update()
	SignalBus.inventory_updated.connect(_handle_inventory_update)

func _handle_inventory_update(id: String, amount: int):
	if _ingredient and id == _ingredient.id:
		_update()
	if amount <= 0:
		modulate = Color(modulate, .5)
	else:
		modulate = Color(modulate, 1.0)

func _update():
	sprite.texture = _ingredient.icon_sprite
	label.text = _ingredient.label
	if _ingredient.base_price > 0:
		cost.text = "$%.2f" % _ingredient.base_price
	else:
		cost.text = ""
