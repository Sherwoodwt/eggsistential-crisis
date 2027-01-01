class_name ButterSquares
extends Node2D

signal butter_removed

const BUTTERED_ID = "buttered_stove"
const BUTTER_TIMEOUT := 10.0

@onready var timer: Timer = $Timer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var butter_sound: AudioStream
@export var evaporate_sound: AudioStream

var quads: Array[ButterQuad]
var fully_buttered: bool

func _ready():
	timer.wait_time = BUTTER_TIMEOUT
	timer.timeout.connect(remove_butter)
	for child in get_children().filter(func(c): return c is ButterQuad):
		quads.append(child as ButterQuad)
	for quad in quads:
		quad.just_buttered.connect(_handle_buttered)

func _handle_buttered():
	timer.start()
	audio.stream = butter_sound
	audio.play()
	if quads.all(func(q): return q.is_buttered):
		fully_buttered = true
		SignalBus.fully_buttered.emit()

func remove_butter():
	if quads.all(func(q): return q.is_buttered):
		audio.stream = evaporate_sound
		audio.play()
	for quad in quads:
		quad.remove_butter()
	fully_buttered = false
	timer.stop()
	butter_removed.emit()

func toggle_disabled(disabled: bool):
	for quad in quads:
		quad.disabled = disabled

# handle ingredient starting to cook
func start_cooking(ing: IngredientData):
	if not fully_buttered:
		for quad in quads:
			quad.remove_butter()
		timer.stop()
		toggle_disabled(true)
	if ing.cook_methods.any(func(m): return m.cooker == BUTTERED_ID):
		timer.paused = true
	else:
		timer.paused = false

# handle ingredient moved off or no longer has cook method for butter
func stop_cooking():
	timer.paused = false
	toggle_disabled(false)
