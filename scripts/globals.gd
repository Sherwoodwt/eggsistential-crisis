extends Node

@onready var inventory: Inventory = preload("res://scenes/resources/toppings.tres") as Inventory

var money: float = 20.0

var reputation: float
var served_count: int
var tooltips_enabled: bool

@export var high_scores: Array[HighScore]

func _ready():
	SignalBus.toggle_tooltip_setting.connect(_handle_toggle_tooltips)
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
	
	for item in inventory.stock:
		inventory.item_stock[item.id] = {"amount": 0, "data": item}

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

func _handle_toggle_tooltips(on: bool) -> void:
	tooltips_enabled = on
	var nodes: Array[HoverShow]
	nodes.assign(get_tree().get_nodes_in_group("tooltip_hovers"))
	for node in nodes:
		node.disabled = not tooltips_enabled
