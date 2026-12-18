class_name Ticket
extends Control

signal done_totaling(total: float)

@onready var highlight_shader: Shader = preload("res://shaders/ready.gdshader")
@onready var items: Node = $MarginContainer/VBoxContainer
@onready var button: Button = $Button
@onready var progress: TextureProgressBar = $TextureProgressBar
@onready var timer: Timer = $Timer
@onready var picture: TextureRect = $Picture

@export var time: float
@export var ticket_item_scene: PackedScene
@export var totaling_scene: PackedScene
@export var for_order: bool
@export var sandwich: Array[IngredientData]
@export var customer: Customer
@export var sandwich_match: Bread
@export var sandwich_match_score: int

var highlight: ShaderMaterial
var original_height: float
var shifted_height: float
var sent: bool
var ticket_generator: TicketGenerator
var time_multiplier: float

func _ready():
	original_height = global_position.y
	shifted_height = global_position.y + 10
	highlight = ShaderMaterial.new()
	highlight.shader = highlight_shader
	if for_order:
		picture.texture = customer.texture
		timer.wait_time = time
		timer.timeout.connect(_fail_ticket)
		timer.start()
		progress.visible = true
		progress.max_value = time
		progress.value = progress.max_value
	button.mouse_entered.connect(_mouse_entered)
	button.mouse_exited.connect(_mouse_exited)
	button.pressed.connect(_handle_click)
	SignalBus.counter_updated.connect(check_ready)
	# store sandwich in ticket and hide it
	if sandwich:
		set_sandwich(sandwich)

func _process(delta: float) -> void:
	if for_order:
		progress.value = timer.time_left

func _mouse_entered():
	if material:
		global_position.y = shifted_height
		SignalBus.ticket_highlighted.emit(self)

func _mouse_exited():
	if not sent:
		global_position.y = original_height
		SignalBus.ticket_unhighlighted.emit(self)

func _handle_click():
	if not material: # only when ready to go
		return
	sent = true
	material = null
	_mouse_exited()
	timer.stop()
	SignalBus.send_ticket.emit(self)

func set_time_multiplier(multiplier: float):
	time_multiplier = multiplier
	var ratio = timer.time_left / timer.wait_time
	var max_time = time * time_multiplier
	progress.max_value = max_time
	timer.start(max_time * ratio)

func set_sandwich(sandwich: Array[IngredientData]):
	for i in range(sandwich.size()):
		var already_included := false
		for ticket_item: TicketItem in items.get_children(): # increment if already exists
			if ticket_item._ingredient.id == sandwich[i].id:
				ticket_item._handle_click()
				already_included = true
		if not already_included:
			var item := ticket_item_scene.instantiate() as TicketItem
			item._ingredient = sandwich[i]
			items.add_child(item)

# used for ingredient list
func clear_sandwich():
	for item in items.get_children():
		item.queue_free()

# checks and sets match score
# score == 2 - difference_count
func check_ready(sandwiches: Array[Bread]):
	if !for_order or sent: return
	var best_score := -50
	var best_sandwich: Bread = null
	for sand in sandwiches:
		var score := 2 - sand.compare_differences(sandwich)
		if score > best_score:
			best_score = score
			best_sandwich = sand
	if best_sandwich:
		sandwich_match = best_sandwich
		sandwich_match_score = best_score
		material = highlight
	else:
		sandwich_match = null
		sandwich_match_score = -50
		material = null

func start_totaling():
	ticket_generator.pause_streak(true)
	z_index = 20
	var inst = totaling_scene.instantiate() as Totaling
	inst.ticket = self
	inst.bonus = ticket_generator.bonus
	add_child(inst)
	move_child(inst, 0)
	var total = await inst.done
	ticket_generator.pause_streak(false)
	done_totaling.emit(total)

func _fail_ticket():
	timer.stop()
	SignalBus.ticket_expired.emit(self)
