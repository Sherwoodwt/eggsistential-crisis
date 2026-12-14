class_name Bump
extends Control

@export var duration: float = .15
@export var target_scale: Vector2 = Vector2(1.2, 1.2)

func trigger_bump():
	var tween = create_tween()
	tween.set_parallel(false)
	tween.tween_property(self, "scale", target_scale, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
