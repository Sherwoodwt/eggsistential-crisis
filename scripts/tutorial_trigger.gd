class_name TutorialTrigger
extends Node

@export var trigger_signal: String
@export var result_args: Array[String] # OR compared
@export var instruction_id: String

func _ready():
	SignalBus.connect(trigger_signal, trigger)

func trigger(...args):
	if result_args.size() > 0:
		var matched := false
		for arg in args:
			if result_args.any(func(a): return a == arg):
				matched = true
		if not matched:
			return
		#if args.size() != result_args.size():
			#return
		#for arg in result_args:
			#if not args.any(func(a): return a == arg):
				#return
	SignalBus.trigger_tutorial_step.emit(instruction_id)
