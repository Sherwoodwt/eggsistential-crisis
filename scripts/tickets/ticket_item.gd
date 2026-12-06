class_name TicketItem
extends PanelContainer

@onready var sprite: TextureRect = $Hbox/TextureRect

@export var _ingredient: Ingredient

func _ready():
	if _ingredient:
		set_ingredient(_ingredient)

func set_ingredient(ing: Ingredient):
	_ingredient = ing

func _handle_click():
	pass
