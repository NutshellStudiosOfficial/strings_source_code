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
	else:
		sprite.play("orange")

func trigger():
	if active_tween and active_tween.is_running():
		return
	active_tween = create_tween()
	var start_y = sprite.position.y
	active_tween.tween_property(sprite, "position:y", start_y - 16.0, 0.1)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(sprite, "position:y", start_y, 0.15)\
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	
	activated = not activated
	if color == SwitchBlockColor.BLUE:
		if activated:
			get_tree().call_group("blue_blocks", "activate")
		else:
			get_tree().call_group("blue_blocks", "deactivate")
	else:
		if activated:
			get_tree().call_group("orange_blocks", "activate")
		else:
			get_tree().call_group("orange_blocks", "deactivate")
