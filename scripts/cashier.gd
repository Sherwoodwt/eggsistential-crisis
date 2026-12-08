extends Clickzone

@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var speech_spot: Node2D = $SpeechSpot

@export var counter: Counter
@export var cash_sound: AudioStream
@export var yay_sound: AudioStream
@export var boo_sound: AudioStream
@export var fail_sound: AudioStream

var ticket: Ticket

func _ready():
	super()
	animator.visible = false
	SignalBus.ticket_ready.connect(ticket_ready)

func ticket_ready(ticket: Ticket):
	animator.show()
	self.ticket = ticket

func do_action():
	if animator.visible and ticket:
		animator.hide()
		# TODO: Money transaction here
		ticket.start_totaling()
		var price = await ticket.done_totaling
		var text := ""
		var score := ticket.sandwich_match_score
		var color := Color.GREEN
		var sound: AudioStream = null
		if score == 2:
			text = "Perfect!"
			sound = yay_sound
		elif score == 1:
			text = "Thanks"
			color = Color.YELLOW
			sound = boo_sound
		elif score == 0:
			text = "???"
			color = Color.YELLOW
			sound = boo_sound
		elif score < 0 and score > -5:
			text = "This is all wrong!"
			color = Color.RED
			sound = fail_sound
		elif score <= -5:
			text = "Unbelievable!"
			color = Color.DARK_RED
			sound = fail_sound
			price = 0 # override price to 0
		
		Globals.money += price
		var log = "%s" % text
		audio.stream = sound
		audio.play()
		speech_spot.add_child(GuiLogger.print(log, color))
		await get_tree().create_timer(2).timeout
		SignalBus.sale_made.emit(ticket)
