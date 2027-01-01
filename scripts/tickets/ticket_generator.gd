class_name TicketGenerator
extends Node

const MAX_TICKETS := 4
const MAX_TOPPINGS := 6
const STREAK_THRESHOLD := 1
const STREAK_MULTIPLIER := .1
const STREAK_DEPLETE := .05

@onready var ticket_bar = $Tickets/HBoxContainer
@onready var streak_bar = $StreakBar
@onready var streak_amount_label: Label = $StreakBar/StreakAmount
@onready var streak_mult_label: Label = $StreakBar/StreakMult
@onready var streak_progress: TextureProgressBar = $StreakBar/TextureProgressBar

@export var toppings: Inventory
@export var ticket_prefab: PackedScene
@export var debug_mode: bool
@export var demo_sandwich: Array[IngredientData]

var unlocked_ingredient_flat_list: Array[IngredientData]
var tickets: Array[Ticket]
# temporary max which increases to actual MAX_TOPPINGS
var topping_cap: int = 2
var streak_amount: int
var bonus := 1.0
var deplete_amount: float
var _paused: bool

func _ready():
	for b in toppings.breads:
		unlocked_ingredient_flat_list.append(b)
	for e in toppings.eggs:
		unlocked_ingredient_flat_list.append(e)
	for t in toppings.toppings:
		unlocked_ingredient_flat_list.append(t)
	deplete_amount = STREAK_DEPLETE
	streak_bar.hide()
	SignalBus.sale_made.connect(_handle_sale)
	SignalBus.ticket_expired.connect(_handle_expired)
	SignalBus.customer_expired.connect(func(_c): _handle_customer_expired())
	SignalBus.new_day.connect(_increment_difficulty)

func _physics_process(_delta: float) -> void:
	if _paused:
		return
	if streak_amount > 0:
		streak_progress.value -= deplete_amount
		if streak_progress.value <= 0:
			streak_amount = 0
			bonus = 1.0
			_update_streak()

func take_order(customer: Customer):
	if tickets.size() > MAX_TICKETS:
		print("TOO MANY TICKETS")
		return
	var ticket := ticket_prefab.instantiate() as Ticket
	ticket.customer = customer
	ticket.ticket_generator = self
	ticket.sandwich = random_sandwich()
	ticket_bar.add_child(ticket)
	ticket_bar.move_child(ticket, 0)
	tickets.append(ticket)
	_update_streak()
	SignalBus.ticket_created.emit(ticket)

func random_sandwich() -> Array[IngredientData]:
	if debug_mode:
		return demo_sandwich
	var sandwich: Array[IngredientData] = []
	# always at least bread and eggs
	sandwich.append(toppings.breads.pick_random())
	sandwich.append(toppings.eggs.pick_random())
	var topping_count = randi_range(0, topping_cap)
	var topping_copy = toppings.toppings.duplicate()
	for i in range(topping_count):
		var topping = topping_copy.pop_at(randi_range(0, topping_copy.size()-1))
		for ing in sandwich:
			if ing.similar_ingredients.any(func(sim): return sim == topping.id):
				topping = ing.duplicate()
		sandwich.append(topping)
	return sandwich

func _handle_sale(ticket: Ticket):
	if ticket in tickets:
		if ticket.sandwich_match_score == 2:
			streak_amount += 1
		else:
			streak_amount = 0
		streak_progress.value = streak_progress.max_value
		_update_streak()
		remove_ticket(ticket)

func _handle_expired(ticket: Ticket):
	streak_amount = 0
	remove_ticket(ticket)

func _handle_customer_expired():
	streak_amount = 0
	_update_streak()

func _update_streak():
	bonus = 1.0
	for ticket in tickets:
		ticket.set_time_multiplier(1 + (tickets.size() * .2))
	if streak_amount < STREAK_THRESHOLD:
		streak_bar.hide()
		streak_progress.value = 0
		return
	streak_bar.show()
	bonus = 1 + (streak_amount * STREAK_MULTIPLIER)
	streak_amount_label.text = "Streak: %d" % streak_amount
	streak_mult_label.text = "X %.1f" % bonus
	deplete_amount = STREAK_DEPLETE - (.01 * tickets.size())

func _increment_difficulty(day: int):
	# each increment, add another similar ingredient
	var targets: Array[String]
	for sub in unlocked_ingredient_flat_list.map(func(i): return i.similar_ingredients):
		targets.append_array(sub)
	var similar_ingredients := toppings.similar_ingredient_pool.filter(func(i): return targets.has(i.id))
	var new_ing = similar_ingredients.pick_random()
	var new_ingredients = [new_ing]
	new_ingredients.append_array(similar_ingredients.filter(func(i): return new_ing.similar_ingredients.has(i.id)))
	for ing: IngredientData in new_ingredients:
		toppings.similar_ingredient_pool.remove_at(toppings.similar_ingredient_pool.find(ing))
		if ing is BreadData:
			toppings.breads.append(ing as BreadData)
		elif ing.is_egg:
			toppings.eggs.append(ing)
		else:
			toppings.toppings.append(ing)
		unlocked_ingredient_flat_list.append(ing)
	
	# each several increments, add a new kind of ingredient and increase the topping cap
	if day % 3 == 0:
		var ing: IngredientData = toppings.remaining_ingredient_pool.pick_random()
		toppings.remaining_ingredient_pool.remove_at(toppings.remaining_ingredient_pool.find(ing))
		if ing is BreadData:
			toppings.breads.append(ing as BreadData)
		elif ing.is_egg:
			toppings.eggs.append(ing)
		else:
			toppings.toppings.append(ing)
		unlocked_ingredient_flat_list.append(ing)
		topping_cap = min(topping_cap + 1, MAX_TOPPINGS)

func pause_streak(paused: bool):
	_paused = paused

func has_room() -> bool:
	return tickets.size() < MAX_TICKETS

func has_tickets() -> bool:
	return tickets.size() > 0

func remove_ticket(ticket: Ticket):
	var i = tickets.find(ticket)
	tickets[i].queue_free()
	tickets.remove_at(i)
	_update_streak()
