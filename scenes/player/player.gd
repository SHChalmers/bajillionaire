class_name Player
extends CharacterBody2D
## Top-down player: smooth WASD movement, mouse aim, dodge roll with
## invulnerability frames, and a simple gun. Drawn with shapes for now.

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

@export_group("Look")
@export var radius := 16.0
@export var color := Color(0.35, 0.7, 1.0)
@export var camera_look_ahead := 0.2 ## how far the camera leans toward the mouse
@export var camera_max_offset := 140.0

var is_dodging := false
var is_invulnerable := false
var weapons_locked := false

var _aim_dir := Vector2.RIGHT
var _dodge_dir := Vector2.ZERO
var _dodge_time := 0.0
var _dodge_cd := 0.0
var _fire_cd := 0.0
var _safe_zone_count := 0
var _locked_flash := 0.0

@onready var camera: Camera2D = $Camera2D


func _physics_process(delta: float) -> void:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length() > 1.0:
		_aim_dir = to_mouse.normalized()

	_dodge_cd = maxf(_dodge_cd - delta, 0.0)
	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_locked_flash = maxf(_locked_flash - delta, 0.0)

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if is_dodging:
		_update_dodge(delta)
	else:
		if Input.is_action_just_pressed("dodge") and _dodge_cd <= 0.0:
			_start_dodge(input_dir)
		elif input_dir != Vector2.ZERO:
			velocity = velocity.move_toward(input_dir * max_speed, acceleration * delta)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

		if Input.is_action_pressed("shoot"):
			_try_shoot()

	move_and_slide()
	_update_camera(delta, to_mouse)
	queue_redraw()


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
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position + _aim_dir * (radius + 8.0)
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

	# Shadow, body, outline.
	draw_circle(Vector2(0, 5), radius, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, radius, body_color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, body_color.darkened(0.5), 2.0)

	# Gun barrel pointing at the mouse.
	var gun_color := Color(0.9, 0.9, 0.9)
	if weapons_locked:
		gun_color = Color(1.0, 0.3, 0.3) if _locked_flash > 0.0 else Color(0.5, 0.5, 0.5)
	draw_line(_aim_dir * (radius * 0.4), _aim_dir * (radius + 10.0), gun_color, 5.0)

	# Dodge cooldown ring.
	if _dodge_cd > 0.0:
		var t := 1.0 - _dodge_cd / dodge_cooldown
		draw_arc(Vector2.ZERO, radius + 5.0, -PI / 2.0, -PI / 2.0 + TAU * t, 24, Color(1, 1, 1, 0.5), 2.0)
