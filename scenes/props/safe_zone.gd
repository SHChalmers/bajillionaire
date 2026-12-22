@tool
extends Area2D
## Players inside can't fire their weapons. Set `size` in the Inspector.

@export var size := Vector2(300, 220):
	set(value):
		size = value
		_sync()


func _ready() -> void:
	_sync()
	if not Engine.is_editor_hint():
		body_entered.connect(func(player: Player) -> void: player.enter_safe_zone())
		body_exited.connect(func(player: Player) -> void: player.exit_safe_zone())


func _sync() -> void:
	if not is_node_ready():
		return
	($CollisionShape2D.shape as RectangleShape2D).size = size
	var body: ColorRect = $Body
	body.position = -size / 2.0
	body.size = size
