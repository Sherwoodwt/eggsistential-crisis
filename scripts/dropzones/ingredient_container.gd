class_name IngredientContainer
extends Dropzone

@onready var sprite: Sprite2D = $Sprite2D

@export var ingredient_scene: PackedScene
@export var data: IngredientData
@export var tooltip: TooltipIngredient
@export var amount: int
@export var capacity: int
@export var hide_on_grab: bool
@export var custom_tooltip: bool
@export var last_amount: int = 1

func can_place(_ing: Ingredient) -> bool:
	return false

# override
func has_ingredient() -> bool:
	return amount > 0

func _ready():
	super()
	if tooltip:
		tooltip.set_ingredient(data)
	grabbed.connect(pickup_ingredient)
	moved.connect(func(_d): on_moved())
	dropped.connect(on_dropped)
	refresh_textures()

func pickup_ingredient():
	ingredient = ingredient_scene.instantiate() as Ingredient
	ingredient.data = data
	add_child(ingredient)
	if hide_on_grab:
		sprite.hide()
	refresh_textures()

func on_moved():
	amount = max(amount - 1, 0)
	ingredient = null # don't queue free, it has flown the nest
	highlight.hide()
	refresh_textures()
	SignalBus.ingredient_used.emit(self)
	if hide_on_grab:
		sprite.show()

func on_dropped():
	ingredient.queue_free()
	if hide_on_grab:
		sprite.show()
	refresh_textures()

func refill():
	amount = min(amount + data.refill_amount, capacity)
	refresh_textures()

func refresh_textures():
	disabled = amount <= 0
	var ratio = float(amount) / float(capacity)
	if ratio > .5:
		sprite.texture = data.full_container_sprite
	else:
		sprite.texture = data.half_container_sprite
	if amount <= last_amount:
		sprite.texture = data.last_container_sprite
	if amount <= 0:
		sprite.texture = data.empty_container_sprite
