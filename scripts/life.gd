class_name Life
extends TextureRect

@export var full_health: Texture2D
@export var okay_health: Texture2D
@export var hurt_health: Texture2D
@export var dead_health: Texture2D

# number of errors to fail
@export var fail_amount: int = 10
@export var bump: Bump

var health: int

func _ready():
	texture = full_health
	health = fail_amount

func do_damage(amount: int):
	if bump:
		bump.trigger_bump()
	health -= amount
	if health == fail_amount:
		texture = full_health
	if health < fail_amount:
		texture = okay_health
	if health < fail_amount - 1:
		texture = hurt_health
	if health <= 0:
		texture = dead_health
