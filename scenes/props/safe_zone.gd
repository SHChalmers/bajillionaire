extends Area2D
## A "violence regulated" area, like a planet's market district.
## Players inside can't fire their weapons.

@export var size := Vector2(300, 220)
@export var title := "PLANET MARKET"
@export var subtitle := "Weapons locked"
@export var color := Color(0.3, 0.9, 0.6)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 # players
	monitorable = false
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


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
	var top := rect.position + Vector2(0, 26)
	draw_string(font, top, title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color(color, 0.9))
	draw_string(font, top + Vector2(0, 20), subtitle, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color(color, 0.7))
