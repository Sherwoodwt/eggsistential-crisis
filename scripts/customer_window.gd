class_name CustomerWindow
extends Clickzone

const LINE_MOVED_AMOUNT := 10.0

@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var timer: Timer = $Timer
@onready var speech_spot: Node2D = $SpeechSpot
@onready var sprite: Sprite2D = $Sprite2D
@onready var highlight: AnimatedSprite2D = $Highlight
@onready var ui_linecount = $LineCount
@onready var ui_line_pressure: TextureProgressBar = $TextureProgressBar

@export var ticket_generator: TicketGenerator
@export var wait_time: float

var line: Array[Customer]

func _ready():
	super()
	timer.wait_time = wait_time
	timer.timeout.connect(_abandon_line)
	ui_line_pressure.max_value = timer.wait_time
	SignalBus.new_customer.connect(_add_to_line)
	SignalBus.sale_made.connect(func(_t): _refresh())

func do_action():
	if line.size() and ticket_generator.has_room() and not timer.paused:
		timer.paused = true
		speech_spot.add_child(GuiLogger.print(line[0].text_options.pick_random()))
		audio.stream = line[0].order_sound
		audio.play()
		highlight.hide()
		ticket_generator.take_order(line[0])
		line.remove_at(0)
		await get_tree().create_timer(2).timeout
		timer.paused = false
		if line.size():
			timer.start(timer.time_left + LINE_MOVED_AMOUNT)
		else:
			timer.stop()
		_refresh()

func _process(_delta: float) -> void:
	if timer.time_left > 0:
		ui_line_pressure.show()
		ui_line_pressure.value = timer.time_left
	else:
		ui_line_pressure.hide()

func _add_to_line(customer: Customer):
	if timer.time_left == 0:
		timer.start()
	line.append(customer)
	_refresh()

func _refresh():
	ui_linecount.text = "IN LINE: %d" % line.size()
	if line.size() >= 1:
		sprite.texture = line[0].texture
		highlight.visible = ticket_generator.has_room()
	else:
		sprite.texture = null

func _abandon_line():
	if line.size():
		var cust: Customer = line[0]
		line.remove_at(0)
		speech_spot.add_child(GuiLogger.print("$%@&!", Color.RED))
		timer.wait_time = wait_time
		SignalBus.customer_expired.emit(cust)
		if line.size() == 0:
			timer.stop()
	_refresh()

func clear_line():
	if line.size():
		var front = line[0]
		line.clear()
		line.append(front)
