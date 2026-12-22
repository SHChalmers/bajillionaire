class_name Pallet
extends CharacterBody2D
## A pallet of goods. Press E to grab it and drag it behind you, E to let go.
## You also let go if it gets stuck too far behind.

@export var goods: Goods
@export var rope_length := 46.0 ## distance kept from the player
@export var follow_speed := 900.0
@export var break_distance := 120.0

var holder: Player = null ## who is dragging it
var carrier: Node2D = null ## the helper or forklift holding it up
var needs_loading := false ## bought here and not on the ship yet

var _lift := 0.0


func _ready() -> void:
	$Body.modulate = goods.color


func _physics_process(delta: float) -> void:
	if carrier:
		# One pixel lower, so it's drawn in front of whatever carries it.
		global_position = carrier.global_position + Vector2.DOWN
	if not holder:
		return
	var to_holder := holder.global_position - global_position
	if to_holder.length() > break_distance:
		holder.release_drag()
		return
	# Move to the point `rope_length` away from the player, on this side.
	var step := to_holder - to_holder.normalized() * rope_length
	velocity = (step / delta).limit_length(follow_speed)
	move_and_slide()


func get_prompt() -> String:
	return "Grab %s" % goods.display_name if is_free() else ""


func interact(player: Player) -> void:
	player.start_drag(self)


## True when nobody is dragging or carrying it.
func is_free() -> bool:
	return not holder and not carrier


## Lifts the pallet off the ground. `height` is how high it's drawn.
func pick_up(by: Node2D, height: float) -> void:
	carrier = by
	_lift = height
	$Body.position.y -= _lift
	$CollisionShape2D.set_deferred("disabled", true)


func put_down(spot: Vector2) -> void:
	carrier = null
	global_position = spot
	$Body.position.y += _lift
	$CollisionShape2D.set_deferred("disabled", false)


## True if no pallet or forklift stands where a pallet at `spot` would go.
static func is_spot_free(spot: Vector2, tree: SceneTree) -> bool:
	for node: Node2D in tree.get_nodes_in_group("cargo"):
		var gap := (node.global_position - spot).abs()
		if gap.x < 44.0 and gap.y < 30.0 and not (node is Pallet and node.carrier):
			return false
	return true
