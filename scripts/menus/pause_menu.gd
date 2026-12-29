extends Control

@onready var continue_button: Button = $VBoxContainer/Button
@onready var exit_button: Button = $VBoxContainer/Button2
@onready var check_box: CheckBox = $VBoxContainer/HBoxContainer/CheckBox

func _ready():
	check_box.set_pressed_no_signal(Globals.tooltips_enabled)
	check_box.toggled.connect(func(t): SignalBus.toggle_tooltip_setting.emit(t))
	continue_button.pressed.connect(_on_continue)
	exit_button.pressed.connect(_on_exit)

func _on_continue():
	hide()
	get_tree().paused = false

func _on_exit():
	hide()
	get_tree().paused = false
	SignalBus.quit.emit()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		visible = !visible
		get_tree().paused = visible
