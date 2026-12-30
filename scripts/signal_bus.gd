extends Node
# Settings
# unfortunate naming here
signal toggle_tooltip_setting(enabled: bool)
signal toggle_tooltips(visible: bool) # true doesn't set to visible, just enables them to ever be set to visible

# Ingredients
signal inventory_purchased(amount: float)
signal inventory_updated(id: String, amount: int)
signal ingredient_refilled(container: IngredientContainer)
signal ingredient_used(container: IngredientContainer)
signal ingredient_grabbed(ingredient: Ingredient)
signal ingredient_dropped

# Tickets/Scoring
signal new_customer(customer: Customer)
signal sale_made(ticket: Ticket)
signal ticket_created(ticket: Ticket)
signal counter_updated(sandwiches: Array[Bread])
signal ticket_highlighted(ticket: Ticket)
signal ticket_unhighlighted(ticked)
signal send_ticket(ticket: Ticket)
signal ticket_ready(ticket: Ticket)
signal customer_expired(customer: Customer)
signal ticket_expired(ticket: Ticket)
signal new_day(day: int)
signal lose
signal go_to_score
signal quit
