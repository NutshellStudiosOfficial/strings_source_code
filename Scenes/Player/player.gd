extends CharacterBody2D

class_name Player


const DeathPiece = preload("res://Scenes/Player/PlayerDeathPiece.tscn")

@export_range(1, 3, 1) var phase := 1
# RUNNING LEFT/RIGHT
const MOVE_SPEED := 240 # Walking/running
const MOVE_ACCELERATION := 2400 # Should take only a fraction of a second to hit max speed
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

# ANIMATION
const ANIM_IDLE := "idle"
const ANIM_MOVE := "move"
const ANIM_JUMP := "jump"
const ANIM_FALL := "fall"
const ANIM_RISING := "rising"
const MOVE_ANIM_THRESHOLD := 8.0 # Below this speed the player reads as standing still

var current_animation := ""

@onready var camera = $Camera2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var strings_animation_player: AnimationPlayer = $StringsAnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var strings: Node2D = $Strings
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

var collision_shapes := []

const PLAYER_PHASE_1_DEFAULT = preload("uid://ymdg1i1n4yv0")
const PLAYER_PHASE_2_DEFAULT = preload("uid://c2bnto3vlfvqt")
const PLAYER_PHASE_3_DEFAULT = preload("uid://5kinaad080xa")

var switch_scene_on_death: Variant = null

func _ready():
	# so the player quickly falls to the ground if they spawned above it
	velocity.y = 1000
	collision_shapes.append($Phase1CollisionShape)
	collision_shapes.append($Phase2CollisionShape)
	collision_shapes.append($Phase3CollisionShape)
	
func _unhandled_input(event):
	if event.is_action_pressed("jump") and not is_jumping and air_time <= COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		is_jumping = true
		SoundManager.play_sfx(SoundManager.SFX_PLAYER_RISE, audio_stream_player)
	elif event.is_action_pressed("test_cut_strings"):
		unstringed = not unstringed
		print("unstringed is ", unstringed)

	
func _physics_process(delta):
	if dead:
		return
	if is_on_floor() and velocity.y >= 0.0:
		if is_jumping:
			audio_stream_player.stop()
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
	if direction < 0.0:
		sprite.flip_h = true;
		strings.scale = Vector2(-1, 1);
	else:
		sprite.flip_h = false;
		strings.scale = Vector2(1, 1);
	if time_until_strings_reattach > 0.0 and unstringed:
		time_until_strings_reattach -= delta
		if time_until_strings_reattach <= 0.0:
			unstringed = false
			print("strings reattached")
	
	velocity.x = move_toward(velocity.x, direction * MOVE_SPEED, MOVE_ACCELERATION * delta)
	
	move_and_slide()
	
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		
		if collider is StaticBody2D and collider.has_method("trigger"): # Switch block
			if collision.get_normal().is_equal_approx(Vector2.DOWN):
				collider.trigger()
	
	_update_animation()
	
	# handle collisions 

func _update_animation() -> void:
	if dead:
		return
	
	var next_animation := ANIM_IDLE
	if not is_on_floor():
		if unstringed:
			next_animation = ANIM_JUMP if velocity.y < 0.0 else ANIM_FALL
		else:
			next_animation = ANIM_RISING
	elif absf(velocity.x) > MOVE_ANIM_THRESHOLD:
		next_animation = ANIM_RISING
	
	if next_animation != current_animation:
		current_animation = next_animation
		animation_player.play(next_animation)

func cut_strings() -> float:
	SoundManager.play_sfx(SoundManager.SFX_STRINGS_CUT)
	strings_animation_player.play("cut")
	unstringed = true
	time_until_strings_reattach = TIME_UNTIL_STRINGS_REATTACH
	return TIME_UNTIL_STRINGS_REATTACH

func _on_inner_hitbox_body_entered(_body):
	if not dead:
		call_deferred("_on_death")


func _on_inner_hitbox_area_entered(_area):
	if not dead:
		call_deferred("_on_death")


func _on_death():
	SoundManager.play_sfx(SoundManager.SFX_PLAYER_DIE, audio_stream_player)
	SoundManager.play_sfx(SoundManager.SFX_EVIL_LAUGH)
	dead = true
	collision_layer = 0
	collision_mask = 0
	sprite.visible = false
	for i in range(7):
		var piece := DeathPiece.instantiate()
		piece.global_position = global_position + Vector2(randf_range(-4, 4), randf_range(-4, 4))
		get_parent().add_child(piece)
		piece.apply_central_impulse(Vector2.UP.rotated(randf_range(-0.6, 0.6)) * randf_range(250.0, 400.0))
		piece.angular_velocity = randf_range(-12.0, 12.0)
		piece.sprite.frame = i
		piece.set_phase(phase)
	await get_tree().create_timer(0.7).timeout
	await Global.fade_in(false, true, switch_scene_on_death)

func _play_player_fall_sfx():
	SoundManager.play_sfx(SoundManager.SFX_PLAYER_FALL)

func _change_phase_collision_shape(next_jimmy_phase):
	for i in range(collision_shapes.size()):
		if next_jimmy_phase - 1 == i:
			collision_shapes[i].disabled = false
		else:
			collision_shapes[i].disabled = true
