class_name Goods
extends Resource
## One kind of tradeable goods. Each kind is a .tres file in data/goods/.

@export var display_name := "Goods"
@export var price := 100 ## price of one pallet on a planet that is half stocked
@export var color := Color.WHITE ## color of the pallet and its menu row
