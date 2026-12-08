extends Camera2D

@export_range(0.0, 20.0, 0.5) var follow_smoothing := 6.0
@export var look_ahead := 30.0
@export var land_shake := 1.0
@export var hit_shake := 3.0 

const LOOK_AHEAD_SPEED := 5.0
const SHAKE_DECAY := 14.0
const LOOK_AHEAD_DEADZONE := 12.0
const VERTICAL_THRESHOLD := 160.0
const RISE_RATIO := 0.7
const FALL_RATIO := 1.3

var _look := Vector2.ZERO
var _shake := 0.0
var _was_on_floor := true
var _was_on_ceiling := false
var _cam := Vector2.ZERO


func _ready() -> void:
	var body := get_parent() as Player
	_was_on_floor = body != null and body.is_on_floor()
	_cam = global_position


func _physics_process(delta: float) -> void:
	var body := get_parent() as Player
	if body == null:
		return

	var target := Vector2.ZERO
	if absf(body.velocity.x) > LOOK_AHEAD_DEADZONE:
		target.x = signf(body.velocity.x) * look_ahead
	if body.velocity.y > VERTICAL_THRESHOLD and not body.is_on_floor():
		target.y = minf(body.velocity.y * 0.14, look_ahead * FALL_RATIO)
	elif body.velocity.y < -VERTICAL_THRESHOLD:
		target.y = -look_ahead * RISE_RATIO

	_look = _look.lerp(target, clampf(LOOK_AHEAD_SPEED * delta, 0.0, 1.0))
	_shake = move_toward(_shake, 0.0, SHAKE_DECAY * delta)
	var shake_px := _shake_step()

	var on_floor := body.is_on_floor()
	var on_ceiling := body.is_on_ceiling()
	if on_floor and not _was_on_floor:
		shake(land_shake)
	if on_ceiling and not _was_on_ceiling:
		shake(hit_shake)
	_was_on_floor = on_floor
	_was_on_ceiling = on_ceiling

	var p := body.global_position
	var k := clampf(follow_smoothing * delta, 0.0, 1.0) if follow_smoothing > 0.0 else 1.0
	_cam = _cam.lerp(p + _look, k)
	offset = Vector2.ZERO
	# Shake goes on after the rounding: it must be whole pixels itself, otherwise the
	# snap swallows it, and it must not go through the smoothing or that low-passes it.
	position = (_cam - p).round() + shake_px


func _shake_step() -> Vector2:
	if _shake < 0.5:
		return Vector2.ZERO
	var amp := roundf(_shake)
	return Vector2(randf_range(-amp, amp), randf_range(-amp, amp)).round()


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)

func set_bounds(bounds: Rect2i):
	limit_top = bounds.position.y
	limit_left = bounds.position.x
	limit_bottom = bounds.end.y
	limit_right = bounds.end.x
