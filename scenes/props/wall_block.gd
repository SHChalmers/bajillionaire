@tool
class_name WallBlock
extends StaticBody2D
## A solid block drawn in 3/4 view (Pokémon-style angle): you see its top
## face and the front face that points toward the camera.
##
## Placing: drag wall_block.tscn into the level's `Objects` node, move it,
##   and set `size` / `height` in the Inspector. It draws in the editor too.
## `size` is the footprint on the ground; that's what collides.
## `height` is how tall it looks: the top face is drawn that far up.
## The origin is the footprint's center, so with y-sorting the player is
##   drawn behind it when standing above and in front when below.
## Art: add a child Sprite2D named "Sprite" and the placeholder stops
##   drawing. For whole rooms of walls, a TileMapLayer is usually nicer
##   (see docs/CUSTOMIZING.md).

@export var size := Vector2(80, 60):
	set(value):
		size = value
		_sync_shape()
		queue_redraw()
@export var height := 64.0:
	set(value):
		height = value
		queue_redraw()
@export var color := Color(0.32, 0.34, 0.44):
	set(value):
		color = value
		queue_redraw()


func _ready() -> void:
	_sync_shape()


func _sync_shape() -> void:
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision and collision.shape is RectangleShape2D:
		(collision.shape as RectangleShape2D).size = size


func _draw() -> void:
	if has_node("Sprite"):
		return
	var half := size / 2.0
	var top_face := Rect2(-half.x, -half.y - height, size.x, size.y)
	var front_face := Rect2(-half.x, half.y - height, size.x, height)

	# Soft contact shadow on the floor just below the front edge.
	draw_rect(Rect2(-half.x, half.y, size.x, 8.0), Color(0, 0, 0, 0.25))
	draw_rect(front_face, color.darkened(0.35))
	draw_rect(top_face, color)
	# Edge highlights so the shape reads clearly.
	draw_line(Vector2(-half.x, half.y - height), Vector2(half.x, half.y - height), color.lightened(0.25), 2.0)
	draw_rect(Rect2(top_face.position, Vector2(size.x, size.y + height)), color.darkened(0.55), false, 2.0)
