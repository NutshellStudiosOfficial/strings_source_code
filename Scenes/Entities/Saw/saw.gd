@tool
extends Area2D


class_name Saw

@export var speed := 64.0
@export var reverse := false

const ROTATION_SPEED := PI * 4.0
const ROTATION_STEP := deg_to_rad(30.0)

@onready var _sprite = $Sprite2D
var _path_follow : PathFollow2D
var _path_length : float
var _rotation := 0.0
func _ready():
	var parent = get_parent()
	if parent is PathFollow2D:
		_path_follow = parent
		_path_length = (_path_follow.get_parent() as Path2D).curve.get_baked_length()
	else:
		set_physics_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	_rotation = wrapf(_rotation + ROTATION_SPEED * delta, 0.0, TAU)
	_sprite.rotation = snappedf(_rotation, ROTATION_STEP)
	_sprite.rotate(ROTATION_SPEED * delta)

func _physics_process(delta: float):
	if not reverse:
		var next_progress := _path_follow.progress + speed * delta
		var diff := _path_length - next_progress
		if diff > 0:
			_path_follow.progress = next_progress
		else:
			reverse = true
			_path_follow.progress = _path_length - diff
	else:
		var next_progress := _path_follow.progress - speed * delta
		if next_progress > 0:
			_path_follow.progress = next_progress
		else:
			reverse = false
			_path_follow.progress = -next_progress
