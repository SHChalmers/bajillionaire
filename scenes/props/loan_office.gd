class_name LoanOffice
extends StaticBody2D
## Press E to borrow money or pay off your loan.

const AMOUNTS: Array[int] = [50, 250, 1000]

var world: World ## set by World on landing


func get_prompt() -> String:
	return "Loan office"


func interact(player: Player) -> void:
	var menu := Menu.open(player, "Loan office", 3, _fill_menu.bind(player))
	player.loan.changed.connect(menu.refresh)


func _fill_menu(menu: Menu, player: Player) -> void:
	var owed := player.loan.get_owed()
	menu.info.text = "Your money: $%d     You owe: $%d\nInterest: %d%% per minute. You can owe up to $%d." % [
		player.money, owed, roundi(Loan.INTEREST_PER_MINUTE * 100), Loan.LIMIT]
	for amount in AMOUNTS:
		menu.add_text("$%d" % amount)
		menu.add_button("Borrow", owed + amount <= Loan.LIMIT, _borrow.bind(amount, player))
		menu.add_button("Pay back", player.money >= amount and owed >= amount, _repay.bind(amount, player))
	menu.add_text("Everything")
	menu.add_text("")
	menu.add_button("Pay back", player.loan.owed > 0.0 and player.money >= owed, _repay_all.bind(player))


func _borrow(amount: int, player: Player) -> String:
	player.loan.borrow(amount)
	player.money += amount
	return "Borrowed $%d." % amount


func _repay(amount: int, player: Player) -> String:
	player.loan.repay(amount)
	player.money -= amount
	return "Paid back $%d." % amount


func _repay_all(player: Player) -> String:
	var owed := player.loan.get_owed()
	if player.money < owed: # interest was added after the button was drawn
		return "You can't afford that."
	_repay(owed, player)
	return "You're debt free!"
