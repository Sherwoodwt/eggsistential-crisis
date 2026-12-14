extends Clickzone

@export var cashier: Cashier

func do_action():
	cashier.cash_out(true)
