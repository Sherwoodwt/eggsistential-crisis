class_name Zone
extends Area2D

@onready var highlight: AnimatedSprite2D = $Highlight

var entered: bool

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered() -> void:
	entered = true

func _on_mouse_exited() -> void:
	entered = false
