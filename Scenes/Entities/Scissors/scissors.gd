extends Area2D


@onready var timer := $Timer

@onready var init_col_mask = collision_mask
func _ready():
	pass # Replace with function body.




func _on_body_entered(body):
	if body is Player:
		var time : float = body.cut_strings()
		collision_mask = 0
		visible = false
		timer.wait_time = time
		timer.start()


func reactivate():
	collision_mask = init_col_mask
	visible = true
