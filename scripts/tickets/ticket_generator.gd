class_name TicketGenerator
extends Node

const MAX_TICKETS := 4
const MAX_TOPPINGS := 6

@onready var ticket_bar = $Tickets/HBoxContainer

@export var toppings: Inventory
@export var ticket_prefab: PackedScene
@export var debug_mode: bool
@export var demo_sandwich: PackedScene

var tickets: Array[Ticket]
# temporary max which increases to actual MAX_TOPPINGS
var topping_cap: int = 2

func _ready():
	SignalBus.sale_made.connect(_handle_sale)
	SignalBus.ticket_expired.connect(remove_ticket)

func take_order(customer: Customer):
	if tickets.size() > MAX_TICKETS:
		print("TOO MANY TICKETS")
		return
	var ticket := ticket_prefab.instantiate() as Ticket
	ticket.customer = customer
	ticket.sandwich = random_sandwich()
	ticket_bar.add_child(ticket)
	ticket_bar.move_child(ticket, 0)
	tickets.append(ticket)
	SignalBus.ticket_created.emit(ticket)

# returns sandwich but doesn't add it to tree
func random_sandwich() -> Bread:
	if debug_mode:
		return demo_sandwich.instantiate() as Bread
	var bread = toppings.bread_scenes.pick_random().instantiate() as Bread
	var sauce_roll = randf()
	if sauce_roll > .5:
		bread.ingredients.append(toppings.sauce_scenes.pick_random().instantiate())
	if sauce_roll > .9:
		bread.ingredients.append(toppings.sauce_scenes.pick_random().instantiate())
	bread.ingredients.append(toppings.egg_scenes.pick_random().instantiate())
	var topping_count = randi_range(0, topping_cap)
	var topping_copy = toppings.topping_scenes.duplicate()
	for i in range(topping_count):
		var packed_scene = topping_copy.pop_at(randi_range(0, topping_copy.size()-1))
		var topping = packed_scene.instantiate()
		for ing in bread.ingredients:
			if ing.similar_ingredients.any(func(sim): return sim == topping.id):
				topping = ing.duplicate()
		bread.ingredients.append(topping)
	return bread

func _handle_sale(ticket: Ticket):
	if ticket in tickets:
		remove_ticket(ticket)
	if Globals.served_count > 2 * topping_cap:
		topping_cap = min(topping_cap + 1, MAX_TOPPINGS)

func has_room() -> bool:
	return tickets.size() < MAX_TICKETS

func remove_ticket(ticket: Ticket):
	var i = tickets.find(ticket)
	tickets[i].queue_free()
	tickets.remove_at(i)
