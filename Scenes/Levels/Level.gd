@tool
extends Node2D

class_name Level

@export_range(1, 3, 1) var player_phase := 1
@export var blue_blocks_on := true:
	set(value):
		if blue_blocks_on == value:
			return
		blue_blocks_on = value
		handle_blue_blocks(value)
		
@export var orange_blocks_on := true:
	set(value):
		if orange_blocks_on == value:
			return
		orange_blocks_on = value
		handle_orange_blocks(value)
		

# Called when the node enters the scene tree for the first time.

func setup(player: Player):
	if player_phase != 1:
		player.set_phase(player_phase)
	handle_blue_blocks(blue_blocks_on)
	handle_orange_blocks(orange_blocks_on)


func handle_blue_blocks(on: bool):
	if not is_inside_tree():
		return
	if on:
		get_tree().call_group("blue_blocks", "activate")
	else:
		get_tree().call_group("blue_blocks", "deactivate")
		
func handle_orange_blocks(on: bool):
	if not is_inside_tree():
		return
	if on:
		get_tree().call_group("orange_blocks", "activate")
	else:
		get_tree().call_group("orange_blocks", "deactivate")
