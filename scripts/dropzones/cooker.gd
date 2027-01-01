class_name Cooker
extends ToolZone

@onready var smoke: GPUParticles2D = $GPUParticles2D
@onready var progress: TextureProgressBar = $TextureProgressBar
@onready var butter_squares: ButterSquares = $ButterSquares

@export var cook_sound: AudioStream
@export var stack_sound: AudioStream

var _tooltip: TooltipIngredientComplex

func can_place(ing: Ingredient) -> bool:
	var index = ing.data.cook_methods.find_custom(func(m): return m.cooker == _get_cook_method())
	if not ingredient and index >= 0:
		return true
	if ing is Butter:
		return false 
	return ingredient is Bread and ing is not Bread

func _on_ingredient_grabbed(ing: Ingredient):
	super(ing)
	var method = ing.data.get_method(_get_cook_method())
	if ingredient is Bread:
		method = ing.data.get_method("bread") # TODO: Scream
	if ing is Butter:
		dull.hide()
	elif not method or method.alternative:
		dull.show()
  
func _ready():
	super()
	grabbed.connect(_on_grabbed)
	moved.connect(func(_p): _on_moved())
	dropped.connect(_on_dropped)
	butter_squares.butter_removed.connect(func(): if ingredient: set_ingredient(ingredient))
	_tooltip = find_child("TooltipIngredientComplex") as TooltipIngredientComplex

func _on_dropped():
	smoke.emitting = true
	progress.visible = true
	ingredient.cook(_get_cook_method())
	butter_squares.start_cooking(ingredient.data)

func _on_grabbed():
	ingredient.stop_cookin()
	butter_squares.stop_cooking()
	highlight.visible = false
	progress.visible = false
	smoke.emitting = false

func _on_moved():
	_reset_connection(ingredient.done_cookin)
	ingredient = null
	butter_squares.remove_butter()
	if _tooltip:
		_tooltip.hide()

func _process(_delta: float) -> void:
	if ingredient and ingredient.cooking:
		progress.visible = true
		progress.value = ingredient.timer.wait_time - ingredient.timer.time_left

func _get_cook_method():
	if butter_squares.fully_buttered:
		return ButterSquares.BUTTERED_ID
	return id

func done_cookin(result: Ingredient):
	if not result:
		ingredient = null
		grabbable = true
		progress.hide()
		highlight.hide()
		smoke.emitting = false
		butter_squares.stop_cooking()
		return
	grabbable = not ingredient.data.is_stuck
	progress.hide()
	#highlight.visible = ingredient.data.is_edible
	ingredient.cook(_get_cook_method())
	butter_squares.start_cooking(ingredient.data)
	progress.max_value = ingredient.timer.wait_time

func set_ingredient(ing: Ingredient):
	# if setting the same ingredient, don't do nothing
	if ingredient == ing:
		return
	if not ingredient: # only do it when placed, not when cooked into a new thing
		audio.stream = cook_sound
	ing.dropzone = self
	smoke.emitting = true
	if _tooltip:
		_tooltip.set_ingredient(ing.data)
		_tooltip.show()
	if ingredient is Bread:
		(ingredient as Bread).add_ingredient(ing)
	else:
		audio.play()
		if ing is Bread:
			for i in (ing as Bread).ingredients:
				i.dropzone = self
		ingredient = ing
		if not ingredient.done_cookin.get_connections().any(func(c): return c.callable == done_cookin):
			ingredient.done_cookin.connect(done_cookin)
		ingredient.cook(_get_cook_method())
		butter_squares.start_cooking(ingredient.data)
		progress.max_value = ingredient.timer.wait_time

func _reset_connection(target_signal: Signal) -> void:
	for connection in target_signal.get_connections():
		var caller := (connection["callable"] as Callable).get_object() 
		if caller is Cooker and caller == self:
			target_signal.disconnect(connection["callable"])
