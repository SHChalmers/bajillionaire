class_name Bullet
extends Area2D
## A straight-flying bullet in 3/4 view. Its position is on the GROUND
## (that's what collides and y-sorts); it's drawn `height` pixels up, with
## a small shadow on the floor underneath. Hits walls (layer 1) and
## targets (layer 3).

@export var speed := 1800.0
@export var damage := 10
@export var lifetime := 1.5
@export var radius := 5.0
@export var color := Color(0.666, 0.476, 0.253, 1.0)

var direction := Vector2.RIGHT
var height := 22.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_hit"):
		body.call("take_hit", damage, direction)
	queue_free()


func _draw() -> void:
	# Shadow on the floor.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# The bullet itself, at hand height.
	var at := Vector2(0, -height)
	draw_circle(at, radius + 3.0, Color(color, 0.25))
	draw_circle(at, radius, color)
