class_name Galaxy
extends Resource
## All the planets, and how long it takes to fly between them. The closest
## pair takes MIN_TRAVEL_TIME, the furthest pair MAX_TRAVEL_TIME, and
## everything else lands in between.

const MIN_TRAVEL_TIME := 10.0
const MAX_TRAVEL_TIME := 30.0

@export var planets: Array[Planet] = []


func get_distance(from: Planet, to: Planet) -> float:
	return from.map_position.distance_to(to.map_position)


func get_travel_time(from: Planet, to: Planet) -> float:
	var shortest := INF
	var longest := 0.0
	for a in planets:
		for b in planets:
			if a != b:
				shortest = minf(shortest, get_distance(a, b))
				longest = maxf(longest, get_distance(a, b))
	if is_equal_approx(shortest, longest):
		return MIN_TRAVEL_TIME
	return remap(get_distance(from, to), shortest, longest, MIN_TRAVEL_TIME, MAX_TRAVEL_TIME)
