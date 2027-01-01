class_name Ingredient
extends Area2D

# TODO: Remove once i figure it out
const MULTIPLER = 2.0

signal done_cookin(ingredient: Ingredient)

@onready var sprite: Sprite2D = $Sprite2D
@onready var timer: Timer = $Timer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var data: IngredientData

var method: CookMethod
var dropzone: Dropzone
var cooking: bool

func _ready():
	timer.timeout.connect(finish_cookin)
	sprite.texture = data.placed_sprite

func cook(cook_method: String) -> void:
	var m := data.get_method(cook_method)
	if not m:
		return
	var same := method and method.cooker == m.cooker
	method = m
	if not same:
		timer.wait_time = method.cook_time * MULTIPLER
		timer.start()
	timer.paused = false
	cooking = true

func stop_cookin():
	timer.paused = true
	cooking = false
	SignalBus.stopped_cookin.emit(method.cooker)

func finish_cookin():
	timer.stop()
	cooking = false
	data = method.result
	audio.stream = method.finish_sound
	method = null
	audio.play()
	if data:
		sprite.texture = data.placed_sprite
		done_cookin.emit(self)
		SignalBus.done_cookin.emit(self)
		SignalBus.done_cookin_id.emit(data.id)
	else:
		sprite.texture = null
		done_cookin.emit(null)
		SignalBus.done_cookin.emit(null)
		SignalBus.done_cookin_id.emit("")
		queue_free()
