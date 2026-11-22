extends Node

@onready var ui_served: Label = $CanvasLayer/Served
@onready var ui_money: Label = $CanvasLayer/Money
@onready var ui_score_debug: Label = $CanvasLayer/Score_DEBUG
@onready var ui_reputation: TextureProgressBar = $CanvasLayer/Reputation
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var game_lost_sound: AudioStream

var sale_count := 0

func _ready():
	Globals.reputation = ui_reputation.max_value
	SignalBus.sale_made.connect(_refresh)
	SignalBus.customer_expired.connect(_handle_expire)
	SignalBus.ticket_expired.connect(func(t): _handle_expire())

func _refresh(ticket: Ticket):
	sale_count += 1
	ui_served.text = "SERVED: %d" % sale_count
	ui_money.text = "$%.2f" % Globals.money
	var score := ticket.sandwich_match_score
	_change_reputation(score - 1)

func _handle_expire():
	audio.play()
	_change_reputation(-2)

func _change_reputation(amount: int):
	Globals.reputation += amount
	ui_reputation.value = Globals.reputation
	if ui_reputation.value <= 0:
		audio.stream = game_lost_sound
		audio.play()
		await get_tree().create_timer(1).timeout
		SignalBus.lose.emit()
