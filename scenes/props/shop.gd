@tool
class_name Shop
extends StaticBody2D
## A market stall. Stand in front of the counter and press E to open the buy
## menu. Bought pallets are delivered to the marked spot next to the stall;
## only one pallet can wait there at a time.
##
## Placing: drag shop.tscn into the level's `Objects` node and move it.
## Stock: set `stock` in the Inspector (drag .tres files from data/goods/).
##   Leave it empty to sell every goods type in data/goods/.
## Art: add a child Sprite2D (or AnimatedSprite2D) named "Sprite" and the
##   placeholder stall stops drawing. The origin is the counter's footprint
##   center, so line the sprite up with that.
## Collision: edit `counter_size`; the collision box follows it.

const PALLET_SCENE := preload("res://scenes/props/pallet.tscn")
const MENU_SCENE := preload("res://scenes/ui/shop_menu.tscn")
const GOODS_FOLDER := "res://data/goods/"

@export var shop_name := "GOODS MARKET"
@export var stock: Array[Goods] = []
@export var counter_size := Vector2(140, 36):
	set(value):
		counter_size = value
		_sync_shape()
		queue_redraw()
@export var counter_height := 34.0:
	set(value):
		counter_height = value
		queue_redraw()
## Where bought pallets appear, relative to the counter.
@export var delivery_offset := Vector2(120, 70):
	set(value):
		delivery_offset = value
		queue_redraw()
@export var color := Color(0.25, 0.55, 0.75):
	set(value):
		color = value
		queue_redraw()

var _menu: ShopMenu = null
var _default_stock: Array[Goods] = []
var _message := ""
var _message_time := 0.0


func _ready() -> void:
	_sync_shape()
	if Engine.is_editor_hint():
		return
	add_to_group("interactable")


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _message_time > 0.0:
		_message_time -= delta
		queue_redraw()


func _sync_shape() -> void:
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision and collision.shape is RectangleShape2D:
		(collision.shape as RectangleShape2D).size = counter_size


# --- Buying ------------------------------------------------------------------

## The goods this shop sells: its `stock`, or everything in data/goods/.
func get_stock() -> Array[Goods]:
	if not stock.is_empty():
		return stock
	if _default_stock.is_empty():
		for file in ResourceLoader.list_directory(GOODS_FOLDER):
			if not (file.ends_with(".tres") or file.ends_with(".res")):
				continue
			var goods := load(GOODS_FOLDER + file) as Goods
			if goods:
				_default_stock.append(goods)
	return _default_stock


## Tries to buy one pallet. Returns a message to show the player.
func buy(goods: Goods, player: Player) -> String:
	if is_delivery_blocked():
		return "Delivery spot is full. Move the pallet first."
	if not player.try_spend(goods.price):
		return "You need $%d for %s." % [goods.price, goods.display_name]
	var pallet := PALLET_SCENE.instantiate() as Pallet
	pallet.goods = goods
	get_parent().add_child(pallet)
	pallet.global_position = _delivery_global()
	_say("Thanks! Enjoy your %s." % goods.display_name)
	return "Bought %s. It's on the delivery spot." % goods.display_name


func is_delivery_blocked() -> bool:
	for node in get_tree().get_nodes_in_group("interactable"):
		if node is Pallet and (node as Pallet).global_position.distance_to(_delivery_global()) < 34.0:
			return true
	return false


func _delivery_global() -> Vector2:
	return global_position + delivery_offset


func _say(text: String) -> void:
	_message = text
	_message_time = 2.0
	queue_redraw()


# --- Interactable --------------------------------------------------------------

func get_interact_position() -> Vector2:
	# Stand in front of the counter (below it on screen).
	return global_position + Vector2(0, counter_size.y / 2.0 + 14.0)


func get_interact_prompt(_player: Node) -> String:
	return "Shop at %s" % shop_name


func interact(player: Node) -> void:
	if _menu:
		return
	var p := player as Player
	_menu = MENU_SCENE.instantiate() as ShopMenu
	get_tree().current_scene.add_child(_menu)
	_menu.open(self, p)
	_menu.closed.connect(_on_menu_closed.bind(p))
	p.lock_input()


func _on_menu_closed(player: Player) -> void:
	_menu = null
	if is_instance_valid(player):
		player.unlock_input()


# --- Drawing -------------------------------------------------------------------

func _draw() -> void:
	var half := counter_size / 2.0
	var font := ThemeDB.fallback_font

	# Delivery spot marking on the floor (always drawn, even with a sprite).
	var spot := Rect2(delivery_offset - Vector2(28, 20), Vector2(56, 40))
	draw_rect(spot, Color(1, 0.85, 0.3, 0.08))
	draw_rect(spot, Color(1, 0.85, 0.3, 0.5), false, 2.0)
	draw_string(font, spot.position + Vector2(0, spot.size.y + 14), "DELIVERY", HORIZONTAL_ALIGNMENT_CENTER, spot.size.x, 11, Color(1, 0.85, 0.3, 0.6))

	var awning_y := -half.y - counter_height - 60.0
	if not has_node("Sprite"):
		_draw_placeholder_stall(half, awning_y, font)

	# Short speech message after buying.
	if _message_time > 0.0:
		var a := clampf(_message_time, 0.0, 1.0)
		draw_string(font, Vector2(-half.x - 60, awning_y - 46.0), _message, HORIZONTAL_ALIGNMENT_CENTER, counter_size.x + 120, 14, Color(1, 1, 1, a))


func _draw_placeholder_stall(half: Vector2, awning_y: float, font: Font) -> void:
	# Shopkeeper standing behind the counter.
	var keeper := Vector2(0, -half.y - 4.0)
	draw_rect(Rect2(keeper + Vector2(-12, -38), Vector2(24, 34)), Color(0.85, 0.6, 0.35))
	draw_circle(keeper + Vector2(0, -44), 12, Color(0.95, 0.75, 0.55))
	draw_circle(keeper + Vector2(-4, -44), 2, Color(0.1, 0.1, 0.15))
	draw_circle(keeper + Vector2(4, -44), 2, Color(0.1, 0.1, 0.15))

	# Awning posts and striped awning.
	var post_color := color.darkened(0.4)
	draw_line(Vector2(-half.x + 4, half.y - counter_height), Vector2(-half.x + 4, awning_y), post_color, 4.0)
	draw_line(Vector2(half.x - 4, half.y - counter_height), Vector2(half.x - 4, awning_y), post_color, 4.0)
	var stripes := 7
	var stripe_w := (counter_size.x + 16.0) / stripes
	for i in stripes:
		var c := color if i % 2 == 0 else Color(0.95, 0.95, 0.9)
		draw_rect(Rect2(-half.x - 8.0 + i * stripe_w, awning_y - 18.0, stripe_w, 18.0), c)
	draw_string(font, Vector2(-half.x - 20, awning_y - 24.0), shop_name, HORIZONTAL_ALIGNMENT_CENTER, counter_size.x + 40, 16, Color(1, 1, 1, 0.9))

	# Counter: front face + top.
	var front := Rect2(-half.x, half.y - counter_height, counter_size.x, counter_height)
	var top := Rect2(-half.x, -half.y - counter_height, counter_size.x, counter_size.y)
	draw_rect(Rect2(-half.x, half.y, counter_size.x, 6.0), Color(0, 0, 0, 0.25))
	draw_rect(front, Color(0.5, 0.36, 0.24))
	draw_rect(top, Color(0.66, 0.5, 0.34))
