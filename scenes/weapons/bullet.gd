class_name Bullet
extends Area2D
## A simple straight-flying bullet. Hits walls (layer 1) and targets (layer 3).

@export var speed := 900.0
@export var damage := 10
@export var lifetime := 1.5
@export var radius := 5.0
@export var color := Color(1.0, 0.85, 0.3)

var direction := Vector2.RIGHT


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
	draw_circle(Vector2.ZERO, radius + 3.0, Color(color, 0.25))
	draw_circle(Vector2.ZERO, radius, color)
