class_name Clickzone
extends Zone

func _input(_event: InputEvent) -> void:
	if entered and Input.is_action_just_pressed("click"):
		do_action()

func do_action():
	pass
