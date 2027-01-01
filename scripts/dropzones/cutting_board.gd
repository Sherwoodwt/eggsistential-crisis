class_name CuttingBoard
extends ToolZone

@onready var _sprite: Sprite2D = $Sprite2D

@export var knife_scene: PackedScene
@export var with_knife_sprite: Texture2D
@export var no_knife_sprite: Texture2D

var container: IngredientContainer
var _knife: Tool
var _original_scale: Vector2

func _ready():
	super()
	moved.connect(_on_moved)

func can_place(_ing: Ingredient) -> bool:
	return false

func place_ingredient(ing: Ingredient):
	SignalBus.put_on_cutting_board.emit()
	if ing != ingredient:
		_original_scale = ing.global_scale
	super(ing)
	ing.sprite.global_scale = 2.5 * _original_scale
	disabled = true
	if _knife and not ing.data.cook_methods.any(func(c): return c.cooker == _knife.id):
		audio.play()
		container.refill()
		SignalBus.ingredient_refilled.emit(container)
		SignalBus.inventory_purchased.emit(container.data.refill_amount)
		SignalBus.take_off_cutting_board.emit()
		ingredient.queue_free()
		_knife.queue_free()
		_sprite.texture = with_knife_sprite

func _on_moved():
	ingredient.sprite.global_scale = _original_scale
	ingredient = null

func _input(event: InputEvent) -> void:
	super(event)
	if ingredient and Input.is_action_just_pressed("click") and entered:
		if _knife:
			_knife.queue_free()
		_knife = knife_scene.instantiate() as Tool
		add_child(_knife)
		_sprite.texture = no_knife_sprite
	elif _knife and Input.is_action_just_released("click"):
		_knife.queue_free()
		_sprite.texture = with_knife_sprite
