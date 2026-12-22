extends CanvasLayer
## Money, where you are, and what E does right now.

@export var world: World
@export var player: Player


func _process(_delta: float) -> void:
	%Money.text = "$%d" % player.money
	if world.is_travelling():
		%Location.text = "Travelling to %s: %d s" % [world.destination.display_name, ceili(world.travel_time_left)]
	else:
		%Location.text = world.planet.display_name
	var prompt := player.get_prompt()
	%Prompt.text = "E  %s" % prompt if prompt else ""
