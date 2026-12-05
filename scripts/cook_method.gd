class_name CookMethod
extends Resource

@export var cooked_ingredient: PackedScene
@export var cooker: String
@export var cook_time: float = 0.1
@export var alternative: bool # is this a common recipe or no
@export var finish_sound: AudioStream
