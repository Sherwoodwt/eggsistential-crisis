class_name Trash
extends Dropzone

@export var capacity: int

var content: int

func _ready():
	super()
	placed.connect(_trash)

func can_place(ing: Ingredient) -> bool:
	if ing is Butter:
		return false
	return super(ing)

func _trash():
	# TODO:
	#if content >= capacity:
		#return
	audio.play()
	content += 1
	ingredient.queue_free.call_deferred()
