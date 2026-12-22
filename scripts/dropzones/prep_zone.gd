class_name PrepZone
extends Dropzone

@onready var ingredient_list: Ticket = $IngredientList

func can_place(ing: Ingredient) -> bool:
	if ing is Butter: return false
	if !ingredient:
		return !ing.data.is_sauce
	return ingredient is Bread and ing is not Bread

func set_ingredient(ingredient: Ingredient):
	if self.ingredient is Bread:
		(self.ingredient as Bread).add_ingredient(ingredient)
	else:
		audio.play()
		self.ingredient = ingredient
	ingredient.dropzone = self

func _on_mouse_entered():
	super()
	if ingredient is Bread and not currently_held:
		ingredient_list.show()
		# have to do it this dumbass way because of how nothing else works
		var list: Array[IngredientData] = []
		list.assign((ingredient as Bread).get_ingredient_list())
		ingredient_list.set_sandwich(list)

func _on_mouse_exited():
	super()
	ingredient_list.hide()
	ingredient_list.clear_sandwich()

func _ready():
	super()
	placed.connect(_on_placed)
	moved.connect(func(d): _on_moved())

func _on_placed():
	if self.ingredient is Bread:
		for ing in (self.ingredient as Bread).ingredients:
			ing.visible = true

func _on_moved():
	self.ingredient = null
