class_name Shop
extends StaticBody2D
## Press E to trade. Bought pallets appear on the yellow pad; to sell pallets,
## drag them onto the pad first. The planet's stock sets what's available and
## what it costs (see Market).

const PALLET_SCENE := preload("res://scenes/props/pallet.tscn")
## Bought pallets are lined up on the pad in this many columns and rows.
const PAD_SLOTS := Vector2i(3, 2)

@export var shop_name := "Market"

var market: Market ## set by World on landing
var planet: Planet ## set by World on landing

@onready var pad: Control = $Pad


func get_prompt() -> String:
	return "Trade at %s" % shop_name


func interact(player: Player) -> void:
	var menu := Menu.open(player, "%s, %s" % [shop_name, planet.display_name], 6, _fill_menu.bind(player))
	market.changed.connect(menu.refresh)


func _fill_menu(menu: Menu, player: Player) -> void:
	menu.info.text = "Your money: $%d\nTo sell, drag pallets onto the yellow pad." % player.money
	for header: String in ["", "", "In stock", "", "On pad", ""]:
		menu.add_text(header)
	for goods in market.goods_list:
		var stock := market.get_stock(planet, goods)
		var price := market.get_price(planet, goods)
		var value := market.get_sell_price(planet, goods)
		var on_pad := _get_pallets_on_pad(goods).size()
		var has_room := market.has_room(planet, goods)
		menu.add_block(goods.color)
		menu.add_text(goods.display_name)
		menu.add_text(str(stock))
		menu.add_button("Buy $%d" % price if stock > 0 else "None left", stock > 0 and player.money >= price, _buy.bind(goods, price, player))
		menu.add_text(str(on_pad) if on_pad > 0 else "")
		menu.add_button("Sell $%d" % value if has_room else "Full", on_pad > 0 and has_room, _sell.bind(goods, value, player))


# Both check that the price is still the one on the button: stock can change
# between the menu being drawn and the click.

func _buy(goods: Goods, price: int, player: Player) -> String:
	if market.get_stock(planet, goods) == 0 or market.get_price(planet, goods) != price:
		return "The price just changed."
	var slot := _get_free_slot()
	if slot == Vector2.INF:
		return "The pad is full. Move some pallets first."
	player.money -= price
	market.add_stock(planet, goods, -1)
	var pallet := PALLET_SCENE.instantiate() as Pallet
	pallet.goods = goods
	add_sibling(pallet)
	pallet.global_position = slot
	return "Bought %s for $%d." % [goods.display_name, price]


func _sell(goods: Goods, value: int, player: Player) -> String:
	var pallets := _get_pallets_on_pad(goods)
	if pallets.is_empty() or not market.has_room(planet, goods) or market.get_sell_price(planet, goods) != value:
		return "The price just changed."
	pallets[0].free()
	player.money += value
	market.add_stock(planet, goods, 1)
	return "Sold %s for $%d." % [goods.display_name, value]


func _get_pallets_on_pad(goods: Goods) -> Array[Pallet]:
	var pallets: Array[Pallet] = []
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		if pallet.goods == goods and not pallet.holder and pad.get_global_rect().has_point(pallet.global_position):
			pallets.append(pallet)
	return pallets


## A spot on the pad that no pallet overlaps, or Vector2.INF if there is none.
func _get_free_slot() -> Vector2:
	var area := pad.get_global_rect()
	var pallets := get_tree().get_nodes_in_group("pallet")
	for y in PAD_SLOTS.y:
		for x in PAD_SLOTS.x:
			var slot := area.position + area.size * (Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(PAD_SLOTS)
			var is_free := func(pallet: Pallet) -> bool:
				var gap := (pallet.global_position - slot).abs()
				return gap.x >= 44.0 or gap.y >= 30.0
			if pallets.all(is_free):
				return slot
	return Vector2.INF
