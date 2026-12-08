extends RigidBody2D


@onready var sprite = $Sprite2D

const phase2 = preload("uid://ufoyswgeu8gq")
const phase3 = preload("uid://f3dxx2ql6sra")

var timer = 5.0
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	timer -= delta
	if timer <= 0.0:
		queue_free()

func set_phase(phase: int):
	if phase == 2:
		sprite.texture = phase2
	elif phase == 3:
		sprite.texture = phase3
