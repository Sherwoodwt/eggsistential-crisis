class_name Cooker
extends ToolZone

# Assumes parent is an Ingredient

@onready var smoke: GPUParticles2D = $GPUParticles2D
@onready var progress: TextureProgressBar = $TextureProgressBar

@export var cook_sound: AudioStream
@export var stack_sound: AudioStream

func can_place(ing: Ingredient) -> bool:
	var index = ing.cook_methods.find_custom(func(m): return m.cooker == id)
	if not ingredient and index >= 0:
		return true
	return ingredient is Bread and ing is not Bread

func _on_ingredient_grabbed(ing: Ingredient):
	super(ing)
	var method = ing.get_method(self.id)
	if ingredient is Bread:
		method = ing.get_method("bread") # TODO: Scream
	if not method or method.alternative:
		dull.show()
  
func _ready():
	super()
	grabbed.connect(_on_grabbed)
	moved.connect(_on_moved)
	dropped.connect(_on_dropped)

func _on_dropped():
	smoke.emitting = true
	progress.visible = true
	ingredient.cook(self.id)

func _on_grabbed():
	ingredient.stop_cookin()
	highlight.visible = false
	progress.visible = false
	smoke.emitting = false

func _on_moved(previous: Dropzone):
	_reset_connection(ingredient.done_cookin)
	ingredient = null

func _process(delta: float) -> void:
	if ingredient and !ingredient.timer.paused:
		progress.visible = true
		progress.value = ingredient.timer.wait_time - ingredient.timer.time_left

func done_cookin(result: Ingredient):
	ingredient = result
	progress.hide()
	highlight.visible = ingredient.is_edible
	ingredient.done_cookin.connect(done_cookin)
	ingredient.cook(self.id)
	progress.max_value = ingredient.timer.wait_time

func set_ingredient(ing: Ingredient):
	if not ingredient: # only do it when placed, not when cooked into a new thing
		audio.stream = cook_sound
	ing.dropzone = self
	smoke.emitting = true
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
		ingredient.cook(self.id)
		progress.max_value = ingredient.timer.wait_time

func _reset_connection(target_signal: Signal) -> void:
	for connection in target_signal.get_connections():
		var caller := (connection["callable"] as Callable).get_object() 
		if caller is Cooker and caller == self:
			target_signal.disconnect(connection["callable"])
