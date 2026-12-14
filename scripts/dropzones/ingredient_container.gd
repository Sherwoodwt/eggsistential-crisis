class_name IngredientContainer
extends Dropzone

@onready var sprite: Sprite2D = $Sprite2D

@export var tooltip: TooltipIngredient
@export var capacity: int
@export var amount: int
@export var ingredient_scene: PackedScene
@export var hide_on_grab: bool
@export var custom_tooltip: bool
@export var last_amount: int = 1

var _refill_amount: int
var ingredient_id: String

func can_place(ing: Ingredient) -> bool:
	return false

func _ready():
	super()
	if not ingredient_scene:
		return
	ingredient = ingredient_scene.instantiate() as Ingredient
	ingredient_id = ingredient.id
	_refill_amount = ingredient.refill_amount
	sprite.texture = ingredient.full_container_sprite
	if tooltip:
		tooltip.set_ingredient(ingredient)
	
	ingredient.visible = false
	grabbed.connect(pickup_ingredient)
	moved.connect(func(d): on_moved())
	dropped.connect(on_dropped)
	add_child(ingredient)

func pickup_ingredient():
	ingredient.visible = true
	if hide_on_grab:
		sprite.hide()
	refresh_textures()

func on_moved():
	amount = max(amount - 1, 0)
	_refresh()
	if hide_on_grab:
		sprite.show()

func on_dropped():
	ingredient.visible = false
	if hide_on_grab:
		sprite.show()
	refresh_textures()

func refill():
	amount = min(amount + _refill_amount, capacity)
	_refresh()

func _refresh():
	SignalBus.ingredient_used.emit(self)
	ingredient = ingredient_scene.instantiate() as Ingredient
	add_child(ingredient)
	ingredient.visible = false
	highlight.visible = false
	refresh_textures()

func refresh_textures():
	disabled = amount <= 0
	var ratio = float(amount) / float(capacity)
	if ratio > .5:
		sprite.texture = ingredient.full_container_sprite
	else:
		sprite.texture = ingredient.half_container_sprite
	if amount <= last_amount:
		sprite.texture = ingredient.last_container_sprite
	if amount <= 0:
		sprite.texture = ingredient.empty_container_sprite
