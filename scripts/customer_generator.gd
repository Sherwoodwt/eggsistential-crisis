class_name CustomerGenerator
extends Node

const RECENT_POOL_SIZE := 4

@onready var timer: Timer = $Timer

@export var min_time: float
@export var max_time: float
@export var customer_scene: PackedScene
@export var customer_sprites: Array[Texture2D]

# customers available to choose
var pool: Array[Texture2D]
# store customers removed from pool
var recent: Array[Texture2D]

func _ready():
	pool = customer_sprites.duplicate()
	SignalBus.sale_made.connect(func(t): _adjust_times())
	timer.timeout.connect(make_customer)
	make_customer() # first one
	_random_timer()

func make_customer():
	var customer = customer_scene.instantiate() as Customer
	var texture = pool.pop_at(randi_range(0, pool.size()-1))
	recent.append(texture)
	if recent.size() > RECENT_POOL_SIZE:
		pool.append(recent.pop_front())
	customer.texture = texture
	SignalBus.new_customer.emit(customer)

func _random_timer():
	timer.wait_time = randf_range(min_time, max_time)
	timer.start()

func _adjust_times():
	if Globals.served_count == 5: # level up one time
		min_time = 8.0
		max_time = 14.0
