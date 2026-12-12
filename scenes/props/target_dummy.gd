@tool
extends StaticBody2D
## Shoot-me target for testing combat feel, drawn standing up in 3/4 view.
## Origin is at the base of the post; the collision is a small footprint.
## Flashes and wobbles when hit, breaks at 0 HP and respawns after a moment.
## Art: add a child Sprite2D named "Sprite" (base of the post at (0, 0));
##   the placeholder stops drawing and the sprite flashes when hit.

@export var max_hp := 100
@export var respawn_time := 2.0
@export var target_radius := 18.0
@export var target_height := 30.0 ## center of the target above the ground
@export var color := Color(0.9, 0.45, 0.35)

var hp := 0
var _flash := 0.0
var _wobble := Vector2.ZERO
var _respawn := 0.0
var _broken := false


func _ready() -> void:
	hp = max_hp


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_flash = maxf(_flash - delta, 0.0)
	_wobble = _wobble.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	if _broken:
		_respawn -= delta
		if _respawn <= 0.0:
			_broken = false
			hp = max_hp
			set_deferred("collision_layer", 4)
	var sprite := get_node_or_null("Sprite") as CanvasItem
	if sprite:
		sprite.visible = not _broken
		sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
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
	if has_node("Sprite"):
		if not _broken:
			_draw_hp_bar()
		return

	# Ground shadow.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, target_radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Post.
	draw_line(Vector2.ZERO, Vector2(0, -target_height), Color(0.45, 0.35, 0.3), 5.0)

	if _broken:
		draw_arc(Vector2(0, -target_height), target_radius, 0.0, TAU, 32, Color(1, 1, 1, 0.15), 2.0)
		return

	var center := Vector2(0, -target_height) + _wobble
	var c := Color.WHITE if _flash > 0.0 else color
	draw_circle(center, target_radius, c)
	draw_circle(center, target_radius * 0.6, c.darkened(0.25))
	draw_circle(center, target_radius * 0.22, Color.WHITE)

	_draw_hp_bar()


func _draw_hp_bar() -> void:
	var w := target_radius * 2.0
	var top := Vector2(-target_radius, -target_height - target_radius - 12.0)
	draw_rect(Rect2(top, Vector2(w, 5)), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(top, Vector2(w * float(hp) / max_hp, 5)), Color(0.4, 1.0, 0.4))
