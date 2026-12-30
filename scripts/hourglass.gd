extends TextureRect

@onready var timer: Timer = $FlipTimer

@export var customer_generator: CustomerGenerator
@export var textures: Array[Texture2D]
@export var pivot: Control

var flipping: bool

func _ready():
	SignalBus.new_day.connect(func(_d): _flip())

func _physics_process(delta: float) -> void:
	if customer_generator.timer.is_stopped():
		return
	if flipping:
		var percent = smoothstep(timer.wait_time, 0.0, timer.time_left)
		pivot.rotation = percent * PI
	else:
		pivot.rotation = 0.0
		var index = floori(lerp(0, textures.size()-1, customer_generator.day_time()))
		texture = textures[index]
		

func _flip():
	flipping = true
	timer.wait_time = 1.0
	timer.start()
	await timer.timeout
	timer.stop()
	flipping = false
