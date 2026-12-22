class_name Pallet
extends CharacterBody2D
## A pallet of goods. Press E to grab it and drag it behind you, E to let go.
## You also let go if it gets stuck too far behind.

@export var goods: Goods
@export var rope_length := 46.0 ## distance kept from the player
@export var follow_speed := 900.0
@export var break_distance := 120.0

var holder: Player = null


func _ready() -> void:
	$Body.modulate = goods.color


func _physics_process(delta: float) -> void:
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
	return "" if holder else "Grab %s" % goods.display_name


func interact(player: Player) -> void:
	player.start_drag(self)
