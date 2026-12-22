class_name Forklift
extends CharacterBody2D
## Press E to drive and to get out. Left click lifts the pallet in front, right
## click puts one down. Park it in the ship to take it along.

const CAPACITY := 3
const WORLD_LAYER := 1

@export var speed := 380.0
@export var acceleration := 1500.0

var _facing := Vector2.RIGHT
var _pallets: Array[Pallet] = [] ## bottom of the stack first


func get_prompt() -> String:
	return "Drive forklift"


func interact(player: Player) -> void:
	player.start_driving(self)


## Called by the player on every physics tick while driving.
func drive(input_dir: Vector2, delta: float) -> void:
	velocity = velocity.move_toward(input_dir * speed, acceleration * delta)
	move_and_slide()
	if input_dir != Vector2.ZERO:
		# Faces left, right, up or down: whichever is closest.
		if absf(input_dir.x) >= absf(input_dir.y):
			_facing = Vector2(signf(input_dir.x), 0)
		else:
			_facing = Vector2(0, signf(input_dir.y))
		var forks: Control = $Forks
		forks.position = _facing * Vector2(30, 24) - forks.size / 2.0
	if Input.is_action_just_pressed("shoot"):
		_lift()
	elif Input.is_action_just_pressed("dodge"):
		_put_down()


func _lift() -> void:
	if _pallets.size() == CAPACITY:
		return
	var nearest: Pallet = null
	var best := 50.0
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		var distance := pallet.global_position.distance_to(_get_front())
		if pallet.is_free() and distance < best:
			nearest = pallet
			best = distance
	if nearest:
		nearest.pick_up(self, 24.0 + 30.0 * _pallets.size())
		_pallets.append(nearest)


func _put_down() -> void:
	var spot := _get_front()
	if _pallets.is_empty() or not Pallet.is_spot_free(spot, get_tree()):
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(42, 28)
	if not _is_blocked(spot, shape, WORLD_LAYER):
		_pallets.pop_back().put_down(spot)


func _get_front() -> Vector2:
	return global_position + _facing * Vector2(47, 36)


## A free place next to the forklift to step out, or Vector2.INF.
func get_exit_spot(player_shape: Shape2D) -> Vector2:
	for side: Vector2 in [-_facing, _facing.orthogonal(), -_facing.orthogonal(), _facing]:
		var spot := global_position + side * Vector2(35, 31)
		if not _is_blocked(spot, player_shape, collision_mask):
			return spot
	return Vector2.INF


func _is_blocked(spot: Vector2, shape: Shape2D, mask: int) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, spot)
	query.collision_mask = mask
	query.exclude = [get_rid()]
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
