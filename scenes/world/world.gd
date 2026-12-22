class_name World
extends Node2D
## The game itself: one ship, and the planet it is docked at (or empty space).
## Visited planets are kept in memory, so pallets you leave behind stay there.

@export var galaxy: Galaxy
@export var start_planet: Planet

var planet: Planet ## where the ship is docked (null while travelling)
var destination: Planet ## where it is heading (null while docked)
var travel_time_left := 0.0

var _landscapes: Dictionary[Planet, Node2D] = {}

@onready var market: Market = $Market
@onready var objects: Node2D = $Objects
@onready var ship: Ship = $Objects/Ship


func _ready() -> void:
	ship.helm.world = self
	market.setup(galaxy.planets)
	_land_on(start_planet)


func _physics_process(delta: float) -> void:
	if is_travelling():
		travel_time_left -= delta
		if travel_time_left <= 0.0:
			_land_on(destination)


func is_travelling() -> bool:
	return destination != null


func travel_to(target: Planet) -> void:
	travel_time_left = galaxy.get_travel_time(planet, target)
	destination = target
	ship.set_door_open(false)

	# Pallets on board stay with the ship; the rest stay on the planet.
	var landscape := _landscapes[planet]
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		pallet.reparent(objects if ship.is_aboard(pallet) else landscape.get_node("Objects"))
	objects.remove_child(landscape)
	planet = null


func _land_on(target: Planet) -> void:
	planet = target
	destination = null
	if not _landscapes.has(planet):
		_landscapes[planet] = planet.scene.instantiate()
	var landscape := _landscapes[planet]
	landscape.position = ship.position - (landscape.get_node("Dock") as Node2D).position
	objects.add_child(landscape)
	get_tree().set_group("trade", "market", market)
	get_tree().set_group("trade", "planet", planet)
	ship.set_door_open(true)


func _exit_tree() -> void:
	for landscape: Node2D in _landscapes.values():
		if not landscape.is_inside_tree():
			landscape.free()
