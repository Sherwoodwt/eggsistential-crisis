class_name Totaling
extends Control

signal done(total: float)

const WAIT_TIME := .5

@onready var life: Life = $Panel/LifeBump/Life
@onready var total_text: Label = $Panel/Bump/Total
@onready var total_bump: Bump = $Panel/Bump
@onready var word_spot: Control = $Panel/Bump/Total/WordSpot
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

@export var good_sound: AudioStream
@export var hurt_sound: AudioStream
@export var bad_sound: AudioStream

var ticket: Ticket
var bonus: float

# runs through animation and dies, sending signal to say its done
# steps (til I refactor):
# 1. copy attempt ingredients, loop through goal ingredients
# 2. loop through goal and remove any matches, apply score to total, dead
# 3. 
func _ready():
	var goal_ingredients = ticket.sandwich
	var attempt = ticket.sandwich_match
	var items = ticket.items.get_children() as Array[TicketItem]
	var attempt_copy = attempt.get_ingredient_list().duplicate() as Array[IngredientData]
	var total = 0
	var dead := false
	# loop through expected ingredients and compare to attempt
	for goal in goal_ingredients:
		var best = -1
		var perfect := false
		audio.stream = hurt_sound
		var color = Color.RED
		# loop attempt and find match
		for i in range(attempt_copy.size()):
			# match
			if attempt_copy[i].id == goal.id:
				best = i
				audio.stream = good_sound
				color = Color.GREEN
				perfect = true
			# partial match
			elif best < 0 and goal.similar_ingredients.any(func(s): return s == attempt_copy[i].id):
				best = i
				audio.stream = hurt_sound
				color = Color.YELLOW
				life.do_damage(1)
		var item = items[items.find_custom(func(i): return i._ingredient.id == goal.id)]
		attempt_copy.pop_at(best) if best >= 0 else null
		total_bump.global_position.y = item.global_position.y
		audio.play()
		# get hurt or not
		if not perfect:
			life.do_damage(2)
			if life.health <= 0:
				dead = true
				audio.stream = bad_sound
				audio.play()
		# gain money or not
		if dead:
			total = 0
			total_text.text = "$0.00"
			total_text.add_theme_color_override("font_color", Color.RED)
		elif best >= 0 and goal.base_price > 0:
			word_spot.add_child(GuiLogger.print("+$%.2f" % goal.base_price, color, 1))
			total += goal.base_price
			total_text.text = "$%.2f" % total
			total_bump.trigger_bump()
		elif goal.base_price > 0:
			word_spot.add_child(GuiLogger.print("Wrong", color, 1))
		await get_tree().create_timer(WAIT_TIME).timeout
	# for remaining ingredients on submitted sandwich (which are at this point definitely wrong)
	for ing in attempt_copy:
		audio.stream = hurt_sound
		audio.play()
		if life.health <= 0:
			audio.stream = bad_sound
			audio.play()
		life.do_damage(2)
		word_spot.add_child(GuiLogger.print("Unwanted Ingredient", Color.RED, 1))
		await get_tree().create_timer(WAIT_TIME).timeout
	# apply bonus
	total *= bonus
	if bonus != 1.0:
		audio.stream = good_sound if bonus >= 1.0 else hurt_sound
		audio.play()
		total_text.text = "$%.2f" % total
		word_spot.add_child(GuiLogger.print("X %.1f" % bonus))
		total_bump.trigger_bump()
		await get_tree().create_timer(WAIT_TIME).timeout
	done.emit(total)
