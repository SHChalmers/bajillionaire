@tool
class_name WallBlock
extends StaticBody2D
## A solid block. `size` is the footprint you bump into, `height` is how far
## it stands up on screen. Both update live in the editor.

@export var size := Vector2(80, 60):
	set(value):
		size = value
		_sync()
@export var height := 64.0:
	set(value):
		height = value
		_sync()
@export var color := Color(0.32, 0.34, 0.44):
	set(value):
		color = value
		_sync()


func _ready() -> void:
	_sync()


func _sync() -> void:
	if not is_node_ready():
		return
	($CollisionShape2D.shape as RectangleShape2D).size = size
	var body: ColorRect = $Body
	body.position = -size / 2.0 - Vector2(0, height)
	body.size = size + Vector2(0, height)
	body.color = color
