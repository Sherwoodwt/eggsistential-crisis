class_name Inventory
extends Resource

@export var bread_scenes: Array[PackedScene]
@export var sauce_scenes: Array[PackedScene]
@export var egg_scenes: Array[PackedScene]
@export var topping_scenes: Array[PackedScene]
@export var stock_items: Array[PackedScene]

# id: {amount: int, scene: PackedScene}
var item_stock: Dictionary

func get_ingredient(id: String) -> PackedScene:
	if item_stock.has(id):
		return item_stock[id].scene
	return null

#var breads: Array[Bread]
#var sauces: Array[Ingredient]
#var eggs: Array[Ingredient]
#var toppings: Array[Ingredient]
#
#func _ready():
	#bread_scenes.map(func(s): return s.instantiate()).assign(breads)
	#sauce_scenes.map(func(s): return s.instantiate()).assign(sauces)
	#egg_scenes.map(func(s): return s.instantiate()).assign(eggs)
	#topping_scenes.map(func(s): return s.instantiate()).assign(toppings)
