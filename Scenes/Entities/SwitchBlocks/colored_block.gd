@tool
extends StaticBody2D

class_name ColoredBlock

@export var color : SwitchBlock.SwitchBlockColor = SwitchBlock.SwitchBlockColor.BLUE

@onready var sprite := $Sprite2D
@onready var init_sprite_frame = sprite.frame
var init_physics_layer
func _init():
	init_physics_layer = collision_layer
func _ready():
	if color == SwitchBlock.SwitchBlockColor.BLUE:
		add_to_group("blue_blocks")
	else:
		add_to_group("orange_blocks")

func activate():
	collision_layer = init_physics_layer
	sprite.frame = init_sprite_frame

func deactivate():
	collision_layer = 0
	sprite.frame = init_sprite_frame + 1
