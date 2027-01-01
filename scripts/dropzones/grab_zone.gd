class_name GrabZone
extends Dropzone

@onready var sprite: Sprite2D = $Sprite2D

@export var _item_scene: PackedScene
@export var texture: Texture2D

var _item: Node2D

func _ready():
	super()
	sprite.texture = texture

func can_place(_ing: Ingredient) -> bool:
	return false

func _input(event: InputEvent) -> void:
	super(event)
	if entered and Input.is_action_just_pressed("click"):
		if _item:
			_item.queue_free()
		_item = _item_scene.instantiate()
		add_child(_item)
		sprite.hide()
		SignalBus.grab_spatular.emit()
	elif _item and Input.is_action_just_released("click"):
		_item.queue_free()
		sprite.show()
