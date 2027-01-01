class_name Instruction
extends Node

signal complete

@export var id: String
@export var target: Zone

var _started: bool
var _completed: bool

func _ready():
	SignalBus.trigger_tutorial_step.connect(_check)

func start(dynamic_target: Zone = null):
	_started = true
	if dynamic_target and not target:
		target = dynamic_target
	target.highlight.show()

func _check(triggered_id: String):
	if not _started or _completed:
		return
	if triggered_id == id:
		target.highlight.hide()
		complete.emit()
		_completed = true
