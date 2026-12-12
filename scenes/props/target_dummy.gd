extends StaticBody2D
## Shoot-me target for testing combat feel. Flashes and wobbles when hit,
## breaks at 0 HP and respawns after a moment.

@export var max_hp := 100
@export var respawn_time := 2.0
@export var radius := 22.0
@export var color := Color(0.9, 0.45, 0.35)

var hp := 0
var _flash := 0.0
var _wobble := Vector2.ZERO
var _respawn := 0.0
var _broken := false


func _ready() -> void:
	hp = max_hp


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_wobble = _wobble.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	if _broken:
		_respawn -= delta
		if _respawn <= 0.0:
			_broken = false
			hp = max_hp
			set_deferred("collision_layer", 4)
	queue_redraw()


func take_hit(damage: int, from_dir: Vector2) -> void:
	if _broken:
		return
	hp -= damage
	_flash = 0.08
	_wobble = from_dir * 6.0
	if hp <= 0:
		_broken = true
		_respawn = respawn_time
		set_deferred("collision_layer", 0)


func _draw() -> void:
	if _broken:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(1, 1, 1, 0.15), 2.0)
		return
	var c := Color.WHITE if _flash > 0.0 else color
	draw_circle(Vector2(0, 6), radius, Color(0, 0, 0, 0.3))
	draw_circle(_wobble, radius, c)
	draw_circle(_wobble, radius * 0.55, c.darkened(0.25))
	draw_circle(_wobble, radius * 0.2, Color.WHITE)
	# HP bar
	var w := radius * 2.0
	var top := Vector2(-radius, -radius - 12.0)
	draw_rect(Rect2(top, Vector2(w, 5)), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(top, Vector2(w * float(hp) / max_hp, 5)), Color(0.4, 1.0, 0.4))
