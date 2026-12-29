class_name Butter
extends Ingredient

@onready var collider: CollisionShape2D = $CollisionShape2D

@export var full_sprite: Texture2D
@export var half_sprite: Texture2D
@export var last_sprite: Texture2D

var container: IngredientContainer

func _ready():
	super()
	container = get_parent() as IngredientContainer

func _physics_process(_delta: float) -> void:
	if not container:
		return
	if visible:
		_set_sprite()
	var areas = get_overlapping_areas().filter(func(a): return a is ButterQuad)
	var shape = (collider.shape as RectangleShape2D)
	var half_size = shape.size / 2.0
	var rect = Rect2(-half_size, shape.size)
	for area: ButterQuad in areas:
		if area.is_buttered:
			continue
		var global_pos = area.global_position
		var pos = collider.to_local(global_pos)
		if rect.has_point(pos):
			area.butter()
			container.amount -= 1
			_set_sprite()
			container.refresh_textures()

func _set_sprite():
	if not container:
		return
	var ratio = float(container.amount) / float(container.capacity)
	if ratio > .5:
		sprite.texture = full_sprite
	else:
		sprite.texture = half_sprite
	if container.amount <= container.last_amount:
		sprite.texture = last_sprite
	if container.amount <= 0:
		container.handle_release()
		SignalBus.ingredient_used.emit(container)
