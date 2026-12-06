class_name Totaling
extends Control

signal done

@onready var total_text: Bump = $PanelContainer/Total
@onready var total_panel: PanelContainer = $PanelContainer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var good_sound: AudioStream
@export var neutral_sound: AudioStream
@export var bad_sound: AudioStream

var ticket: Ticket

# runs through animation and dies, sending signal to say its done
func _ready():
	var goal = ticket.sandwich
	var attempt = ticket.sandwich_match
	var items = ticket.items.get_children() as Array[TicketItem]
	var ing_copy = attempt.ingredients.duplicate() as Array[Ingredient]
	var total = 0
	for g in goal.ingredients:
		if g.base_price <= 0:
			continue
		var best = -1
		audio.stream = bad_sound
		var color = Color.RED
		for i in range(ing_copy.size()):
			if ing_copy[i].id == g.id:
				best = i
				audio.stream = good_sound
				color = Color.GREEN
			elif not best and ing_copy[i].similar_ingredients.any(func(s): s == g.id):
				best = i
				audio.stream = neutral_sound
				color = Color.YELLOW
		total_text.trigger_bump()
		var item = items[items.find_custom(func(i): return i._ingredient.id == g.id)]
		var ing = ing_copy.pop_at(best) if best >= 0 else null
		total_panel.global_position.y = item.global_position.y
		audio.play()
		total += g.base_price
		total_text.text = "$%.2f" % total
		total_panel.add_child(GuiLogger.print("$%.2f" % g.base_price, color, .5))
		await get_tree().create_timer(.5).timeout
	done.emit()
