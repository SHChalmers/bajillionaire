class_name Market
extends Node
## Every planet's stock, and the prices that follow from it. An empty planet
## pays the most, a full one the least, so each sale lowers the price there and
## each purchase raises it. Stock also changes every minute on its own, by each
## planet's `net_per_minute`.

## Emitted when any planet has gained or lost a whole pallet.
signal changed

const GOODS_FOLDER := "res://data/goods/"
## Pallets of each kind a planet has room for. It won't buy more than this.
const STORAGE := 20
## Price at empty and full storage, as multiples of the goods' own price.
const PRICE_WHEN_EMPTY := 1.35
const PRICE_WHEN_FULL := 0.7

var goods_list: Array[Goods] = []
var planets: Array[Planet] = []

## planet -> goods -> pallets. Has decimals; only whole pallets can be traded.
var _stock: Dictionary[Planet, Dictionary] = {}


func setup(all_planets: Array[Planet]) -> void:
	planets = all_planets
	for file in ResourceLoader.list_directory(GOODS_FOLDER):
		goods_list.append(load(GOODS_FOLDER + file))
	for planet in planets:
		_stock[planet] = {}
		for goods in goods_list:
			_stock[planet][goods] = float(planet.start_stock.get(goods, 0))
	for goods in goods_list:
		var total := 0.0
		for planet in planets:
			total += get_net_per_minute(planet, goods)
		if not is_zero_approx(total):
			push_warning("%s: production and consumption add up to %+.1f, not 0." % [goods.display_name, total])


func _physics_process(delta: float) -> void:
	var any_changed := false
	for planet in planets:
		for goods in goods_list:
			var before := get_stock(planet, goods)
			var amount: float = _stock[planet][goods] + get_net_per_minute(planet, goods) * delta / 60.0
			_stock[planet][goods] = clampf(amount, 0.0, STORAGE)
			any_changed = any_changed or get_stock(planet, goods) != before
	if any_changed:
		changed.emit()


func get_net_per_minute(planet: Planet, goods: Goods) -> float:
	return planet.net_per_minute.get(goods, 0.0)


func get_stock(planet: Planet, goods: Goods) -> int:
	return floori(_stock[planet][goods] + 0.0001)


func has_room(planet: Planet, goods: Goods) -> bool:
	return get_stock(planet, goods) < STORAGE


## What a pallet costs on this planet right now.
func get_price(planet: Planet, goods: Goods) -> int:
	return _price_at(goods, get_stock(planet, goods))


## What the planet pays you for a pallet: the price once yours is in stock.
## That makes buying and selling back in the same place break even.
func get_sell_price(planet: Planet, goods: Goods) -> int:
	return _price_at(goods, get_stock(planet, goods) + 1)


func add_stock(planet: Planet, goods: Goods, pallets: int) -> void:
	_stock[planet][goods] = clampf(_stock[planet][goods] + pallets, 0.0, STORAGE)
	changed.emit()


func _price_at(goods: Goods, stock: int) -> int:
	return roundi(goods.price * PRICE_WHEN_EMPTY * pow(PRICE_WHEN_FULL / PRICE_WHEN_EMPTY, float(stock) / STORAGE))
