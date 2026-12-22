extends StaticBody2D
## Target for testing guns. Flashes when hit, breaks at 0 HP, then comes back.

@export var max_hp := 100
@export var respawn_time := 2.0

@onready var hp := max_hp
@onready var body: CanvasItem = $Body


func take_hit(damage: int) -> void:
	if hp <= 0:
		return
	hp -= damage
	if hp <= 0:
		body.hide()
		set_deferred("collision_layer", 0)
		await get_tree().create_timer(respawn_time).timeout
		hp = max_hp
		body.show()
		collision_layer = 4
	else:
		body.modulate = Color(3, 3, 3)
		await get_tree().create_timer(0.08).timeout
		body.modulate = Color.WHITE
