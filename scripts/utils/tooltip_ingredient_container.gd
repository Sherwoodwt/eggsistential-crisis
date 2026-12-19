class_name TooltipIngredientContainer
extends TooltipIngredientComplex

@export var container: IngredientContainer

func set_ingredient(ing: IngredientData):
	super(ing)
	text_label.text = "$%.2f" % ing.base_price
	money.text = "%d / %d" % [container.amount, container.capacity]
