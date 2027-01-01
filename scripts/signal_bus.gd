extends Node
# Settings
# unfortunate naming here
signal toggle_tooltip_setting(enabled: bool)
signal toggle_tooltips(visible: bool) # true doesn't set to visible, just enables them to ever be set to visible
signal trigger_tutorial(id: String)
signal trigger_tutorial_step(id: String)

# Specifically added for Tutorial stuff
signal ingredient_grabbed_id(id: String)
signal ingredient_placed(id: String)
signal fully_buttered
signal done_cookin(ingredient: Ingredient)
signal done_cookin_id(id: String) # empty string if no next food
signal stopped_cookin(cooker: String)
signal grab_spatular
signal put_on_cutting_board
signal take_off_cutting_board

# Ingredients
signal inventory_purchased(amount: float)
signal inventory_updated(id: String, amount: int)
signal ingredient_refilled(container: IngredientContainer)
signal ingredient_used(container: IngredientContainer)
signal ingredient_grabbed(ingredient: Ingredient)
signal ingredient_dropped

# Tickets/Scoring
signal new_customer(customer: Customer)
signal sale_made(ticket: Ticket) # Called regardless of how poorly a ticket does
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
