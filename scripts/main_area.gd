extends Node

@onready var money_bump: Bump = $UI/Bump
@onready var served_bump: Bump = $UI/Bump2
@onready var hourglass_bump: Bump = $UI/Bump4
@onready var ui_served: Label = $UI/Bump2/Served
@onready var ui_money: Label = $UI/Bump/Money
@onready var ui_reputation: TextureProgressBar = $UI/Reputation
@onready var ui_days: Label = $UI/Bump3/Label
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var ui_score_debug: Label = $UI/DEBUG/Score_DEBUG
@onready var day_length: Label = $UI/DEBUG/day_length
@onready var business: Label = $UI/DEBUG/business
@onready var ui_range: Label = $UI/DEBUG/range

@export var game_lost_sound: AudioStream
@export var fail_sound: AudioStream
@export var purchase_sound: AudioStream
@export var customer_generator: CustomerGenerator

func _ready():
	SignalBus.toggle_tooltip_setting.emit.call_deferred(Globals.tooltips_enabled)
	Globals.reputation = ui_reputation.max_value
	SignalBus.sale_made.connect(_handle_sale)
	SignalBus.customer_expired.connect(func(_c): _handle_expire())
	SignalBus.ticket_expired.connect(func(_t): _handle_expire())
	SignalBus.inventory_purchased.connect(func(_a): _handle_purchase())
	SignalBus.new_day.connect(func(_d): _handle_new_day())
	_refresh()

func _refresh():
	ui_served.text = "SERVED: %d" % Globals.served_count
	ui_money.text = "$%.2f" % Globals.money
	ui_days.text = "DAYS: %d" % customer_generator.day
	day_length.text = "day length: %f" % customer_generator.cur_time_in_day
	business.text = "business: %f" % customer_generator.business
	var r = customer_generator.current_time_range()
	ui_range.text = "range: [%f, %f]" % [r.x, r.y]
	

func _handle_sale(ticket: Ticket):
	Globals.served_count += 1
	var score := ticket.sandwich_match_score
	if score >= 2:
		_change_reputation(1)
	else:
		_change_reputation(floor((score - 1) * .5))
	_refresh()

func _handle_expire():
	audio.stream = fail_sound
	audio.play()
	_change_reputation(-4)
	_refresh()

func _handle_purchase():
	audio.stream = purchase_sound
	audio.play()
	money_bump.trigger_bump()
	ui_money.text = "$%.2f" % Globals.money
	_refresh()

func _handle_new_day():
	await get_tree().create_timer(1).timeout
	hourglass_bump.trigger_bump()
	_refresh()

func _change_reputation(amount: int):
	Globals.reputation += amount
	ui_reputation.value = Globals.reputation
	if ui_reputation.value <= 0:
		audio.stream = game_lost_sound
		audio.play()
		await get_tree().create_timer(1).timeout
		SignalBus.lose.emit()
