class_name Tool
extends Area2D

@onready var collider: CollisionShape2D = $CollisionShape2D

@export var id: String

var _toolzone: ToolZone
var _doing: bool # lock x and allow up and down movement
var _done: bool # hit bottom and are going back up

func _physics_process(_delta: float) -> void:
	global_position = get_global_mouse_position()
	var areas = get_overlapping_areas()
	for a in areas:
		var p = a.get_parent()
		if p is ToolZone: # TODO: This is fragile
			var zone = p as ToolZone
			if zone.ingredient and zone.ingredient.data.cook_methods.any(func(m): return m.cooker == id):
				# if on startpoint, and this isn't already the _toolzone
				if a == zone.start_point:
					_toolzone = zone
					_handle_start_doing()
	if _doing:
		var zone_diff = _toolzone.end_point.global_position.y - _toolzone.start_point.global_position.y
		var tool_diff = global_position.y - _toolzone.start_point.global_position.y
		if not overlaps_area(_toolzone.start_point) and signf(tool_diff) != signf(zone_diff):
			_toolzone = null
			_handle_stop_doing()
			return
		if abs(tool_diff) > abs(zone_diff):
			global_position.y = _toolzone.end_point.global_position.y
		# lock x
		global_position.x = _toolzone.start_point.global_position.x
		if not _done and overlaps_area(_toolzone.end_point):
			_done = true
			_toolzone.ingredient.cook(id)
			if not _toolzone.ingredient.done_cookin.get_connections().any(func(c): return c.callable == _handle_done_cooking):
				_toolzone.ingredient.done_cookin.connect(_handle_done_cooking)

func _handle_done_cooking(ing: Ingredient):
	if not ing or not _toolzone:
		_handle_stop_doing()
		return
	_toolzone.place_ingredient(ing)
	if not ing.data.cook_methods.any(func(m): return m.cooker == id):
		_handle_stop_doing()

func _handle_start_doing():
	_doing = true
	_done = false
	z_index = 0

func _handle_stop_doing():
	_doing = false
	_done = false
	z_index = 2
