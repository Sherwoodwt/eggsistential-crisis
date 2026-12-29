class_name DayManager
extends Node

const TIME_IN_DAY: float = 300.0

@onready var timer: Timer = $Timer

# percentage
var business: float

func _ready():
	timer.wait_time = TIME_IN_DAY
	timer.start()

func _physics_process(_delta: float) -> void:
	var period = (timer.time_left / timer.wait_time) * TAU
	business = 1 - (.5 + .5 * cos(period))
