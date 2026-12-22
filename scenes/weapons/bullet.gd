class_name Bullet
extends Area2D
## Flies straight and disappears on the first thing it hits. Its position is
## on the ground; the block is placed higher up, at gun height.

@export var speed := 1800.0
@export var damage := 8
@export var lifetime := 0.35 ## seconds; sets the range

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
		body.call("take_hit", damage)
	queue_free()
