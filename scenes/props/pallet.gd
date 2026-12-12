@tool
class_name Pallet
extends CharacterBody2D
## A pallet of goods. Walk up and press E to grab it; it then drags behind
## you like it's on a short rope (pulled when you walk away, pushed when you
## walk into it). Press E again to let go. Collides with walls and other
## pallets, so it can get stuck on corners: if it falls too far behind,
## you let go automatically.
##
## Origin is the center of its footprint on the floor (3/4 view, y-sorted).
## Art: add a child Sprite2D named "Sprite" and the placeholder crates stop
##   drawing. Tip: use `goods.color` to tint one shared crate sprite, or give
##   each Goods its own icon.
## Collision: edit `size`; the collision box follows it.

@export var goods: Goods:
	set(value):
		goods = value
		queue_redraw()
@export var size := Vector2(44, 30): ## footprint
	set(value):
		size = value
		_sync_shape()
		queue_redraw()
@export var stack_height := 30.0 ## how tall the crates look

@export_group("Dragging")
@export var rope_length := 46.0 ## distance kept behind the player
@export var follow_speed := 900.0
@export var break_distance := 120.0 ## let go if stuck this far behind
@export var friction := 1800.0

var holder: Node2D = null


func _ready() -> void:
	_sync_shape()
	if Engine.is_editor_hint():
		return
	add_to_group("interactable")


func _sync_shape() -> void:
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision and collision.shape is RectangleShape2D:
		(collision.shape as RectangleShape2D).size = size


func get_goods_name() -> String:
	return goods.display_name if goods else "Goods"


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if holder and is_instance_valid(holder):
		_follow_holder(delta)
	else:
		holder = null
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()
	queue_redraw()


func _follow_holder(delta: float) -> void:
	var to_holder := holder.global_position - global_position
	var dist := to_holder.length()
	if dist > break_distance:
		holder.call("release_drag")
		return
	if dist < 0.01:
		velocity = Vector2.ZERO
		return
	# Where the pallet should be: exactly rope_length behind the player.
	var target := holder.global_position - to_holder / dist * rope_length
	var wanted := (target - global_position) / delta
	velocity = wanted.limit_length(follow_speed)


# --- Interactable --------------------------------------------------------------

func get_interact_position() -> Vector2:
	return global_position


func get_interact_prompt(_player: Node) -> String:
	if holder:
		return "" # someone else has it
	return "Grab %s" % get_goods_name()


func interact(player: Node) -> void:
	if holder == null:
		player.call("start_drag", self)


func on_grabbed(by: Node2D) -> void:
	holder = by


func on_released() -> void:
	holder = null


# --- Drawing -------------------------------------------------------------------

func _draw() -> void:
	var half := size / 2.0
	var base_h := 6.0
	var bottom := half.y - base_h - 4.0

	if not has_node("Sprite"):
		_draw_placeholder(half, base_h, bottom)

	# Rope to whoever is dragging it.
	if holder:
		var hand := holder.global_position - global_position + Vector2(0, -18)
		draw_line(Vector2(0, bottom - stack_height * 0.5), hand, Color(0.85, 0.8, 0.6), 2.0)


func _draw_placeholder(half: Vector2, base_h: float, bottom: float) -> void:
	var wood := Color(0.62, 0.45, 0.27)
	var box := goods.color if goods else Color(0.78, 0.66, 0.42)

	# Floor shadow.
	draw_rect(Rect2(-half.x, -half.y + 4.0, size.x, size.y), Color(0, 0, 0, 0.3))

	# Pallet base: a thin slab (top + front edge).
	draw_rect(Rect2(-half.x, half.y - base_h, size.x, base_h), wood.darkened(0.35))
	draw_rect(Rect2(-half.x, -half.y - base_h, size.x, size.y), wood)
	for i in 3:
		var x := -half.x + 4.0 + i * (size.x - 8.0) / 2.0
		draw_line(Vector2(x, -half.y - base_h), Vector2(x, half.y - base_h), wood.darkened(0.2), 2.0)

	# Stack of crates on top (front face + top face), in the goods' color.
	var inset := 4.0
	var bw := size.x - inset * 2.0
	var bd := size.y - inset * 2.0
	var front := Rect2(-bw / 2.0, bottom - stack_height, bw, stack_height)
	var top := Rect2(-bw / 2.0, bottom - stack_height - bd, bw, bd)
	draw_rect(front, box.darkened(0.25))
	draw_rect(top, box)
	draw_line(Vector2(0, front.position.y), Vector2(0, front.end.y), box.darkened(0.45), 1.5)
	draw_line(Vector2(front.position.x, front.position.y + stack_height / 2.0), Vector2(front.end.x, front.position.y + stack_height / 2.0), box.darkened(0.45), 1.5)
	draw_rect(Rect2(top.position, Vector2(bw, bd + stack_height)), box.darkened(0.55), false, 1.5)
