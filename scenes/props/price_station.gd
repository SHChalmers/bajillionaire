class_name PriceStation
extends StaticBody2D
## Press E to see what every kind of goods costs on every planet.

## Shows what this planet makes or uses per minute. Only for balancing: turn it
## off before players see it.
const SHOW_NET_PER_MINUTE := true

const CHEAPEST_COLOR := Color(0.35, 0.95, 0.55)
const PRICIEST_COLOR := Color(1.0, 0.6, 0.2)

var market: Market ## set by World on landing
var planet: Planet ## set by World on landing


func get_prompt() -> String:
	return "Check prices"


func interact(player: Player) -> void:
	var columns := 2 + market.planets.size() + (1 if SHOW_NET_PER_MINUTE else 0)
	var menu := Menu.open(player, "Galactic prices", columns, _fill_menu)
	market.changed.connect(menu.refresh)


func _fill_menu(menu: Menu) -> void:
	menu.info.text = "You are on %s.   Green = cheapest to buy, orange = pays the most, * = none in stock" % planet.display_name
	menu.add_text("")
	menu.add_text("")
	for other in market.planets:
		menu.add_text(other.display_name, other.color.lightened(0.3))
	if SHOW_NET_PER_MINUTE:
		menu.add_text("Net/min here")

	for goods in market.goods_list:
		# You can only buy where there is stock, but you can sell anywhere.
		var highest := 0
		var lowest := 0 # stays 0 if it's sold out everywhere
		for other in market.planets:
			var price := market.get_price(other, goods)
			highest = maxi(highest, price)
			if market.get_stock(other, goods) > 0 and (lowest == 0 or price < lowest):
				lowest = price
		menu.add_block(goods.color)
		menu.add_text(goods.display_name)
		for other in market.planets:
			var price := market.get_price(other, goods)
			var in_stock := market.get_stock(other, goods) > 0
			var color := Color.WHITE
			if price == highest:
				color = PRICIEST_COLOR
			elif in_stock and price == lowest:
				color = CHEAPEST_COLOR
			menu.add_text("$%d%s" % [price, "" if in_stock else "*"], color)
		if SHOW_NET_PER_MINUTE:
			menu.add_text("%+.1f" % market.get_net_per_minute(planet, goods))
