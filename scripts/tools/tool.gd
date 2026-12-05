class_name Knife
extends Area2D

const KNIFE_ID = "knife"

@onready var collider: CollisionShape2D = $CollisionShape2D

@export var id: String

var _toolzone: ToolZone
var _cutting: bool # lock x and allow up and down movement
var _cut: bool # hit bottom and are going back up

func _physics_process(delta: float) -> void:
	global_position = get_global_mouse_position()
	if overlaps_area(_toolzone.start_point):
		_handle_start_cutting(_toolzone.start_point)
	elif _cutting:
		if  global_position.y < _toolzone.start_point.global_position.y:
			_handle_stop_cutting(_toolzone.start_point)
		# lock x
		global_position.x = _toolzone.start_point.global_position.x
		global_position.y = minf(global_position.y, _toolzone.end_point.global_position.y)
		if not _cut and overlaps_area(_toolzone.end_point):
			_cut = true
			_toolzone.ingredient.cook(id)
			_toolzone.ingredient.done_cookin.connect(func(i): _toolzone.place_ingredient(i))

func _handle_start_cutting(node: Node2D):
	_cutting = true
	_cut = false

func _handle_stop_cutting(node: Node2D):
	_cutting = false
