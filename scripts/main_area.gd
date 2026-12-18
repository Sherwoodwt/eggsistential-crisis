extends Node

@onready var money_bump: Bump = $CanvasLayer/Bump
@onready var served_bump: Bump = $CanvasLayer/Bump2
@onready var ui_served: Label = $CanvasLayer/Bump2/Served
@onready var ui_money: Label = $CanvasLayer/Bump/Money
@onready var ui_score_debug: Label = $CanvasLayer/Score_DEBUG
@onready var ui_reputation: TextureProgressBar = $CanvasLayer/Reputation
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var game_lost_sound: AudioStream
@export var fail_sound: AudioStream
@export var purchase_sound: AudioStream

func _ready():
	Globals.reputation = ui_reputation.max_value
	SignalBus.sale_made.connect(_refresh)
	SignalBus.customer_expired.connect(_handle_expire)
	SignalBus.ticket_expired.connect(func(t): _handle_expire())
	SignalBus.inventory_purchased.connect(_handle_purchase)

func _refresh(ticket: Ticket):
	Globals.served_count += 1
	ui_served.text = "SERVED: %d" % Globals.served_count
	ui_money.text = "$%.2f" % Globals.money
	var score := ticket.sandwich_match_score
	if score >= 2:
		_change_reputation(1)
	else:
		_change_reputation((score - 1) * .5)

func _handle_expire():
	audio.stream = fail_sound
	audio.play()
	_change_reputation(-4)

func _handle_purchase(amount: float):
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
