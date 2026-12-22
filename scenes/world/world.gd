class_name World
extends Node2D
## The game itself: one ship, and the planet it is docked at (or empty space).
## Visited planets are kept in memory, so pallets you leave behind stay there.

@export var galaxy: Galaxy
@export var start_planet: Planet

var planet: Planet ## where the ship is docked (null while travelling)
var destination: Planet ## where it is heading (null while docked)
var travel_time_left := 0.0

var helper: Helper ## null until you hire one
var forklift: Forklift ## null until you buy one
var paths: Pathfinder ## finds the way around walls (null until ready)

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

	paths = null
	if helper:
		helper.go_aboard()

	# Cargo on board stays with the ship; the rest stays on the planet.
	var landscape := _landscapes[planet]
	for node: Node2D in get_tree().get_nodes_in_group("cargo"):
		node.reparent(objects if ship.is_aboard(node) else landscape.get_node("Objects"))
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
	get_tree().set_group("needs_world", "world", self)
	ship.set_door_open(true)
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		if ship.is_aboard(pallet):
			pallet.needs_loading = false

	# The new walls exist for the physics engine only after a moment.
	await get_tree().physics_frame
	await get_tree().physics_frame
	if planet == target:
		var area := (landscape.get_node("Floor") as Control).get_global_rect()
		paths = Pathfinder.new(area.merge(ship.get_area()), get_world_2d().direct_space_state)


func count_pallets_aboard() -> int:
	return get_tree().get_nodes_in_group("pallet").filter(ship.is_aboard).size()


func _exit_tree() -> void:
	for landscape: Node2D in _landscapes.values():
		if not landscape.is_inside_tree():
			landscape.free()
