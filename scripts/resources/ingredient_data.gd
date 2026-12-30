class_name IngredientData
extends Resource

@export var cook_methods: Array[CookMethod]
@export var id: String
@export var label: String
@export var full_name: String
@export var is_edible: bool
@export var is_sauce: bool
@export var is_egg: bool
@export var is_removable: bool # can be removed from a sandwich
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

func get_method(cook_method: String) -> CookMethod:
	var i = cook_methods.find_custom(func(c): return c.cooker == cook_method)
	if i < 0:
		return null
	return cook_methods[i]

func compare_ingredient(ing: IngredientData) -> int:
	var score = 0
	if ing.id == self.id or ing.similar_ingredients.find(self.id) >= 0:
		score += 1 # similar ingredient == 1 match
		if ing.id == self.id:
			score += 1 # identical ingredient == another match
	if not ing.is_edible:
		score -= 10 # inedible food is bad
	return score
