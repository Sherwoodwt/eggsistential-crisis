class_name Cheese
extends Ingredient

@onready var progress: TextureProgressBar = $TextureProgressBar

func cook(cook_method: String):
	super(cook_method)
	if cook_method == "bread":
		progress.show()
		progress.max_value = timer.wait_time

func stop_cookin():
	super()
	progress.hide()

func finish_cookin():
	super()
	progress.hide()

func _process(_delta: float) -> void:
	if progress.visible:
		progress.value = timer.wait_time - timer.time_left
