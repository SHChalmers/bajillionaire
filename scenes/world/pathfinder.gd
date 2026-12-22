class_name Pathfinder
extends RefCounted
## Finds a way around walls. Checks which squares of a grid are blocked when it
## is made, so World makes a new one each time you land.

const CELL := 20.0
const CLEARANCE := 14.0 ## distance kept from walls
const WORLD_LAYER := 1

var _grid := AStarGrid2D.new()


func _init(area: Rect2, space: PhysicsDirectSpaceState2D) -> void:
	_grid.region = Rect2i((area.position / CELL).floor(), (area.size / CELL).ceil() + Vector2.ONE)
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.offset = Vector2(CELL, CELL) / 2.0
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = CircleShape2D.new()
	query.shape.radius = CLEARANCE
	query.collision_mask = WORLD_LAYER
	for y in range(_grid.region.position.y, _grid.region.end.y):
		for x in range(_grid.region.position.x, _grid.region.end.x):
			var cell := Vector2i(x, y)
			query.transform = Transform2D(0.0, _grid.get_point_position(cell))
			_grid.set_point_solid(cell, not space.intersect_shape(query, 1).is_empty())


## Points to walk through, ending exactly at `to`.
func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var path := _grid.get_point_path(_get_open_cell(from), _get_open_cell(to), true)
	path.append(to)
	return path


## The cell at `point`, or the closest one that isn't blocked.
func _get_open_cell(point: Vector2) -> Vector2i:
	var center := Vector2i((point / CELL).floor()).clamp(_grid.region.position, _grid.region.end - Vector2i.ONE)
	var best := center
	var best_distance := INF
	for y in range(-3, 4):
		for x in range(-3, 4):
			var cell := center + Vector2i(x, y)
			if _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell):
				var distance := _grid.get_point_position(cell).distance_to(point)
				if distance < best_distance:
					best = cell
					best_distance = distance
	return best
