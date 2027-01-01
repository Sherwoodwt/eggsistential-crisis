extends Node

var _tutorials: Array[InstructionChain]
var _queued_tutorials: Array[InstructionChain]
var _running: bool

# vars for state management
var _first_egg_done: bool
var _first_meat_done: bool
var _first_fry_bread_done: bool
var _first_melted_cheese_done: bool
var _first_burn_done: bool
var _first_cutting_board_done: bool
var _first_egg_bowl_done: bool
var _first_oe_egg_done: bool

func _ready():
	SignalBus.trigger_tutorial.connect(_tutorial_triggered)
	_tutorials.assign(get_children().filter(func(c): return c is InstructionChain))
	for tutorial in _tutorials:
		tutorial.complete.connect(_complete_tutorial)
	
	# connecting signals to specific behaviors (see how this works)
	SignalBus.ticket_created.connect(func(_t): _first_egg())
	SignalBus.ticket_created.connect(_first_meat)
	SignalBus.ticket_created.connect(_first_fry_bread)
	SignalBus.ticket_created.connect(_first_melted_cheese)
	SignalBus.done_cookin.connect(_first_burn)
	SignalBus.put_on_cutting_board.connect(_first_cutting_board)
	SignalBus.ticket_created.connect(_first_egg_bowl)
	SignalBus.ticket_created.connect(_first_oe_egg)

func _complete_tutorial(id: String):
	var i = _queued_tutorials.find_custom(func(t): return t.id == id)
	if i < 0:
		printerr("Missing tutorial")
	var tutorial = _queued_tutorials[i]
	tutorial.queue_free()
	_queued_tutorials.remove_at(i)
	_running = false
	_start()

func _tutorial_triggered(id: String, target: Zone = null):
	for i in range(0, _tutorials.size()):
		if _tutorials[i].id == id:
			var tut = _tutorials.pop_at(i)
			tut.override = target
			_queued_tutorials.append(tut)
			_start()
			return

func _start():
	if _queued_tutorials.size() <= 0:
		return
	if not _running:
		_running = true
		_queued_tutorials.front()._start_instruction()

# TUTORIAL TRIGGERS
#
func _first_egg():
	if not _first_egg_done:
		_first_egg_done = true
		_tutorial_triggered("first_egg")

func _first_meat(ticket: Ticket):
	if not _first_meat_done and \
		ticket.sandwich.any(func(i): return i.id == "sausage" or i.id == "bacon"):
		_first_meat_done = true
		_tutorial_triggered("first_meat")

func _first_fry_bread(ticket: Ticket):
	if not _first_fry_bread_done and \
		ticket.sandwich.any(func(i): return i.id == "fried_bagel" or i.id == "fried_toast"):
		_first_fry_bread_done = true
		_tutorial_triggered("first_fry_bread")

func _first_melted_cheese(ticket: Ticket):
	if not _first_melted_cheese_done and \
		ticket.sandwich.any(func(i): return i.id == "melted_cheese"):
		_first_melted_cheese_done = true
		_tutorial_triggered("first_melted_cheese")

func _first_burn(ingredient: Ingredient):
	if not _first_burn_done and ingredient.data.is_stuck:
		_first_burn_done = true
		_tutorial_triggered("first_burn", ingredient.dropzone)

func _first_cutting_board():
	if not _first_cutting_board_done:
		_first_cutting_board_done = true
		_tutorial_triggered("first_cutting_board")

func _first_egg_bowl(ticket: Ticket):
	if not _first_egg_bowl_done and \
		ticket.sandwich.any(func(i): return i.id == "scrambled_egg"):
		_first_egg_bowl_done = true
		_tutorial_triggered("first_egg_bowl")

func _first_oe_egg(ticket: Ticket):
	if not _first_oe_egg_done and \
		ticket.sandwich.any(func(i): return i.id == "over_easy_egg"):
		_first_oe_egg_done = true
		_tutorial_triggered("first_oe_egg")
