class_name IngredientContainer
extends Dropzone

@onready var sprite: Sprite2D = $Sprite2D

@export var capacity: int
@export var amount: int
@export var refill_amount: int
@export var ingredient_scene: PackedScene

var ingredient_id: String

func can_place(ing: Ingredient) -> bool:
	return false

func _ready():
	super()
	if not ingredient_scene:
		return
	ingredient = ingredient_scene.instantiate() as Ingredient
	ingredient_id = ingredient.id
	Globals.inventory.item_stock[ingredient_id].amount = refill_amount * 4 # TODO: idfk
	sprite.texture = ingredient.full_container_sprite
	
	ingredient.visible = false
	grabbed.connect(pickup_ingredient)
	moved.connect(func(d): on_moved())
	dropped.connect(on_dropped)
	add_child(ingredient)

func pickup_ingredient():
	ingredient.visible = true
	highlight.visible = true

func on_moved():
	amount = max(amount - 1, 0)
	_refresh()

func on_dropped():
	ingredient.visible = false
	highlight.visible = false

func refill():
	amount = min(amount + refill_amount, capacity)
	Globals.inventory.item_stock[ingredient.id].amount -= refill_amount
	_refresh()

func _refresh():
	SignalBus.ingredient_used.emit(self)
	ingredient = ingredient_scene.instantiate() as Ingredient
	add_child(ingredient)
	ingredient.visible = false
	highlight.visible = false
	disabled = amount <= 0
	var ratio = float(amount) / float(capacity)
	if ratio > .5:
		sprite.texture = ingredient.full_container_sprite
	else:
		sprite.texture = ingredient.half_container_sprite
	if amount == 1:
		sprite.texture = ingredient.last_container_sprite
	if amount == 0:
		sprite.texture = ingredient.empty_container_sprite
