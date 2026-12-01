class_name Fridge
extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var menu: Control = $Menu
@onready var row_container: Control = $Menu/ScrollContainer/MarginContainer/VBoxContainer

@export var closed_sprite: Texture2D
@export var highlight_sprite: Texture2D
@export var open_sprite: Texture2D
@export var item_scene: PackedScene
@export var containers: Array[IngredientContainer]

var entered: bool
var opened: bool

func _ready():
	sprite.texture = closed_sprite
	_build_rows()
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered() -> void:
	entered = true
	if not opened:
		sprite.texture = highlight_sprite

func _on_mouse_exited() -> void:
	entered = false
	if not opened:
		sprite.texture = closed_sprite

func _input(event: InputEvent) -> void:
	if entered and Input.is_action_just_pressed("click"):
		opened = true
		sprite.texture = open_sprite
		menu.show()
	elif not entered and Input.is_action_just_pressed("click"):
		opened = false
		sprite.texture = closed_sprite
		menu.hide()

func _build_rows():
	for c in containers:
		var item := item_scene.instantiate() as FridgeItem
		item.container = c
		row_container.add_child(item)
