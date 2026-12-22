class_name Helm
extends StaticBody2D
## The ship's controls. Press E to pick a planet to fly to.

var world: World ## set by World


func get_prompt() -> String:
	return "" if world.is_travelling() else "Choose destination"


func interact(player: Player) -> void:
	Menu.open(player, "Helm", 5, _fill_menu)


func _fill_menu(menu: Menu) -> void:
	menu.info.text = "Docked at %s, %d pallets on board" % [world.planet.display_name, world.count_pallets_aboard()]
	for planet in world.galaxy.planets:
		if planet != world.planet:
			var seconds := world.galaxy.get_travel_time(world.planet, planet)
			menu.add_block(planet.color)
			menu.add_text(planet.display_name)
			menu.add_text("%d s" % roundi(seconds))
			menu.add_text(planet.services, Color(0.7, 0.7, 0.7))
			menu.add_button("Travel", true, _travel.bind(planet, menu))


func _travel(planet: Planet, menu: Menu) -> String:
	if not world.ship.is_doorway_clear():
		return "Something is blocking the door."
	menu.close()
	world.travel_to(planet)
	return ""
