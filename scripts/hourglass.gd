extends TextureRect

@onready var timer: Timer = $FlipTimer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var time_up_noise: AudioStream
@export var day_end_noise: AudioStream
@export var customer_generator: CustomerGenerator
@export var textures: Array[Texture2D]
@export var pivot: Control

var flipping: bool

func _ready():
	SignalBus.new_day.connect(func(_d): _flip())

func _physics_process(_delta: float) -> void:
	if flipping:
		var percent = smoothstep(timer.wait_time, 0.0, timer.time_left)
		pivot.rotation = percent * PI
	elif customer_generator.timer.is_stopped():
		texture = textures[textures.size()-1]
		return
	else:
		pivot.rotation = 0.0
		var index = floori(lerp(0, textures.size()-1, customer_generator.day_time()))
		texture = textures[index]

func _flip():
	flipping = true
	audio.stream = time_up_noise
	audio.play()
	timer.wait_time = 1.0
	timer.start()
	await timer.timeout
	timer.stop()
	audio.stream = day_end_noise
	audio.play()
	flipping = false
