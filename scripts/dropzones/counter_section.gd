class_name CounterSection
extends Dropzone

@onready var wrapping: Texture2D = preload("res://sprites/wrapped_sandwich.png") as Texture2D
@onready var ingredient_list: Ticket = $IngredientList

func _ready():
	super()
	placed.connect(_on_placed)
	moved.connect(func(_d): _on_moved())
	dropped.connect(_on_dropped)
	SignalBus.ticket_highlighted.connect(_on_highlight)
	SignalBus.ticket_unhighlighted.connect(_on_unhighlight)
	SignalBus.send_ticket.connect(_ticket_sent)

func can_place(ing: Ingredient) -> bool:
	return ing is Bread and ingredient == null

func _on_placed():
	var bread = ingredient as Bread
	bread.sprite.texture = wrapping
	for ing in bread.ingredients:
		ing.visible = ing == bread

func _on_moved():
	ingredient = null

func _on_dropped():
	ingredient.sprite.texture = wrapping

func _on_highlight(ticket: Ticket):
	if ticket.sandwich_match == ingredient:
		highlight.show()

func _on_unhighlight(ticket: Ticket):
	if ticket.sandwich_match == ingredient:
		highlight.hide()

func _ticket_sent(ticket: Ticket):
	if ticket.sandwich_match == ingredient:
		highlight.hide()
		ingredient.sprite.modulate = Color.WEB_GRAY

func _on_mouse_entered():
	super()
	if hover_animation.visible:
		currently_held.hide()
		hover_animation.texture = wrapping
	if ingredient and ingredient is Bread:
		ingredient_list.show()
		var list: Array[IngredientData] = []
		list.assign((ingredient as Bread).get_ingredient_list())
		ingredient_list.set_sandwich(list)

func _on_mouse_exited():
	super()
	ingredient_list.hide()
	ingredient_list.clear_sandwich()
	if currently_held:
		currently_held.hide()
