class_name Fridge
extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var menu: Control = $Menu
@onready var row_container: Control = $Menu/ScrollContainer/MarginContainer/VBoxContainer
@onready var highlight: AnimatedSprite2D = $Highlight

@export var closed_sprite: Texture2D
@export var highlight_sprite: Texture2D
@export var open_sprite: Texture2D
@export var item_scene: PackedScene

var entered: bool
var opened: bool
var _items: Array[FridgeItem]

func _ready():
	for child in row_container.get_children():
		_items.append(child as FridgeItem)
	sprite.texture = closed_sprite
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	SignalBus.ingredient_used.connect(_check_empties)
	SignalBus.ingredient_refilled.connect(_check_empties)
	SignalBus.inventory_purchased.connect(_handle_purchase)

func _on_mouse_entered() -> void:
	entered = true
	if not opened:
		sprite.texture = highlight_sprite

func _on_mouse_exited() -> void:
	entered = false
	if not opened:
		sprite.texture = closed_sprite

func _check_empties(c: IngredientContainer):
	for item in _items:
		if item.container.amount == 0:
			highlight.show()
			return
	highlight.hide()

func _handle_purchase(_a: int):
	for container in _items \
		.map(func(i): return i.container):
		_check_empties(container)

func _input(event: InputEvent) -> void:
	if entered and Input.is_action_just_pressed("click"):
		opened = true
		sprite.texture = open_sprite
		menu.show()
		await get_tree().process_frame
		SignalBus.toggle_tooltips.emit(false)
	elif not entered and Input.is_action_just_pressed("click"):
		opened = false
		sprite.texture = closed_sprite
		menu.hide()
		SignalBus.toggle_tooltips.emit(true)
