class_name Cooker
extends Dropzone

# Assumes parent is an Ingredient

@onready var smoke: GPUParticles2D = $GPUParticles2D
@onready var progress: TextureProgressBar = $TextureProgressBar

@export var cook_sound: AudioStream
@export var stack_sound: AudioStream

func can_place(ing: Ingredient) -> bool:
	var index = ing.cook_methods.find_custom(func(m): return m.cooker == id)
	return !ingredient and index >= 0
  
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
	ingredient = null

func _process(delta: float) -> void:
	if ingredient and !ingredient.timer.paused:
		progress.visible = true
		progress.value = ingredient.timer.wait_time - ingredient.timer.time_left

func done_cookin(result: Ingredient):
	set_ingredient(result)
	progress.hide()
	highlight.visible = result.is_edible

func set_ingredient(ing: Ingredient):
	if not ingredient: # only do it when placed, not when cooked into a new thing
		audio.stream = cook_sound
		audio.play()
	ingredient = ing
	ingredient.dropzone = self
	_reset_connection(ingredient.done_cookin, done_cookin)
	ingredient.cook(self.id)
	progress.max_value = ingredient.timer.wait_time
	smoke.emitting = true

func _reset_connection(target_signal: Signal, callable: Callable) -> void:
	for connection in target_signal.get_connections():
		var caller := (connection["callable"] as Callable).get_object() 
		if caller is Cooker and caller.id == self.id:
			target_signal.disconnect(connection["callable"])
	target_signal.connect(callable)
