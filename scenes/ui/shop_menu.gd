class_name ShopMenu
extends CanvasLayer
## Buy menu that pops up when you use a shop. Lists the shop's goods with
## price and a Buy button. Close with E, Esc or the Close button.
##
## The layout lives in shop_menu.tscn, so you can restyle it in the editor
## (fonts, colors, a Theme, a background texture...). Rows are built here.

signal closed

var shop: Shop
var player: Player

@onready var title_label: Label = %Title
@onready var money_label: Label = %Money
@onready var rows: VBoxContainer = %Rows
@onready var message_label: Label = %Message
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	close_button.pressed.connect(close)
	close_button.focus_mode = Control.FOCUS_NONE


## Call after adding the menu to the scene tree.
func open(p_shop: Shop, p_player: Player) -> void:
	shop = p_shop
	player = p_player
	title_label.text = shop.shop_name
	message_label.text = ""
	_rebuild()


func close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _rebuild() -> void:
	for child in rows.get_children():
		child.queue_free()

	var blocked := shop.is_delivery_blocked()
	for goods in shop.get_stock():
		rows.add_child(_make_row(goods, blocked))

	money_label.text = "Your money: $%d" % player.money
	if blocked and message_label.text == "":
		message_label.text = "Delivery spot is full. Move the pallet first."


func _make_row(goods: Goods, blocked: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	# Icon if the goods has one, otherwise a color swatch.
	if goods.icon:
		var icon := TextureRect.new()
		icon.texture = goods.icon
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
	else:
		var swatch := ColorRect.new()
		swatch.color = goods.color
		swatch.custom_minimum_size = Vector2(32, 32)
		row.add_child(swatch)

	var name_box := VBoxContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.add_theme_constant_override("separation", 0)
	var name_label := Label.new()
	name_label.text = goods.display_name
	name_box.add_child(name_label)
	if goods.description != "":
		var desc := Label.new()
		desc.text = goods.description
		desc.add_theme_font_size_override("font_size", 12)
		desc.modulate = Color(1, 1, 1, 0.6)
		name_box.add_child(desc)
	row.add_child(name_box)

	var price_label := Label.new()
	price_label.text = "$%d" % goods.price
	price_label.custom_minimum_size = Vector2(70, 0)
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	row.add_child(price_label)

	var buy := Button.new()
	buy.text = "Buy"
	buy.custom_minimum_size = Vector2(70, 0)
	buy.focus_mode = Control.FOCUS_NONE # so Space (dodge) can't press it
	buy.disabled = blocked or player.money < goods.price
	buy.pressed.connect(_on_buy_pressed.bind(goods))
	row.add_child(buy)

	return row


func _on_buy_pressed(goods: Goods) -> void:
	message_label.text = shop.buy(goods, player)
	_rebuild()
