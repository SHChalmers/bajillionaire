class_name Goods
extends Resource
## One kind of tradeable goods (spices, ore, medicine...).
##
## Each kind is a .tres file in res://data/goods/. To add a new one:
## right-click that folder in Godot's FileSystem dock > Create New > Resource
## > Goods, then fill in the fields in the Inspector.

@export var display_name := "Goods"
@export var price := 100 ## what one pallet costs in a shop
@export var color := Color.WHITE ## placeholder color for crates and the menu
@export var icon: Texture2D ## optional; shown in the shop menu when set
@export_multiline var description := ""
