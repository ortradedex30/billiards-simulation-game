extends Node3D

# ---------- MOVEMENT / ROTATION ----------
@export var move_speed: float = 3.0         # how fast cue moves with WASD
@export var rotate_speed: float = 2.5       # how fast cue rotates with arrow keys

# ---------- SHOT / POWER ----------
@export var max_power: float = 6.0          # realistic upper limit for impulse
@export var charge_speed: float = 2.5       # how fast power charges
@export var hit_distance: float = 0.6       # how far cue lunges forward on hit
@export var charge_back_factor: float = 0.05 # visual pull-back distance per power

var current_power: float = 0.0
var charging: bool = false
var charge_start_origin: Vector3

var ball: RigidBody3D

func _ready() -> void:
	# Adjust this path to wherever your cue ball is in the scene tree.
	ball = get_node("/root/main/cue_ball")  # <-- change if needed
	charge_start_origin = global_transform.origin


func _physics_process(delta: float) -> void:
	# Don't let the player slide the cue around while actually swinging
	if not charging:
		_handle_movement(delta)
		_handle_rotation(delta)

	# While charging, build power and pull cue slightly backward
	if charging:
		current_power += charge_speed * delta
		current_power = clamp(current_power, 0.0, max_power)

		# Move cue backwards along its local +Z (since -Z is forward)
		var back_offset := current_power * charge_back_factor
		global_transform.origin = charge_start_origin + global_transform.basis.z * back_offset

	# When not charging and power is zero, gently snap back to stored origin
	if not charging and is_equal_approx(current_power, 0.0):
		global_transform.origin = global_transform.origin.lerp(charge_start_origin, 0.2)


func _handle_movement(delta: float) -> void:
	var move_dir := Vector3.ZERO

	if Input.is_action_pressed("cue_forward"):
		move_dir.z -= 1.0
	if Input.is_action_pressed("cue_back"):
		move_dir.z += 1.0
	if Input.is_action_pressed("cue_left"):
		move_dir.x -= 1.0
	if Input.is_action_pressed("cue_right"):
		move_dir.x += 1.0

	if move_dir != Vector3.ZERO:
		move_dir = move_dir.normalized()
		translate(move_dir * move_speed * delta)

	# Every frame we allow movement, remember new "rest" origin for charging
	charge_start_origin = global_transform.origin


func _handle_rotation(delta: float) -> void:
	var rot_y := 0.0

	if Input.is_action_pressed("cue_rotate_left"):
		rot_y += 1.0
	if Input.is_action_pressed("cue_rotate_right"):
		rot_y -= 1.0

	if rot_y != 0.0:
		rotate_y(rot_y * rotate_speed * delta)


func _input(event: InputEvent) -> void:
	# Start charging on press
	if event.is_action_pressed("cue_shoot"):
		if not charging:
			charging = true
			charge_start_origin = global_transform.origin

	# Release shot on release
	if event.is_action_released("cue_shoot") and charging:
		charging = false
		_shoot_cue()


func _shoot_cue() -> void:
	if ball == null:
		return

	# Forward direction: -Z in local space
	var forward_dir: Vector3 = -global_transform.basis.z.normalized()

	# Tween cue forward and then back to the stored origin
	var hit_pos: Vector3 = charge_start_origin + forward_dir * hit_distance

	var tween := create_tween()
	tween.tween_property(self, "global_transform:origin", hit_pos, 0.07)
	tween.tween_property(self, "global_transform:origin", charge_start_origin, 0.10)

	# Apply impulse to cue ball
	var impulse: Vector3 = forward_dir * current_power
	ball.apply_impulse(impulse)

	# Reset power
	current_power = 0.0
