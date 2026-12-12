extends StaticBody2D

class_name SwitchBlock
enum SwitchBlockColor { BLUE, ORANGE }

@export var color := SwitchBlockColor.BLUE

var active_tween: Tween
@onready var sprite := $AnimatedSprite2D

var activated := false

func _ready():
	if color == SwitchBlockColor.BLUE:
		sprite.play()
		add_to_group("blue_switch_blocks")
	else:
		sprite.play("orange")
		add_to_group("orange_switch_blocks")

func trigger():
	SoundManager.play_sfx(SoundManager.SFX_BLOCK_HIT)
	if (active_tween and active_tween.is_running()) or get_tree().get_first_node_in_group("switch_block_activating") != null:
		return
	add_to_group("switch_block_activating")
	active_tween = create_tween()
	var start_y = sprite.position.y
	active_tween.tween_property(sprite, "position:y", start_y - 16.0, 0.1)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(sprite, "position:y", start_y, 0.15)\
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	
	activated = not activated
	if color == SwitchBlockColor.BLUE:
		if activated:
			SoundManager.play_sfx(SoundManager.SFX_BLOCK_ON)
			get_tree().call_group("blue_blocks", "activate")
		else:
			SoundManager.play_sfx(SoundManager.SFX_BLOCK_OFF)
			get_tree().call_group("blue_blocks", "deactivate")
		get_tree().call_group("blue_switch_blocks", "set_active", activated)
	else:
		if activated:
			SoundManager.play_sfx(SoundManager.SFX_BLOCK_ON)
			get_tree().call_group("orange_blocks", "activate")
		else:
			SoundManager.play_sfx(SoundManager.SFX_BLOCK_OFF)
			get_tree().call_group("orange_blocks", "deactivate")
		get_tree().call_group("orange_switch_blocks", "set_active", activated)

	await active_tween.finished
	remove_from_group("switch_block_activating")

func set_active(state: bool):
	activated = state
