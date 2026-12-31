class_name PrepZone
extends Dropzone

@onready var ingredient_list: Ticket = $IngredientList
@onready var remove_control: Control = $IngredientList/RemoveControl

var right_click_dragging: bool

func can_place(ing: Ingredient) -> bool:
	if ing is Butter: return false
	if !ingredient:
		return !ing.data.is_sauce
	return ingredient is Bread and ing is not Bread

func set_ingredient(ing: Ingredient):
	if ingredient is Bread:
		(ingredient as Bread).add_ingredient(ing)
	else:
		audio.play()
		ingredient = ing
	ing.dropzone = self

func _on_mouse_entered():
	super()
	if ingredient is Bread and not currently_held:
		var bread = ingredient as Bread
		ingredient_list.show()
		var alpha = 1.0 if bread.ingredients.back().data.is_removable else .5
		remove_control.modulate = Color(Color.WHITE, alpha)
		# have to do it this dumbass way because of how nothing else works
		var list: Array[IngredientData] = []
		list.assign(bread.get_ingredient_list())
		ingredient_list.set_sandwich(list)

func _on_mouse_exited():
	super()
	ingredient_list.hide()
	ingredient_list.clear_sandwich()

func _input(_event: InputEvent) -> void:
	if not right_click_dragging:
		super(_event)
	if Input.is_action_just_pressed("right_click") and entered and has_ingredient() and not dragging:
		var bread = ingredient as Bread
		if not bread:
			return
		var top: Ingredient = bread.ingredients.back()
		if top.data.is_removable:
			print("grabbing %s" % top)
			bread.ingredients.pop_back()
			get_viewport().set_input_as_handled()
			dragging = true
			right_click_dragging = true
			grabbed.emit()
			top.global_position = get_global_mouse_position()
			top.z_index = 10
			top.sprite.texture = top.data.hover_sprite
			SignalBus.ingredient_grabbed.emit(top)
	elif Input.is_action_just_released("right_click") and right_click_dragging:
		right_click_dragging = false
		hover_animation.hide()
		if currently_held:
			currently_held.show()
			currently_held.sprite.texture = currently_held.data.placed_sprite
			currently_held.z_index = 0
		dragging = false
		var dropzones = point_overlap(get_global_mouse_position())
		# TODO: Maybe break this out if dropzones could use it
		var i = dropzones.find_custom(func(d): return d.can_place(currently_held))
		var dropzone = dropzones[i] as Dropzone if i >= 0 else null
		if dropzone:
			dropzone.place_ingredient(currently_held)
			#moved.emit(self)
		else:
			currently_held.global_position = global_position
			currently_held.z_index = 0
			(ingredient as Bread).add_ingredient(currently_held)
			dropped.emit()
			SignalBus.ingredient_dropped.emit()

func _ready():
	super()
	placed.connect(_on_placed)
	moved.connect(func(_d): _on_moved())

# override
func _physics_process(_delta: float) -> void:
	if not right_click_dragging:
		super(_delta)
		return
	if dragging:
		currently_held.global_position = get_global_mouse_position()

func _on_placed():
	if ingredient is Bread:
		for ing in (ingredient as Bread).ingredients:
			ing.visible = true

func _on_moved():
	ingredient = null
