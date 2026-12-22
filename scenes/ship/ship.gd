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


func is_aboard(node: Node2D) -> bool:
	return _floor.get_global_rect().has_point(node.global_position)


func is_doorway_clear() -> bool:
	# Grown by half a pallet, so the door can't close on one that's partly in.
	var doorway := _door.get_global_rect().grow_individual(24, 0, 24, 0)
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		if doorway.has_point(pallet.global_position):
			return false
	return true
