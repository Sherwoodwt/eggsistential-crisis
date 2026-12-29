extends Node2D

@onready var game_scene: PackedScene = preload("res://scenes/main_area.tscn") as PackedScene
@onready var new_game: Button = $CanvasLayer/MainMenu/VBoxContainer/Button
@onready var high_score: Button = $CanvasLayer/MainMenu/VBoxContainer/Button3
@onready var exit: Button = $CanvasLayer/MainMenu/VBoxContainer/Button2
@onready var main_menu: Control = $CanvasLayer/MainMenu
@onready var check_box: CheckBox = $CanvasLayer/MainMenu/VBoxContainer/HBoxContainer/CheckBox

@onready var high_score_scene: PackedScene = preload("res://scenes/high_score_display.tscn") as PackedScene
@onready var score_screen_button: Button = $CanvasLayer/ScoreScreen/VBoxContainer/Button
@onready var score_screen_scores: Control = $CanvasLayer/ScoreScreen/Panel/VBoxContainer2
@onready var score_screen: Control = $CanvasLayer/ScoreScreen

var game: Node

func _ready():
	check_box.toggled.connect(func(t): SignalBus.toggle_tooltip_setting.emit(t))
	new_game.pressed.connect(_start_game)
	high_score.pressed.connect(_open_score_screen)
	exit.pressed.connect(_exit)
	score_screen_button.pressed.connect(func(): SignalBus.quit.emit())
	SignalBus.quit.connect(_quit_to_menu)
	SignalBus.lose.connect(_lose_screen)
	SignalBus.go_to_score.connect(_open_score_screen)

func _start_game():
	game = game_scene.instantiate() as Node
	add_child(game)
	main_menu.hide()

func _exit():
	get_tree().quit()

func _lose_screen():
	main_menu.hide()
	game.queue_free()

func _open_score_screen():
	get_tree().paused = true
	if game:
		game.queue_free()
	main_menu.hide()
	for c in score_screen_scores.get_children():
		score_screen_scores.remove_child(c)
	for hs in Globals.high_scores:
		var instance = high_score_scene.instantiate() as HighScoreDisplay
		instance.high_score = hs
		score_screen_scores.add_child(instance)
	score_screen.show()

func _quit_to_menu():
	get_tree().paused = false
	score_screen.hide()
	if game:
		game.queue_free()
	main_menu.show()
