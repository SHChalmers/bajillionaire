class_name Planet
extends Resource
## One planet: where it is, its economy, and the scene you land in. Each planet
## is a .tres file in data/planets/, listed in data/galaxy.tres.

@export var display_name := "Planet"
@export var color := Color.WHITE
@export var map_position := Vector2.ZERO ## only used to work out distances
@export var scene: PackedScene
@export var services := "" ## shown at the helm, so you know where to go

@export_group("Economy")
## Pallets in stock when the match starts. 0 (or not listed) = none for sale.
@export var start_stock: Dictionary[Goods, int] = {}
## Pallets made (+) or used up (-) every minute. Each kind of goods should add
## up to 0 across all planets.
@export var net_per_minute: Dictionary[Goods, float] = {}
