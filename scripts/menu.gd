extends Area2D

const BASE_PRICE: int = 5

@onready var ticket: Ticket = $HighlightMenu/Ticket

var demo_sandwich: Bread # makes an invalid sandwich composed of all current toppings

func _ready():
	# get first bread
	demo_sandwich = Globals.inventory.bread_scenes.front().instantiate()
	demo_sandwich.hide()
	demo_sandwich.label = "Base Price"
	demo_sandwich.base_price = BASE_PRICE
	add_child(demo_sandwich)
	for t in Globals.inventory.topping_scenes:
		_try_add_ingredient(t)
	ticket.set_sandwich(demo_sandwich)

func _try_add_ingredient(ingredient: PackedScene):
	var ing = ingredient.instantiate() as Ingredient
	var used := false
	for sim in ing.similar_ingredients:
		if demo_sandwich.ingredients.any(func(i): return i.id == sim):
			used = true
	if not used:
		add_child(ing)
		demo_sandwich.add_ingredient(ing)
	if not used:
		ing.queue_free()
