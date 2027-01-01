extends Clickzone

@export var cashier: Cashier

func do_action():
	super()
	cashier.cash_out(true)
