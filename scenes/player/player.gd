class_name Player
extends CharacterBody2D
## Instant WASD movement, a committed dodge roll, a shotgun, and E to use or
## drag things. The origin is at the feet.
##
## Roll: needs a held direction and can't be steered. The first part is in the
## air (fast, can't be hit), the rest is on the ground (slower, can be hit).

const BULLET_SCENE := preload("res://scenes/weapons/bullet.tscn")

@export var money := 250

@export_group("Movement")
@export var max_speed := 285.0
## Speed multiplier while dragging a pallet.
@export var drag_speed_mult := 0.7

@export_group("Dodge")
@export var dodge_duration := 0.7
## Share of the roll (from the start) where you can't be hit.
@export_range(0.0, 1.0) var dodge_air_share := 0.5
## Roll speeds as multiples of max_speed.
@export var dodge_air_speed_mult := 1.5
@export var dodge_ground_speed_mult := 0.9

@export_group("Shotgun")
@export var fire_rate := 1.6 ## shots per second
@export var pellets := 8
@export var spread_degrees := 26.0 ## total width of the cone
@export var shake_strength := 5.0 ## camera shake per shot, in pixels

@export_group("Interact")
@export var interact_range := 60.0

@export_group("Camera")
## Seconds before the camera reacts to the player moving or stopping.
@export_range(0.0, 0.5) var camera_delay := 0.1
## How quickly it then closes the gap. Higher = snappier.
@export var camera_catch_up_speed := 10.0
@export var camera_look_ahead := 0.1 ## how far the camera leans toward the mouse
@export var camera_max_offset := 60.0 ## the most it can lean, in pixels

var is_dodging := false
var is_invulnerable := false
## The pallet being dragged (null = hands free).
var dragging: Pallet = null
## The forklift being driven (null = on foot).
var driving: Forklift = null
## True while a menu is open: no moving, shooting or dodging.
var input_locked := false

var _aim_dir := Vector2.RIGHT
var _dodge_dir := Vector2.ZERO
var _dodge_time := 0.0
var _fire_cd := 0.0
var _safe_zone_count := 0
var _interact_ignore_until := 0
## Where the player was on recent physics ticks, oldest first.
var _camera_trail: Array[Vector2] = []
var _camera_lean := Vector2.ZERO
var _shake := 0.0

@onready var camera: Camera2D = $Camera2D
@onready var body: CanvasItem = $Body
@onready var gun: Node2D = $Gun
@onready var loan: Loan = $Loan
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	# The camera follows on its own (see _update_camera), not glued to the player.
	camera.top_level = true
	camera.global_position = global_position


func _physics_process(delta: float) -> void:
	# Aim from the gun, not the feet, so shots go exactly toward the mouse.
	var to_mouse := get_global_mouse_position() - gun.global_position
	if to_mouse.length() > 1.0:
		_aim_dir = to_mouse.normalized()
	_fire_cd = maxf(_fire_cd - delta, 0.0)

	var input_dir := Vector2.ZERO
	if not input_locked:
		input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if Input.is_action_just_pressed("interact") and not is_dodging and Engine.get_physics_frames() >= _interact_ignore_until:
			_interact()

	if driving:
		driving.drive(input_dir, delta)
		global_position = driving.global_position
		_update_camera(delta, to_mouse)
		return

	# No dodging or shooting while dragging or in a menu.
	var hands_free := not dragging and not input_locked
	if hands_free and not is_dodging and input_dir != Vector2.ZERO and Input.is_action_just_pressed("dodge"):
		_dodge_dir = input_dir.normalized()
		_dodge_time = dodge_duration
		is_dodging = true

	if is_dodging:
		_update_dodge(delta)
	if not is_dodging:
		velocity = input_dir * max_speed * (drag_speed_mult if dragging else 1.0)
		if hands_free and Input.is_action_pressed("shoot"):
			_try_shoot()

	move_and_slide()
	_update_camera(delta, to_mouse)
	gun.rotation = _aim_dir.angle()
	gun.visible = hands_free and not is_dodging and not are_weapons_locked()
	body.modulate.a = 0.4 if is_invulnerable else 1.0


