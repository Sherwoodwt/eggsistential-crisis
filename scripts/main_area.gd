extends Node

@onready var money_bump: Bump = $UI/Bump
@onready var served_bump: Bump = $UI/Bump2
@onready var ui_served: Label = $UI/Bump2/Served
@onready var ui_money: Label = $UI/Bump/Money
@onready var ui_score_debug: Label = $UI/Score_DEBUG
@onready var ui_reputation: TextureProgressBar = $UI/Reputation
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var check_box: CheckBox = $UI/HBoxContainer/CheckBox

@export var game_lost_sound: AudioStream
@export var fail_sound: AudioStream
@export var purchase_sound: AudioStream

func _ready():
	_handle_toggle_tooltips(check_box.button_pressed)
	check_box.toggled.connect(_handle_toggle_tooltips)
	Globals.reputation = ui_reputation.max_value
	SignalBus.sale_made.connect(_refresh)
	SignalBus.customer_expired.connect(func(_c): _handle_expire())
	SignalBus.ticket_expired.connect(func(_t): _handle_expire())
	SignalBus.inventory_purchased.connect(func(_a): _handle_purchase())

func _refresh(ticket: Ticket):
	Globals.served_count += 1
	ui_served.text = "SERVED: %d" % Globals.served_count
	ui_money.text = "$%.2f" % Globals.money
	var score := ticket.sandwich_match_score
	if score >= 2:
		_change_reputation(1)
	else:
		_change_reputation(floor((score - 1) * .5))

func _handle_toggle_tooltips(on: bool):
	var nodes: Array[HoverShow]
	nodes.assign(get_tree().get_nodes_in_group("tooltip_hovers"))
	for node in nodes:
		node.disabled = not on

func _handle_expire():
	audio.stream = fail_sound
	audio.play()
	_change_reputation(-4)

func _handle_purchase():
	audio.stream = purchase_sound
	audio.play()
	money_bump.trigger_bump()
	ui_money.text = "$%.2f" % Globals.money

func _change_reputation(amount: int):
	Globals.reputation += amount
	ui_reputation.value = Globals.reputation
	if ui_reputation.value <= 0:
		audio.stream = game_lost_sound
		audio.play()
		await get_tree().create_timer(1).timeout
		SignalBus.lose.emit()
