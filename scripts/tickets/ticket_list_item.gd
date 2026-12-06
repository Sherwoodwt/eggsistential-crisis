class_name TicketListItem
extends TicketItem

@onready var label: Label = $Hbox/Label

var count: int

func _ready() -> void:
	super()
	count = 1
	sprite.texture = _ingredient.icon_sprite
	label.text = _ingredient.label

#override
func _handle_click():
	count += 1
	label.text = "X%d %s" % [count, _ingredient.label]
