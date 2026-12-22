class_name StaffOffice
extends StaticBody2D
## Press E to hire people. For now that's one helper.

const HELPER_SCENE := preload("res://scenes/ship/helper.tscn")
const HELPER_PRICE := 400

var world: World ## set by World on landing


func get_prompt() -> String:
	return "Staff office"


func interact(player: Player) -> void:
	Menu.open(player, "Staff office", 3, _fill_menu.bind(player))


func _fill_menu(menu: Menu, player: Player) -> void:
	menu.info.text = "Your money: $%d" % player.money
	menu.add_text("Helper")
	menu.add_text("Loads and unloads your ship")
	menu.add_button("Hired" if world.helper else "Hire $%d" % HELPER_PRICE, not world.helper and player.money >= HELPER_PRICE, _hire.bind(player))


func _hire(player: Player) -> String:
	player.money -= HELPER_PRICE
	var helper := HELPER_SCENE.instantiate() as Helper
	helper.world = world
	world.helper = helper
	world.objects.add_child(helper)
	helper.global_position = global_position + Vector2(0, 40)
	return "Your helper loads what you buy. Press E on them for other orders."
