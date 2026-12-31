class_name HoverShow
extends Control

@onready var timer: Timer = $Timer

@export var area: CanvasItem
@export var persistent_children: Array[Control]
@export var wait_time: float = 0.1

var disabled: bool
var _entered: bool
var _collider: CollisionShape2D

func _ready():
	timer.wait_time = wait_time
	timer.timeout.connect(func(): if not disabled: show())
	visible = false
	_collider = area.get_children().filter(func(c): return c is CollisionShape2D).pop_front()
	area.mouse_entered.connect(_handle_entered)

func _process(_delta: float) -> void:
	if _entered:
		if not _colliding_area() and not _colliding_persistent_child():
			_entered = false
			timer.stop()
			hide()

func _handle_entered():
	_entered = true
	timer.start()

func _colliding_area() -> bool:
	# handle non-area2d
	if not _collider:
		return (area as Control).get_global_rect().has_point(get_global_mouse_position())
	var rect_shape = _collider.shape as RectangleShape2D
	var top_left = _collider.global_position - (rect_shape.size * .5)
	var rect := Rect2(top_left, rect_shape.size)
	return rect.has_point(get_global_mouse_position())

func _colliding_persistent_child() -> bool:
	if persistent_children.size() == 0:
		return false
	return persistent_children \
		.any(func(c): return c.get_global_rect().has_point(get_global_mouse_position()))
