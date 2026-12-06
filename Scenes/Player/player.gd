extends CharacterBody2D

class_name Player

# RUNNING LEFT/RIGHT
const MOVE_SPEED := 144 # Walking/running
const MOVE_ACCELERATION := 1440 # Should take only a fraction of a second to hit max speed
var move_speed := 0.0

# JUMPING AND FALLING
const JUMP_SPEED := 500
const GRAVITY := 2880
const COYOTE_TIME := 0.1 # How long after falling off a ledge can you still jump? 
var is_jumping := false
var air_time := 0.0
const JUMP_HOLD_TIME := 0.2 # After initiating a jump, holding the jump button will influence the jump for this long. 
var jump_time := 0.0
const MAX_FALL_SPEED := 288
var has_hit_ceiling := true

const TIME_UNTIL_STRINGS_REATTACH := 5.0
var time_until_strings_reattach := TIME_UNTIL_STRINGS_REATTACH
var unstringed := false

var dead := false

@onready var camera = $Camera2D

func _ready():
	# so the player quickly falls to the ground if they spawned above it
	velocity.y = 1000
	
func _unhandled_input(event):
	if event.is_action_pressed("jump") and not is_jumping and air_time <= COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		is_jumping = true
	elif event.is_action_pressed("test_cut_strings"):
		unstringed = not unstringed
		print("unstringed is ", unstringed)
	
func _physics_process(delta):
	if is_on_floor() and velocity.y >= 0.0:
		is_jumping = false
		has_hit_ceiling = false
		air_time = 0.0
		jump_time = 0.0
		velocity.y = 0.0
	else:
		air_time += delta
		if has_hit_ceiling or unstringed: 
			velocity.y = min(MAX_FALL_SPEED, velocity.y + GRAVITY * delta)
		elif not is_jumping:
			velocity.y = min(MAX_FALL_SPEED, velocity.y + GRAVITY * delta)
		if is_jumping:
			jump_time += delta
			if jump_time <= JUMP_HOLD_TIME:
				if Input.is_action_pressed("jump"):
					velocity.y = -JUMP_SPEED
				else:
					jump_time = JUMP_HOLD_TIME + 1

	if is_on_ceiling():
		has_hit_ceiling = true
	var direction = Input.get_axis("ui_left", "ui_right")
	
	if time_until_strings_reattach > 0.0 and unstringed:
		time_until_strings_reattach -= delta
		if time_until_strings_reattach <= 0.0:
			unstringed = false
			print("strings reattached")
	#if direction:
		##At the moment, you stay at max speed when changing directions
		#move_speed = min(MOVE_SPEED, move_speed + MOVE_ACCELERATION * delta)
		#velocity.x = direction * move_speed
	#else:
		#move_speed = max(0, move_speed - MOVE_ACCELERATION * delta)
		#velocity.x = move_toward(velocity.x, 0, move_speed) #I think acceleration isnt function there
	#
	
	velocity.x = move_toward(velocity.x, direction * MOVE_SPEED, MOVE_ACCELERATION * delta)
	
	move_and_slide()
	
	# handle collisions 

func cut_strings():
	unstringed = true
	time_until_strings_reattach = TIME_UNTIL_STRINGS_REATTACH
	print("strings cut")

func _on_inner_hitbox_body_entered(_body):
	if not dead:
		dead = true
		call_deferred("_restart_stage")

func _restart_stage():
	Global.reload()
