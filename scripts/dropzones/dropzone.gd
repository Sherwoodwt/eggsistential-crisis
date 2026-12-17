class_name Dropzone
extends Area2D

signal grabbed # item picked up off of this zone
signal dropped # item that was grabbed was let go and not moved
signal placed # item moved to this zone
signal moved(previous: Dropzone) # item moved away from this zone, includes reference to self

@onready var highlight: AnimatedSprite2D = $Highlight
@onready var hover_animation: Sprite2D = $HoverAnimation
@onready var dull: Node2D = $Dull
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var id: String
@export var grabbable: bool = true # if not, can place but not pick up (used for dropzones on ingredients)

var disabled: bool
var dragging: bool # dropzone's ingredient being moved
var entered: bool # cursor overlapping area
var ingredient: Ingredient

var currently_held: Ingredient

func _ready():
	SignalBus.ingredient_grabbed.connect(_on_ingredient_grabbed)
	SignalBus.ingredient_dropped.connect(_on_ingredient_dropped)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_ingredient_grabbed(ing: Ingredient):
	currently_held = ing
	if not can_place(ing):
		dull.show()

func _on_ingredient_dropped():
	currently_held = null
	hover_animation.hide()
	dull.hide()

func _on_mouse_entered():
	entered = true
	if currently_held != null and can_place(currently_held):
		currently_held.hide()
		hover_animation.texture = currently_held.data.placed_sprite
		hover_animation.show()

func _on_mouse_exited():
	entered = false
	if currently_held:
		currently_held.show()
		hover_animation.hide()

func can_place(ingredient: Ingredient) -> bool:
	return true

func has_ingredient() -> bool:
	return ingredient != null

func set_ingredient(ingredient: Ingredient):
	self.ingredient = ingredient
	ingredient.dropzone = self
	#audio.play()

# Determines if the point overlaps with a dropzone, used for placing
func point_overlap(point: Vector2) -> Array[Dropzone]:
	var query = PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = collision_layer
	var results: Array[Dictionary] = get_world_2d().direct_space_state.intersect_point(query)
	return results \
		.filter(func(r): return r["collider"] is Dropzone) \
		.map(func(r): return r["collider"] as Dropzone)

func _physics_process(delta: float) -> void:
	if dragging:
		ingredient.global_position = get_global_mouse_position()

func _input(event: InputEvent) -> void:
	if disabled: return
	if Input.is_action_just_pressed("click") and entered and grabbable and not dragging and has_ingredient():
		get_viewport().set_input_as_handled()
		dragging = true
		grabbed.emit()
		ingredient.global_position = get_global_mouse_position()
		#if ingredient is Bread:
			#ingredient.sprite.move_to_front()
		ingredient.z_index = 10
		ingredient.sprite.texture = ingredient.data.hover_sprite
		SignalBus.ingredient_grabbed.emit(ingredient)
	elif Input.is_action_just_released("click") and dragging:
		handle_release()
	# obsolete deselect logic
	#elif is_deselect and dragging:
		#dragging = false
		#ingredient.global_position = global_position
		#ingredient.sprite = 0
		#dropped.emit()

func handle_release():
	hover_animation.hide()
	if currently_held:
		currently_held.show()
	ingredient.sprite.texture = ingredient.data.placed_sprite
	ingredient.z_index = 0
	dragging = false
	var dropzones = point_overlap(get_global_mouse_position())
	# TODO: Maybe break this out if dropzones could use it
	var i = dropzones.find_custom(func(d): return d.can_place(ingredient))
	var dropzone = dropzones[i] as Dropzone if i >= 0 else null
	if dropzone:
		dropzone.place_ingredient(ingredient)
		moved.emit(self)
	else:
		ingredient.global_position = global_position
		ingredient.z_index = 0
		dropped.emit()
		SignalBus.ingredient_dropped.emit()

func place_ingredient(ingredient: Ingredient):
	if not ingredient: return
	ingredient.reparent(self)
	#ingredient.scale = self.scale
	ingredient.global_position = self.global_position
	self.set_ingredient(ingredient)
	self.placed.emit()
	SignalBus.ingredient_dropped.emit()
