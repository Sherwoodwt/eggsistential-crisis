extends Node

@onready var inventory: Inventory = preload("res://scenes/resources/Toppings.tres") as Inventory

var money: float
var reputation: float
var served_count: int

@export var high_scores: Array[HighScore]

func _ready():
	var save := SaveFiles.get_memory("SaveData")
	if save.keys().size() == 0:
		# set default
		update_high_scores("Peep", 300)
		update_high_scores("Sheep", 100)
		update_high_scores("Phillipe", 5)
	else:
		high_scores.clear()
	for k in (save as Dictionary).keys():
		var hs = HighScore.new()
		hs.label = k
		hs.score = save[k]
		high_scores.append(hs)
	high_scores.sort_custom(func(a, b): return a.score > b.score)
	
	SignalBus.ingredient_refilled.connect(_handle_refill)
	for item in inventory.stock_items:
		var ing = item.instantiate() as Ingredient
		inventory.item_stock[ing.id] = {"amount": 4, "scene": item} # TODO: how to handle amounts?
		ing.queue_free()

func _handle_refill(ingredient: Ingredient):
	if inventory.item_stock.has(ingredient.id):
		inventory.item_stock[ingredient.id].amount -= 1
		SignalBus.inventory_updated.emit(ingredient.id)

func update_high_scores(label: String, score: float):
	if high_scores.size() < 3 or high_scores.any(func(hs): return score > hs.score):
		var hs = HighScore.new()
		hs.label = label
		hs.score = score
		high_scores.append(hs)
		high_scores.sort_custom(func(a, b): return a.score > b.score)
		if high_scores.size() > 3:
			high_scores.pop_back()
		_save_score()

func _save_score():
	var dict = {}
	for h in high_scores:
		dict[h.label] = h.score
	SaveFiles.set_memory("SaveData", dict)