func _update_dodge(delta: float) -> void:
	if _dodge_time <= 0.0001:
		is_dodging = false
		is_invulnerable = false
		return
	is_invulnerable = 1.0 - _dodge_time / dodge_duration < dodge_air_share
	velocity = _dodge_dir * max_speed * (dodge_air_speed_mult if is_invulnerable else dodge_ground_speed_mult)
	_dodge_time -= delta


func _try_shoot() -> void:
	if _fire_cd > 0.0 or are_weapons_locked():
		return
	_fire_cd = 1.0 / fire_rate
	_shake = shake_strength
	for i in pellets:
		var bullet := BULLET_SCENE.instantiate() as Bullet
		var angle := deg_to_rad(randf_range(-0.5, 0.5) * spread_degrees)
		bullet.direction = _aim_dir.rotated(angle)
		bullet.speed *= randf_range(0.85, 1.0)
		bullet.position = position + _aim_dir * 14.0
		add_sibling(bullet)


func _update_camera(delta: float, to_mouse: Vector2) -> void:
	# Chase where the player was `camera_delay` seconds ago.
	_camera_trail.append(global_position)
	while _camera_trail.size() > roundi(camera_delay * Engine.physics_ticks_per_second) + 1:
		_camera_trail.pop_front()
	camera.global_position = camera.global_position.lerp(_camera_trail[0], 1.0 - exp(-camera_catch_up_speed * delta))

	# Lean a little toward the mouse, plus a short shake after a shot.
	var lean := (to_mouse * camera_look_ahead).limit_length(camera_max_offset)
	_camera_lean = _camera_lean.lerp(lean, 1.0 - exp(-8.0 * delta))
	_shake *= exp(-18.0 * delta)
	camera.offset = _camera_lean + Vector2.from_angle(randf() * TAU) * _shake


# --- Using things --------------------------------------------------------------
# Anything in the "interactable" group can be used with E. It needs:
#   get_prompt() -> String   text to show ("" = can't be used now)
#   interact(player) -> void

func _interact() -> void:
	if driving:
		stop_driving()
		return
	if dragging:
		release_drag()
		return
	var target := _get_nearest_interactable()
	if target:
		target.call("interact", self)


func _get_nearest_interactable() -> Node2D:
	var best: Node2D = null
	var best_dist := interact_range
	for node: Node2D in get_tree().get_nodes_in_group("interactable"):
		var dist := global_position.distance_to(node.global_position)
		if dist < best_dist and node.call("get_prompt") != "":
			best = node
			best_dist = dist
	return best


## What E would do right now, for the HUD. Empty when nothing is near.
func get_prompt() -> String:
	if input_locked:
		return ""
	if dragging:
		return "Let go"
	if driving:
		return "Get out     Left click  Lift     Right click  Put down"
	var target := _get_nearest_interactable()
	return target.call("get_prompt") if target else ""


func start_drag(pallet: Pallet) -> void:
	dragging = pallet
	pallet.holder = self
	add_collision_exception_with(pallet)


func release_drag() -> void:
	remove_collision_exception_with(dragging)
	dragging.holder = null
	dragging = null


func start_driving(forklift: Forklift) -> void:
	driving = forklift
	velocity = Vector2.ZERO
	_shape.set_deferred("disabled", true)
	body.hide()
	gun.hide()


func stop_driving() -> void:
	var spot := driving.get_exit_spot(_shape.shape)
	if spot == Vector2.INF:
		return # boxed in on every side
	driving = null
	global_position = spot
	_shape.set_deferred("disabled", false)
	body.show()


func lock_input() -> void:
	input_locked = true


func unlock_input() -> void:
	input_locked = false
	# Ignore E briefly, so the key press that closed a menu doesn't reopen it.
	_interact_ignore_until = Engine.get_physics_frames() + 10


# --- Safe zones ----------------------------------------------------------------

func enter_safe_zone() -> void:
	_safe_zone_count += 1


func exit_safe_zone() -> void:
	_safe_zone_count -= 1


func are_weapons_locked() -> bool:
	return _safe_zone_count > 0
