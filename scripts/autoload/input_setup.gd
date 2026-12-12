extends Node
## Registers the game's input actions in code, so they work without editing
## the Input Map by hand. Uses physical keys, so WASD sits in the same place
## on any keyboard layout (Swedish, AZERTY, ...).
##
## Later you can move these into Project Settings > Input Map if you prefer.


func _enter_tree() -> void:
	_add_keys("move_up", [KEY_W, KEY_UP])
	_add_keys("move_down", [KEY_S, KEY_DOWN])
	_add_keys("move_left", [KEY_A, KEY_LEFT])
	_add_keys("move_right", [KEY_D, KEY_RIGHT])
	_add_keys("dodge", [KEY_SPACE])
	_add_mouse("dodge", MOUSE_BUTTON_RIGHT)
	_add_mouse("shoot", MOUSE_BUTTON_LEFT)
	_add_keys("interact", [KEY_E])
	_add_keys("restart", [KEY_R])


func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)


func _add_keys(action: StringName, keys: Array) -> void:
	_ensure_action(action)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)


func _add_mouse(action: StringName, button: MouseButton) -> void:
	_ensure_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
