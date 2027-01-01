class_name InstructionChain
extends Node

signal complete(id: String)

@export var id: String
@export var instructions: Array[Instruction]

var _current_instruction: int
var override: Zone

func _next_step():
	instructions[_current_instruction].complete.disconnect(_next_step)
	_current_instruction += 1
	if _current_instruction < instructions.size():
		_start_instruction()
	else:
		for ins in instructions:
			ins.queue_free()
		complete.emit(id)

func _start_instruction():
	instructions[_current_instruction].complete.connect(_next_step)
	instructions[_current_instruction].start(override)
