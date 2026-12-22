class_name Helper
extends Node2D
## Carries pallets between the shop's pad and the ship. Press E to give orders.
## Walks around walls, but straight past pallets and people.

enum Job { LOAD, UNLOAD, WAIT }

const JOB_NAMES: Array[String] = ["Load what I buy", "Unload the ship, then load", "Wait"]

@export var speed := 280.0

var world: World
var job := Job.LOAD

var _pallet: Pallet = null ## the one being fetched or carried
var _carrying := false
var _path := PackedVector2Array()


func get_prompt() -> String:
	return "Give orders"


func interact(player: Player) -> void:
	Menu.open(player, "Helper", 2, _fill_menu)


func _fill_menu(menu: Menu) -> void:
	menu.info.text = "What should your helper do?"
	for option: Job in Job.values():
		menu.add_text(JOB_NAMES[option])
		menu.add_button("Doing it" if job == option else "Order", job != option, _set_job.bind(option))


func _set_job(new_job: Job) -> String:
	job = new_job
	if not _carrying:
		_pallet = null
		_path.clear()
	return ""


func _physics_process(delta: float) -> void:
	if not world.paths:
		return
	if not _path.is_empty():
		_walk(delta)
	elif _carrying:
		_deliver()
	elif _pallet_is_ready():
		_pallet.pick_up(self, 34.0)
		_carrying = true
	else:
		_pallet = _find_work()
		if _pallet:
			_path = world.paths.find_path(global_position, _pallet.global_position)


func _walk(delta: float) -> void:
	# Someone may grab or sell the pallet before we get there.
	if not _carrying and (not is_instance_valid(_pallet) or not _pallet.is_free()):
		_pallet = null
		_path.clear()
		return
	global_position = global_position.move_toward(_path[0], speed * delta)
	if global_position == _path[0]:
		_path.remove_at(0)


func _pallet_is_ready() -> bool:
	return is_instance_valid(_pallet) and _pallet.is_free() and global_position.distance_to(_pallet.global_position) < 30.0


func _find_work() -> Pallet:
	var aboard: Array[Pallet] = []
	var to_load: Array[Pallet] = []
	for pallet: Pallet in get_tree().get_nodes_in_group("pallet"):
		if pallet.is_free():
			if world.ship.is_aboard(pallet):
				aboard.append(pallet)
			elif pallet.needs_loading:
				to_load.append(pallet)
	if job == Job.UNLOAD and aboard.is_empty():
		job = Job.LOAD
	var choices: Array[Pallet] = []
	if job != Job.WAIT and _get_drop_spot() != Vector2.INF:
		choices = aboard if job == Job.UNLOAD else to_load
	var nearest: Pallet = null
	for pallet in choices:
		if not nearest or global_position.distance_to(pallet.global_position) < global_position.distance_to(nearest.global_position):
			nearest = pallet
	return nearest


## Walks to a free spot and puts the pallet there. If the spot was taken on the
## way, it finds another one.
func _deliver() -> void:
	var spot := _get_drop_spot()
	if global_position == spot:
		_put_down(spot)
	elif spot != Vector2.INF:
		_path = world.paths.find_path(global_position, spot)


func _put_down(spot: Vector2) -> void:
	_pallet.put_down(spot)
	_pallet.needs_loading = false
	_pallet = null
	_carrying = false


func _get_shop() -> Shop:
	for node in get_tree().get_nodes_in_group("trade"):
		if node is Shop:
			return node
	return null


func _get_drop_spot() -> Vector2:
	if job != Job.UNLOAD:
		return world.ship.get_free_slot()
	var shop := _get_shop()
	return shop.get_free_slot() if shop else Vector2.INF


## Called when the ship leaves. Whatever the helper is carrying comes along.
func go_aboard() -> void:
	_path.clear()
	if _carrying:
		var slot := world.ship.get_free_slot()
		_put_down(slot if slot != Vector2.INF else world.ship.global_position + Vector2(250, 0))
	_pallet = null
	global_position = world.ship.global_position + Vector2(100, 50)
