class_name Ship
extends Node2D
## Your ship: a room that stays put while planets are swapped in around it.
## Whatever is inside when you leave comes with you. The origin is the outside
## edge of the door, which lines up with each planet's `Dock` marker.

@onready var helm: Helm = $Helm
@onready var _floor: Control = $Floor
@onready var _door: Control = $Door/Body
@onready var _door_shape: CollisionShape2D = $Door/CollisionShape2D


func set_door_open(open: bool) -> void:
	_door.visible = not open
	_door_shape.set_deferred("disabled", open)


func get_area() -> Rect2:
	return _floor.get_global_rect()


func is_aboard(node: Node2D) -> bool:
	return get_area().has_point(node.global_position)


func is_doorway_clear() -> bool:
	# Grown by half a pallet, so the door can't close on one that's partly in.
	var doorway := _door.get_global_rect().grow_individual(24, 0, 24, 0)
	for node: Node2D in get_tree().get_nodes_in_group("cargo"):
		var is_with_helper: bool = node is Pallet and node.carrier is Helper # comes along anyway
		if doorway.has_point(node.global_position) and not is_with_helper:
			return false
	return true


## Where the helper can put a pallet: rows along both walls, leaving the middle
## free to walk in. Vector2.INF if the ship is full.
func get_free_slot() -> Vector2:
	for x in range(410, 60, -50):
		for y: int in [-135, 135, -95, 95]:
			var slot := global_position + Vector2(x, y)
			if Pallet.is_spot_free(slot, get_tree()):
				return slot
	return Vector2.INF
