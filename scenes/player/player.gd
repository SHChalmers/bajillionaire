@tool
class_name Player
extends CharacterBody2D
## Player in 3/4 view: smooth WASD movement, mouse aim, dodge roll with
## invulnerability frames, and a simple gun. Drawn with shapes for now.
##
## The node's origin is at the FEET. The collision circle is a small
## footprint on the ground; the body is drawn standing up above it.
## Art: add a child Sprite2D or AnimatedSprite2D named "Sprite" with the
## character's feet at (0, 0); the placeholder body stops drawing (the gun
## and shadow still draw until you replace them too).

const BULLET_SCENE := preload("res://scenes/weapons/bullet.tscn")

@export_group("Movement")
@export var max_speed := 320.0
@export var acceleration := 2600.0
@export var friction := 2200.0

@export_group("Dodge")
@export var dodge_speed := 640.0
@export var dodge_duration := 0.32
@export var dodge_cooldown := 0.45
## Share of the dodge (from the start) where you can't be hit.
@export_range(0.0, 1.0) var dodge_iframe_share := 0.7

@export_group("Gun")
@export var fire_rate := 7.0 ## shots per second
@export var spread_degrees := 4.0
## How high above the feet the gun is held. Bullets fly at this height.
@export var hand_height := 22.0

@export_group("Interact")
@export var interact_range := 60.0
## Speed multiplier while dragging something heavy, like a pallet.
@export var drag_speed_mult := 0.6
@export var starting_money := 2000

@export_group("Look")
@export var body_width := 26.0
@export var body_height := 40.0
@export var color := Color(0.35, 0.7, 1.0)
@export var camera_look_ahead := 0.2 ## how far the camera leans toward the mouse
@export var camera_max_offset := 140.0

var is_dodging := false
var is_invulnerable := false
var weapons_locked := false
var money := 0
## What the player is currently dragging (null = hands free).
var dragging: Node2D = null
## True while a menu (like a shop) is open: no moving, shooting or dodging.
var input_locked := false

var _aim_dir := Vector2.RIGHT
var _dodge_dir := Vector2.ZERO
var _dodge_time := 0.0
var _dodge_cd := 0.0
var _fire_cd := 0.0
var _safe_zone_count := 0
var _locked_flash := 0.0
var _interact_ignore_until := 0

@onready var camera: Camera2D = $Camera2D


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	# Aim from the hand, not the feet, so the gun points exactly at the mouse.
	var to_mouse := get_global_mouse_position() - _hand_global()
	if to_mouse.length() > 1.0:
		_aim_dir = to_mouse.normalized()

	_dodge_cd = maxf(_dodge_cd - delta, 0.0)
	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_locked_flash = maxf(_locked_flash - delta, 0.0)

	var input_dir := Vector2.ZERO
	if not input_locked:
		input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	var can_interact := not input_locked and not is_dodging and Time.get_ticks_msec() >= _interact_ignore_until
	if can_interact and Input.is_action_just_pressed("interact"):
		_interact()

	if is_dodging:
		_update_dodge(delta)
	else:
		var speed := max_speed * (drag_speed_mult if dragging else 1.0)
		# No dodging or shooting while your hands are busy dragging.
		if Input.is_action_just_pressed("dodge") and _dodge_cd <= 0.0 and not dragging and not input_locked:
			_start_dodge(input_dir)
		elif input_dir != Vector2.ZERO:
			velocity = velocity.move_toward(input_dir * speed, acceleration * delta)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

		if Input.is_action_pressed("shoot") and not dragging and not input_locked:
			_try_shoot()

	move_and_slide()
	_update_camera(delta, to_mouse)
	queue_redraw()


func _ready() -> void:
	money = starting_money


func lock_input() -> void:
	input_locked = true


func unlock_input() -> void:
	input_locked = false
	# Ignore E briefly, so the key press that closed a menu doesn't reopen it.
	_interact_ignore_until = Time.get_ticks_msec() + 200


# --- Interacting -------------------------------------------------------------
# Anything in the "interactable" group can be used with E. It needs:
#   get_interact_position() -> Vector2   where you have to stand near
#   get_interact_prompt(player) -> String  text to show ("" = nothing to do)
#   interact(player) -> void

func _interact() -> void:
	if dragging:
		release_drag()
		return
	var target := get_nearest_interactable()
	if target:
		target.call("interact", self)


func get_nearest_interactable() -> Node2D:
	var best: Node2D = null
	var best_dist := interact_range
	for node in get_tree().get_nodes_in_group("interactable"):
		var n := node as Node2D
		if n == null or not n.has_method("interact"):
			continue
		var d := global_position.distance_to(n.call("get_interact_position"))
		if d < best_dist:
			best = n
			best_dist = d
	return best


## Text for the HUD, e.g. "E  Buy pallet ($500)". Empty when nothing is near.
func get_interact_prompt() -> String:
	if input_locked:
		return ""
	if dragging:
		return "E  Let go"
	var target := get_nearest_interactable()
	if target == null:
		return ""
	var text: String = target.call("get_interact_prompt", self)
	return "E  " + text if text != "" else ""


func start_drag(thing: Node2D) -> void:
	if dragging:
		release_drag()
	dragging = thing
	add_collision_exception_with(thing)
	thing.call("on_grabbed", self)


