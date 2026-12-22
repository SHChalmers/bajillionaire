class_name Mechanic
extends StaticBody2D
## Press E to buy a forklift. It's delivered at the `Delivery` marker.

const FORKLIFT_SCENE := preload("res://scenes/ship/forklift.tscn")
const FORKLIFT_PRICE := 500

var world: World ## set by World on landing


func get_prompt() -> String:
	return "Mechanic"


func interact(player: Player) -> void:
	Menu.open(player, "Mechanic", 3, _fill_menu.bind(player))


func _fill_menu(menu: Menu, player: Player) -> void:
	menu.info.text = "Your money: $%d" % player.money
	menu.add_text("Forklift")
	menu.add_text("Drive it yourself. Carries %d pallets, fast." % Forklift.CAPACITY)
	menu.add_button("Owned" if world.forklift else "Buy $%d" % FORKLIFT_PRICE, not world.forklift and player.money >= FORKLIFT_PRICE, _buy.bind(player))


func _buy(player: Player) -> String:
	player.money -= FORKLIFT_PRICE
	var forklift := FORKLIFT_SCENE.instantiate() as Forklift
	world.forklift = forklift
	add_sibling(forklift)
	forklift.global_position = $Delivery.global_position
	return "It's parked outside. Park it in the ship before you leave!"
