class_name Bread
extends Ingredient

const VARIANCE := 5.0

@onready var ingredient_spot: Node2D = $ingredient_spot
@onready var place_sound: AudioStream = preload("res://sounds/place.wav")

@export var requires_top: bool # require another seperate slice to complete sando or no
@export var ingredients: Array[Ingredient]

const MAX_DIFFERENCE_TO_MATCH := 3

var closed: bool

func _ready():
	super()
	ingredients.push_front(self)

func get_ingredient_list() -> Array[IngredientData]:
	return ingredients.map(func(i): return i.data)

func cook(cook_method: String):
	super(cook_method)
	for ing in ingredients:
		var i = ing.data.cook_methods.find_custom(func(c): return c.cooker == "bread")
		if i >= 0:
			ing.cook("bread")
			ing.done_cookin.connect(func(r): add_ingredient(r))

func stop_cookin():
	super()
	for ing in ingredients:
		var i = ing.data.cook_methods.find_custom(func(c): return c.cooker == "bread")
		if i >= 0:
			ing.stop_cookin()

# returns count representing differences between breads ingredients
func compare_differences(other: Array[IngredientData]) -> int:
	var differences = 0
	var other_copy := other.duplicate(true)
	for ingredient in ingredients:
		var matches = 0
		for ing: IngredientData in other_copy:
			var score = ingredient.data.compare_ingredient(ing)
			if score > 0:
				other_copy.remove_at(other_copy.find(ing))
			matches += score
		differences += 2 - matches # matches of 2 == 0 diffs
	for ingredient in other_copy:
		differences += 2 # extra unwanted ingredient same penalty as missing ingredient
	return differences

func toggle_prepping(prepping: bool):
	for ing in ingredients:
		if ing != self:
			ing.position = ingredient_spot.position if prepping else Vector2.ZERO

func add_ingredient(ingredient: Ingredient, no_variance: bool = false):
	if ingredient is Butter:
		return
	if ingredients.find(ingredient) < 0:
		ingredients.push_back(ingredient)
	ingredient.reparent(ingredient_spot)
	var random_variance := Vector2.ZERO
	if not no_variance:
		random_variance = Vector2(randf_range(-VARIANCE, VARIANCE), randf_range(-VARIANCE, VARIANCE))
	ingredient.global_position = ingredient_spot.global_position + random_variance
	ingredient.z_index = 1
	if cooking and ingredient.data.cook_methods.find_custom(func(c): return c.cooker == "bread") >= 0:
		ingredient.cook("bread")
		ingredient.done_cookin.connect(func(i): add_ingredient(i, true))
	audio.stream = place_sound
	audio.play()

# copies ingredients from self to to
func copy_ingredients(to: Bread) -> void:
	to.ingredients = self.ingredients
	to.ingredients[0] = to # reset this back
	for child in self.ingredient_spot.get_children():
		child.reparent(to.ingredient_spot)

func _on_placed():
	if self.ingredient is Bread:
		var bread = self.ingredient as Bread
		for ing in bread.ingredients:
			ing.visible = ing == bread
			ing.position = bread.ingredient_spot.position
