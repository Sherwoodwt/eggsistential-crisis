class_name Inventory
extends Resource

@export var breads: Array[BreadData]
@export var sauces: Array[IngredientData]
@export var eggs: Array[IngredientData]
@export var toppings: Array[IngredientData]
@export var stock: Array[IngredientData]

# id: {amount: int, scene: IngredientData}
var item_stock: Dictionary
