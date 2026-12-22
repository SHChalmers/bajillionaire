class_name Menu
extends CanvasLayer
## A popup table, used by shops, price stations and the ship's helm. `fill` is
## called when the menu opens and on every refresh. It should set `info.text` and
## add the cells left to right, row by row.
## Close with E, Esc or the Close button.

const SCENE := "res://scenes/ui/menu.tscn"

var _player: Player
var _fill: Callable

@onready var title: Label = %Title
@onready var info: Label = %Info
@onready var table: GridContainer = %Table
@onready var message: Label = %Message


static func open(player: Player, title_text: String, columns: int, fill: Callable) -> Menu:
	var menu := (load(SCENE) as PackedScene).instantiate() as Menu
	menu._player = player
	menu._fill = fill
	player.get_tree().current_scene.add_child(menu)
	menu.title.text = title_text
	menu.table.columns = columns
	player.lock_input()
	menu._refresh()
	return menu


func close() -> void:
	_player.unlock_input()
	queue_free()


func add_block(color: Color) -> void:
	var block := ColorRect.new()
	block.color = color
	block.custom_minimum_size = Vector2(24, 24)
	block.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	table.add_child(block)


func add_text(text: String, color := Color.WHITE) -> void:
	var label := Label.new()
	label.text = text
	label.modulate = color
	table.add_child(label)


## `on_press` may return a String to show at the bottom of the menu.
func add_button(text: String, enabled: bool, on_press: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.disabled = not enabled
	button.custom_minimum_size.x = 110
	button.focus_mode = Control.FOCUS_NONE # so Space (dodge) can't press it
	button.pressed.connect(_on_button_pressed.bind(on_press))
	table.add_child(button)


## Redraws the table. Waits while the mouse is held, so a click isn't lost.
func refresh() -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_refresh()


func _on_button_pressed(on_press: Callable) -> void:
	message.text = on_press.call()
	if not is_queued_for_deletion():
		_refresh()


func _refresh() -> void:
	for cell in table.get_children():
		table.remove_child(cell)
		cell.queue_free()
	_fill.call(self)


func _ready() -> void:
	%CloseButton.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
