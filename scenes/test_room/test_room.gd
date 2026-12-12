extends Node2D
## Test room: walls, a few pillars for cover, a floor grid, and a small HUD.
## Walls are built from rectangles in code so the room is easy to tweak here.
## Real levels can later use a TileMapLayer instead.

const ROOM := Rect2(-800, -500, 1600, 1000)
const WALL := 40.0
const GRID := 64.0

const FLOOR_COLOR := Color(0.11, 0.12, 0.16)
const GRID_COLOR := Color(1, 1, 1, 0.04)
const WALL_COLOR := Color(0.28, 0.3, 0.38)

var pillars: Array[Rect2] = [
	Rect2(-140, -240, 80, 80),
	Rect2(180, 160, 160, 50),
	Rect2(-420, 200, 60, 180),
	Rect2(460, -320, 70, 70),
	Rect2(40, -60, 50, 50),
]

var _wall_rects: Array[Rect2] = []
var _status: Label

@onready var player: Player = $Player


func _ready() -> void:
	_wall_rects = [
		Rect2(ROOM.position.x - WALL, ROOM.position.y - WALL, ROOM.size.x + WALL * 2.0, WALL), # top
		Rect2(ROOM.position.x - WALL, ROOM.end.y, ROOM.size.x + WALL * 2.0, WALL), # bottom
		Rect2(ROOM.position.x - WALL, ROOM.position.y, WALL, ROOM.size.y), # left
		Rect2(ROOM.end.x, ROOM.position.y, WALL, ROOM.size.y), # right
	]
	_wall_rects.append_array(pillars)
	for rect in _wall_rects:
		_add_solid(rect)
	_build_hud()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	var lines: PackedStringArray = [
		"Speed: %d" % int(player.velocity.length()),
		"Dodge: %s" % ("ready" if player.get_dodge_ready() else "..."),
		"Weapons: %s" % ("LOCKED (safe zone)" if player.weapons_locked else "free"),
		"FPS: %d" % Engine.get_frames_per_second(),
	]
	_status.text = "\n".join(lines)


func _add_solid(rect: Rect2) -> void:
	var body := StaticBody2D.new() # layer 1 = world
	body.position = rect.get_center()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var controls := Label.new()
	controls.text = "WASD move   ·   Mouse aim   ·   Left click shoot   ·   Space / right click dodge   ·   R restart"
	controls.position = Vector2(16, 12)
	controls.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	layer.add_child(controls)

	_status = Label.new()
	_status.position = Vector2(16, 40)
	_status.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0, 0.85))
	layer.add_child(_status)


func _draw() -> void:
	draw_rect(ROOM, FLOOR_COLOR)
	var x := ROOM.position.x
	while x <= ROOM.end.x:
		draw_line(Vector2(x, ROOM.position.y), Vector2(x, ROOM.end.y), GRID_COLOR)
		x += GRID
	var y := ROOM.position.y
	while y <= ROOM.end.y:
		draw_line(Vector2(ROOM.position.x, y), Vector2(ROOM.end.x, y), GRID_COLOR)
		y += GRID
	for rect in _wall_rects:
		draw_rect(Rect2(rect.position + Vector2(0, 6), rect.size), Color(0, 0, 0, 0.35)) # shadow
		draw_rect(rect, WALL_COLOR)
		draw_rect(rect, WALL_COLOR.lightened(0.15), false, 2.0)
