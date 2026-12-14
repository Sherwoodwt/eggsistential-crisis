class_name TooltipCookMethod
extends Tooltip

@onready var icon: TextureRect = $MarginContainer2/VBoxContainer/HBoxContainer/Icon
@onready var image: TextureRect = $MarginContainer2/VBoxContainer/Image

@export var cook_method_icon: Texture2D
@export var cook_method_image: Texture2D

func _ready():
	super()
	icon.texture = cook_method_icon
	image.texture = cook_method_image
