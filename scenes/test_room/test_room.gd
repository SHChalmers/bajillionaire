@tool
extends Node2D
## Test room in 3/4 view (angled like Pokémon, not straight down).
##
## Everything is placed in the editor now:
##   - The floor is drawn from `floor_rect` (later: a TileMapLayer).
##   - Floor markings like the SafeZone sit directly under this node.
##   - Everything that stands up (walls, shops, player, dummies, pallets,
##     bullets) goes under `Objects`, which has Y-sort on: whatever is lower
##     on screen is drawn in front.
## See docs/CUSTOMIZING.md for how to add your own walls, shops and art.

@export var floor_rect := Rect2(-800, -500, 1600, 1000):
	set(value):
		floor_rect = value
		queue_redraw()
@export var floor_color := Color(0.11, 0.12, 0.16):
	set(value):
		floor_color = value
		queue_redraw()
@export var grid_size := 64.0

const GRID_COLOR := Color(1, 1, 1, 0.04)

var _status: Label
var _money: Label
var _prompt: Label

@onready var objects: Node2D = $Objects
@onready var player: Player = $Objects/Player


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_build_hud()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if Input.is_action_just_pressed("restart") and not player.input_locked:
		get_tree().reload_current_scene()
		return
	var lines: PackedStringArray = [
		"Speed: %d" % int(player.velocity.length()),
		"Dodge: %s" % ("ready" if player.get_dodge_ready() else "..."),
		"Weapons: %s" % ("LOCKED (safe zone)" if player.weapons_locked else "free"),
		"FPS: %d" % Engine.get_frames_per_second(),
	]
	_status.text = "\n".join(lines)
	_money.text = "$%d" % player.money
	if player.dragging:
		_money.text += "   (dragging %s)" % player.dragging.call("get_goods_name")

	# "Press E" prompt, centered near the bottom of the screen.
	_prompt.text = player.get_interact_prompt()
	_prompt.visible = _prompt.text != ""
	var screen := get_viewport().get_visible_rect().size
	_prompt.position = Vector2(0, screen.y - 90.0)
	_prompt.size.x = screen.x


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var controls := Label.new()
	controls.text = "WASD move   ·   Mouse aim   ·   Left click shoot   ·   Space / right click dodge   ·   E use / grab   ·   R restart"
	controls.position = Vector2(16, 12)
	controls.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	layer.add_child(controls)

	_status = Label.new()
	_status.position = Vector2(16, 40)
	_status.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0, 0.85))
	layer.add_child(_status)

	_money = Label.new()
	_money.position = Vector2(16, 142)
	_money.add_theme_font_size_override("font_size", 26)
	_money.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	layer.add_child(_money)

	_prompt = Label.new()
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 20)
	_prompt.add_theme_color_override("font_color", Color.WHITE)
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 6)
	layer.add_child(_prompt)


func _draw() -> void:
	draw_rect(floor_rect, floor_color)
	var x := floor_rect.position.x
	while x <= floor_rect.end.x:
		draw_line(Vector2(x, floor_rect.position.y), Vector2(x, floor_rect.end.y), GRID_COLOR)
		x += grid_size
	var y := floor_rect.position.y
	while y <= floor_rect.end.y:
		draw_line(Vector2(floor_rect.position.x, y), Vector2(floor_rect.end.x, y), GRID_COLOR)
		y += grid_size
