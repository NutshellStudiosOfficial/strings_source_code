extends StaticBody2D


class_name TimerBlock


@export_range(0, 4.0, 1.0) var starting_time_offset := 0
@export var mute := false
@export var start_on := true
@export var time_to_switch := 4.0
@onready var sprite : AnimatedSprite2D = $Sprite2D
@onready var visible_on_screen_notifier : VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

var timer : float
var activated := true
var _collision_layer
# Called when the node enters the scene tree for the first time.
func _ready():
	_collision_layer = collision_layer
	timer = time_to_switch - starting_time_offset
	if start_on:
		activate(true)
	else:
		deactivate(true)


func _physics_process(delta):
	timer -= delta
	if timer < 0:
		if activated:
			deactivate(mute)
		else:
			activate(mute)
		timer += time_to_switch

func deactivate(no_sound := false):
	activated = false
	collision_layer = 0
	sprite.play("off")
	if not no_sound and visible_on_screen_notifier.is_on_screen():
		SoundManager.play_sfx("SFX_BLOCK_DEACTIVATED")

func activate(no_sound := false):
	activated = true
	collision_layer = _collision_layer
	sprite.play("on")
	if not no_sound and visible_on_screen_notifier.is_on_screen():
		SoundManager.play_sfx("SFX_BLOCK_ACTIVATED")
