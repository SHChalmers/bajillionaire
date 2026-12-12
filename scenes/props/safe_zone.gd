@tool
extends Area2D
## A "violence regulated" area, like a planet's market district.
## Players inside can't fire their weapons.
##
## Placing: drag safe_zone.tscn into the level (NOT under `Objects`, since it
##   is a floor marking and should draw under everything). Set `size`.

@export var size := Vector2(300, 220):
	set(value):
		size = value
		_sync_shape()
		queue_redraw()
@export var title := "PLANET MARKET":
	set(value):
		title = value
		queue_redraw()
@export var subtitle := "Weapons locked":
	set(value):
		subtitle = value
		queue_redraw()
@export var color := Color(0.3, 0.9, 0.6):
	set(value):
		color = value
		queue_redraw()


func _ready() -> void:
	_sync_shape()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _sync_shape() -> void:
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision and collision.shape is RectangleShape2D:
		(collision.shape as RectangleShape2D).size = size


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("enter_safe_zone"):
		body.call("enter_safe_zone")


func _on_body_exited(body: Node2D) -> void:
	if body.has_method("exit_safe_zone"):
		body.call("exit_safe_zone")


func _draw() -> void:
	var rect := Rect2(-size / 2.0, size)
	draw_rect(rect, Color(color, 0.1))
	draw_rect(rect, Color(color, 0.6), false, 2.0)
	var font := ThemeDB.fallback_font
	var top := rect.position + Vector2(0, rect.size.y - 34)
	draw_string(font, top, title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color(color, 0.9))
	draw_string(font, top + Vector2(0, 20), subtitle, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color(color, 0.7))
