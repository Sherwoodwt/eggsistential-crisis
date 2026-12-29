class_name FailScreen
extends Control

@onready var score: Label = $Label2
@onready var name_edit: LineEdit = $LineEdit
@onready var button: Button = $VBoxContainer/Button

func _ready():
	button.disabled = true
	SignalBus.lose.connect(_open)
	button.pressed.connect(_close)
	name_edit.text_changed.connect(func(_t): _on_update())

func _open():
	show()
	score.text = "$%d" % Globals.money

func _on_update():
	button.disabled = name_edit.text.length() < 3

func _close():
	Globals.update_high_scores(name_edit.text, Globals.money)
	hide()
	SignalBus.go_to_score.emit()
