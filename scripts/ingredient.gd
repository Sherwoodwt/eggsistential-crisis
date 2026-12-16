class_name Ingredient
extends Area2D

signal done_cookin(ingredient: Ingredient)

@onready var sprite: Sprite2D = $Sprite2D
@onready var timer: Timer = $Timer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var cook_methods: Array[CookMethod]
@export var id: String
@export var label: String
@export var full_name: String
@export var is_edible: bool
@export var is_sauce: bool
@export var is_stuck: bool # if stuck, can't be moved
@export var base_price: float # amount you sell it for
@export var cost: float # amount you pay for one of it to restock

# container will use this amount to replenish, inventory will use to deduct
@export var refill_amount: int
@export var hover_sprite: Texture2D
@export var placed_sprite: Texture2D
@export var icon_sprite: Texture2D
@export var full_container_sprite: Texture2D
@export var half_container_sprite: Texture2D
@export var last_container_sprite: Texture2D
@export var empty_container_sprite: Texture2D

@export var similar_ingredients: Array[String]

var method: CookMethod
var dropzone: Dropzone
var cooking: bool

func _ready():
	timer.timeout.connect(finish_cookin)
	sprite.texture = placed_sprite

func get_method(cook_method: String) -> CookMethod:
	var i = cook_methods.find_custom(func(c): return c.cooker == cook_method)
	if i < 0:
		return null
	return cook_methods[i]

func cook(cook_method: String) -> void:
	var m := get_method(cook_method)
	if not m:
		timer.stop()
		return
	var same := method == m
	method = m
	if not same:
		timer.wait_time = method.cook_time
		timer.start()
	timer.paused = false
	cooking = true

func stop_cookin():
	timer.paused = true
	cooking = false

func finish_cookin():
	var instance = null
	if method.cooked_ingredient:
		instance = method.cooked_ingredient.instantiate() as Ingredient
		instance.dropzone = dropzone
		add_sibling(instance)
		if self is Bread and instance is Bread:
			(self as Bread).copy_ingredients(instance as Bread)
		if method.cooker == "bread":
			# removed previous from bread list
			var bread := dropzone.ingredient as Bread
			bread.ingredients.remove_at(bread.ingredients.find(self))
	# TODO: hacky, avoids removing the ingredient that is trying to play the sound
	# if play on cook instead, what to do about burnt ingredients different sound and start cooking sound
	dropzone.audio.stream = method.finish_sound
	dropzone.audio.play()
	done_cookin.emit(instance)
	queue_free.call_deferred()

func compare_ingredient(ing: Ingredient) -> int:
	var score = 0
	if ing.id == id or ing.similar_ingredients.find(id) >= 0:
		score += 1 # similar ingredient == 1 match
		if ing.id == id:
			score += 1 # identical ingredient == another match
	if not ing.is_edible:
		score -= 10 # inedible food is bad
	return score
