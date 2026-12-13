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
		

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if player_phase == 1:
		SoundManager.play_music(SoundManager.MUSIC_PHASE_1)
	elif player_phase == 2:
		SoundManager.play_music(SoundManager.MUSIC_PHASE_2)
	else:
		SoundManager.play_music(SoundManager.MUSIC_PHASE_3)

func setup(_player: Player):
	handle_blue_blocks(blue_blocks_on)
	handle_orange_blocks(orange_blocks_on)


func handle_blue_blocks(on: bool):
	if not is_inside_tree():
		return
	if on:
		get_tree().call_group("blue_blocks", "activate")
		get_tree().call_group("blue_switch_blocks", "set_active", true)
	else:
		get_tree().call_group("blue_blocks", "deactivate")
		get_tree().call_group("blue_switch_blocks", "set_active", false)
		
func handle_orange_blocks(on: bool):
	if not is_inside_tree():
		return
	if on:
		get_tree().call_group("orange_blocks", "activate")
		get_tree().call_group("orange_switch_blocks", "set_active", true)
	else:
		get_tree().call_group("orange_blocks", "deactivate")
		get_tree().call_group("orange_switch_blocks", "set_active", false)
