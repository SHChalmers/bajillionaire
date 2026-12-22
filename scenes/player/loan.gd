class_name Loan
extends Node
## What the player owes. It grows on its own until it's paid back.

signal changed

const INTEREST_PER_MINUTE := 0.02
## You can't borrow past this total.
const LIMIT := 2600

@export var owed := 2250.0 ## at the start: $2000 for the ship, $250 in cash


func _physics_process(delta: float) -> void:
	var before := get_owed()
	owed += owed * INTEREST_PER_MINUTE * delta / 60.0
	if get_owed() != before:
		changed.emit()


## In whole dollars.
func get_owed() -> int:
	return roundi(owed)


func borrow(amount: int) -> void:
	owed += amount
	changed.emit()


func repay(amount: int) -> void:
	owed = 0.0 if amount >= get_owed() else owed - amount # no cents left behind
	changed.emit()
