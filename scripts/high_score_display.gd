class_name HighScoreDisplay
extends Node

@onready var label: Label = $Label
@onready var score: Label = $Label2

@export var high_score: HighScore

func _ready():
	label.text = high_score.label
	score.text = "$%d" % high_score.score
