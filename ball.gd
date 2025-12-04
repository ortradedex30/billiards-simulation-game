extends RigidBody3D

@export var ball_number: int = 0      # 0 = cue ball, 1–15 = normal balls
@export var is_cue_ball: bool = false

var start_transform: Transform3D

func _ready() -> void:
	start_transform = global_transform


func reset_ball() -> void:
	# Put ball back where it started and stop it
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = start_transform
	sleeping = false


func is_moving(threshold: float = 0.05) -> bool:
	return linear_velocity.length() > threshold or angular_velocity.length() > threshold