func release_drag() -> void:
	if dragging == null:
		return
	var thing := dragging
	dragging = null
	if is_instance_valid(thing):
		remove_collision_exception_with(thing)
		thing.call("on_released")


func try_spend(amount: int) -> bool:
	if money < amount:
		return false
	money -= amount
	return true


func _hand_global() -> Vector2:
	return global_position + Vector2(0, -hand_height)


func _start_dodge(input_dir: Vector2) -> void:
	# Roll where you're moving; if standing still, roll toward the mouse.
	_dodge_dir = input_dir.normalized() if input_dir != Vector2.ZERO else _aim_dir
	_dodge_time = dodge_duration
	is_dodging = true
	is_invulnerable = true


func _update_dodge(delta: float) -> void:
	_dodge_time -= delta
	velocity = _dodge_dir * dodge_speed
	is_invulnerable = _dodge_time > dodge_duration * (1.0 - dodge_iframe_share)
	if _dodge_time <= 0.0:
		is_dodging = false
		is_invulnerable = false
		_dodge_cd = dodge_cooldown
		velocity = _dodge_dir * max_speed


func _try_shoot() -> void:
	if _fire_cd > 0.0:
		return
	_fire_cd = 1.0 / fire_rate
	if weapons_locked:
		_locked_flash = 0.25
		return
	var bullet := BULLET_SCENE.instantiate() as Bullet
	# The bullet travels along the ground (for collisions and y-sorting)
	# and is drawn `height` pixels up, at hand level.
	bullet.height = hand_height
	get_parent().add_child(bullet)
	bullet.global_position = global_position + _aim_dir * 14.0
	var spread := deg_to_rad(randf_range(-spread_degrees, spread_degrees))
	bullet.direction = _aim_dir.rotated(spread)


func _update_camera(delta: float, to_mouse: Vector2) -> void:
	var target := (to_mouse * camera_look_ahead).limit_length(camera_max_offset)
	camera.offset = camera.offset.lerp(target, 1.0 - exp(-8.0 * delta))


# Called by safe zones (planets with violence regulations).
func enter_safe_zone() -> void:
	_safe_zone_count += 1
	weapons_locked = true


func exit_safe_zone() -> void:
	_safe_zone_count = maxi(_safe_zone_count - 1, 0)
	weapons_locked = _safe_zone_count > 0


func get_dodge_ready() -> bool:
	return not is_dodging and _dodge_cd <= 0.0


func _draw() -> void:
	var body_color := color
	if is_invulnerable:
		body_color.a = 0.45
	elif is_dodging:
		body_color = body_color.lightened(0.3)

	# Hop a little during the dodge roll.
	var lift := 0.0
	if is_dodging:
		lift = sin(PI * (1.0 - _dodge_time / dodge_duration)) * 10.0

	# Ground shadow (an ellipse) stays on the floor.
	_draw_ellipse(Vector2.ZERO, Vector2(body_width * 0.6, body_width * 0.25), Color(0, 0, 0, 0.35))

	var up := Vector2(0, -lift)
	var aiming_up := _aim_dir.y < -0.2
	if aiming_up:
		_draw_gun(up) # gun behind the body when aiming away from the camera
	if not has_node("Sprite"):
		_draw_body(up, body_color)
	if not aiming_up:
		_draw_gun(up)

	# Dodge cooldown ring around the feet.
	if _dodge_cd > 0.0:
		var t := 1.0 - _dodge_cd / dodge_cooldown
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
		draw_arc(Vector2.ZERO, body_width * 0.9, -PI / 2.0, -PI / 2.0 + TAU * t, 24, Color(1, 1, 1, 0.5), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_body(offset: Vector2, body_color: Color) -> void:
	var half_w := body_width / 2.0
	# Torso: a rounded column from the feet up.
	var torso := Rect2(offset + Vector2(-half_w, -body_height + half_w), Vector2(body_width, body_height - half_w * 1.5))
	draw_rect(torso, body_color)
	draw_circle(offset + Vector2(0, -half_w * 0.5), half_w, body_color)
	# Head.
	var head := offset + Vector2(0, -body_height + half_w * 0.3)
	draw_circle(head, half_w, body_color.lightened(0.15))
	# Eyes look where you aim (hidden when facing away).
	if _aim_dir.y > -0.6:
		var look := Vector2(_aim_dir.x * 5.0, maxf(_aim_dir.y, -0.2) * 3.0)
		var eye_color := Color(0.1, 0.12, 0.2, body_color.a)
		draw_circle(head + look + Vector2(-4, 0), 2.5, eye_color)
		draw_circle(head + look + Vector2(4, 0), 2.5, eye_color)


func _draw_gun(offset: Vector2) -> void:
	if dragging:
		return # hands are on the pallet
	var gun_color := Color(0.9, 0.9, 0.9)
	if weapons_locked:
		gun_color = Color(1.0, 0.3, 0.3) if _locked_flash > 0.0 else Color(0.5, 0.5, 0.5)
	var hand := offset + Vector2(0, -hand_height)
	draw_line(hand + _aim_dir * 4.0, hand + _aim_dir * 20.0, gun_color, 5.0)


func _draw_ellipse(center: Vector2, radii: Vector2, c: Color) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, radii.y / radii.x))
	draw_circle(Vector2.ZERO, radii.x, c)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
