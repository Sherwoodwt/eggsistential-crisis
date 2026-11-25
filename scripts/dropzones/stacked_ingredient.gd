class_name StackedIngredient
extends Cooker

@export var parent_ingredient: Ingredient

func _ready():
	parent_ingredient.done_cookin.connect(parent_done_cookin)

#override
func can_place(ingredient: Ingredient) -> bool:
	return super(ingredient) and parent_ingredient.is_cooking()

# override, sets the initial connection when cheese is added
func set_ingredient(ingredient: Ingredient):
	super(ingredient)
	_reset_connection(parent_ingredient.dropzone.grabbed, _on_grabbed)
	_reset_connection(parent_ingredient.dropzone.moved, _on_moved)
	_reset_connection(parent_ingredient.dropzone.dropped, _on_dropped)

#override, switch connections from old to new dropzone
func _on_moved(previous: Dropzone):
	previous.grabbed.disconnect(_on_grabbed)
	previous.moved.disconnect(_on_moved)
	previous.dropped.disconnect(_on_dropped)
	parent_ingredient.dropzone.grabbed.connect(_on_grabbed)
	parent_ingredient.dropzone.moved.connect(_on_moved)
	parent_ingredient.dropzone.dropped.connect(_on_dropped)
	if parent_ingredient.dropzone.id == "stove":
		ingredient.cook(id)

#override
func done_cookin(result: Ingredient):
	super(result)
	highlight.hide()
	smoke.hide()
	progress.hide()

func parent_done_cookin(result: Ingredient):
	# See if it has any StackedIngredient child and pass ingredient along
	var children = result.get_children().filter(func(c): return c is StackedIngredient)
	if children.size():
		var new_stack := children[0] as StackedIngredient
		new_stack.ingredient = ingredient
		ingredient.dropzone = new_stack
		ingredient.reparent(new_stack)
