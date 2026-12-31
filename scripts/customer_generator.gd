class_name CustomerGenerator
extends Node

const RECENT_POOL_SIZE := 4
const MAX_TIME_IN_DAY: float = 120.0

@onready var timer: Timer = $Timer

@export var window: CustomerWindow
@export var tickets: TicketGenerator
@export var cur_time_in_day: float = 120.0
@export var time_in_day_inc: float = 60.0
@export var calmest_time_range: Vector2
@export var busiest_time_range: Vector2
@export var customers: Array[Customer]

# customers available to choose
var pool: Array[Customer]
# store customers removed from pool
var recent: Array[Customer]
# percentage representing how busy it is based on what time of day it is
var business: float
# current day
var day: int = 1

func _ready():
	pool = customers.duplicate()
	timer.wait_time = cur_time_in_day
	timer.start()
	timer.timeout.connect(_handle_end_day)
	make_customer() # first one
	# after end day need to check all these
	SignalBus.customer_expired.connect(func(_c): _check_for_new_day())
	SignalBus.ticket_expired.connect(func(_t): _check_for_new_day())
	SignalBus.sale_made.connect(func(_t): _check_for_new_day())

func _physics_process(_delta: float) -> void:
	var period = day_time() * TAU
	business = 1 - (.5 + .5 * cos(period))

# percentage
func day_time() -> float:
	return (timer.wait_time - timer.time_left) / timer.wait_time

func current_time_range() -> Vector2:
	return calmest_time_range.lerp(busiest_time_range, business)

func make_customer():
	if timer.is_stopped():
		return
	var customer = pool.pop_at(randi_range(0, pool.size()-1))
	recent.append(customer)
	if recent.size() > RECENT_POOL_SIZE:
		pool.append(recent.pop_front())
	SignalBus.new_customer.emit(customer)
	_random_timer()

func _handle_end_day():
	timer.stop()
	window.clear_line()
	_check_for_new_day()

func _check_for_new_day():
	if timer.is_stopped() and not tickets.has_tickets() and window.line.size() == 0:
		day += 1
		cur_time_in_day = min(cur_time_in_day + time_in_day_inc, MAX_TIME_IN_DAY)
		timer.wait_time = cur_time_in_day
		tickets.pause_streak(true)
		SignalBus.new_day.emit(day)
		await get_tree().create_timer(2).timeout
		tickets.pause_streak(false)
		# make first customer of the day
		timer.start()
		make_customer()

func _random_timer():
	var time_range = current_time_range()
	get_tree().create_timer(randf_range(time_range.x, time_range.y)).timeout.connect(make_customer)
	print("min: %f, max: %f" % [time_range.x, time_range.y])
