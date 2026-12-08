class_name SpatulaZone
extends Dropzone

@onready var sprite: Sprite2D = $Sprite2D

@export var _spatula_scene: PackedScene

var _spatula: Tool

func can_place(ingredient: Ingredient) -> bool:
	return false

func _input(event: InputEvent) -> void:
	super(event)
	if entered and Input.is_action_just_pressed("click"):
		if _spatula:
			_spatula.queue_free()
		_spatula = _spatula_scene.instantiate() as Tool
		add_child(_spatula)
		sprite.hide()
	elif _spatula and Input.is_action_just_released("click"):
		_spatula.queue_free()
		sprite.show()
