class_name CuttingBoard
extends ToolZone

@onready var _sprite: Sprite2D = $Sprite2D

@export var knife_scene: PackedScene
@export var with_knife_sprite: Texture2D
@export var no_knife_sprite: Texture2D

var container: IngredientContainer
var _knife: Tool

func can_place(ingredient: Ingredient) -> bool:
	return false

func place_ingredient(ingredient: Ingredient):
	super(ingredient)
	disabled = true
	if _knife and not ingredient.cook_methods.any(func(c): return c.cooker == _knife.id):
		audio.play()
		container.refill()
		ingredient.queue_free()
		_knife.queue_free()
		_sprite.texture = with_knife_sprite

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
