@tool
class_name CameraBounds
extends Area2D


@onready var _col = $CollisionShape2D as CollisionShape2D

@export var offset := Vector2.ZERO
# Called when the node enters the scene tree for the first time.
func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body):
	if not body is Player:
		return
	var size := (_col.shape as RectangleShape2D).size
	var top_left : Vector2 = _col.global_position - size / 2.0
	var rect = Rect2i(Vector2i(top_left), Vector2i(size))
	Global.set_camera_bounds(self, rect, offset)

func _on_body_exited(body):
	if not body is Player or body.dead:
		return
	Global.remove_camera_bounds(self)
