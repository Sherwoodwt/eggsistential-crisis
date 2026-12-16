class_name TicketItem
extends PanelContainer

@onready var sprite: TextureRect = $Hbox/TextureRect

@export var _ingredient: Ingredient
@export var tooltip: TooltipIngredient

func _ready():
	if _ingredient:
		set_ingredient(_ingredient)

func set_ingredient(ing: Ingredient):
	_ingredient = ing
	if tooltip:
		# TODO: this isn't working, hover's target's mouse_entered not triggered
		tooltip.set_ingredient(_ingredient)

func _handle_click():
	pass
