class_name CustomerGenerator
extends Node

const RECENT_POOL_SIZE := 4

@onready var timer: Timer = $Timer

@export var day_manager: DayManager
@export var calmest_time_range: Vector2
@export var busiest_time_range: Vector2
@export var customers: Array[Customer]

# customers available to choose
var pool: Array[Customer]
# store customers removed from pool
var recent: Array[Customer]

func _ready():
	pool = customers.duplicate()
	timer.timeout.connect(make_customer)
	make_customer() # first one
	_random_timer()

func make_customer():
	var customer = pool.pop_at(randi_range(0, pool.size()-1))
	recent.append(customer)
	if recent.size() > RECENT_POOL_SIZE:
		pool.append(recent.pop_front())
	SignalBus.new_customer.emit(customer)
	_random_timer()

func _random_timer():
	var time_range = calmest_time_range.lerp(busiest_time_range, day_manager.business)
	timer.wait_time = randf_range(time_range.x, time_range.y)
	print("min: %f, max: %f" % [time_range.x, time_range.y])
	timer.start()
