class_name SaveData
extends Resource

# name: score (float)
@export var high_scores: Dictionary

func _update_high_scores(score: float):
	var lowest = score
	for s in high_scores:
		if s.score < lowest:
			lowest = s.score
