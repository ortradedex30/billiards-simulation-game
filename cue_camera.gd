extends Camera3D

@export var cue: Node3D                      # PoolCue node
@export var cue_ball: RigidBody3D            # CueBall node
@export var distance: float = 3.0            # how far behind the ball
@export var height: float = 1.5              # camera height above table
@export var smooth: float = 8.0              # how quickly camera follows

func _ready() -> void:
	make_current()   


func _physics_process(delta: float) -> void:
	if cue == null or cue_ball == null:
		return


	var forward: Vector3 = cue.global_transform.basis.z
	forward.y = 0.0
	if forward.length() == 0.0:
		return
	forward = forward.normalized()


	var ball_pos: Vector3 = cue_ball.global_transform.origin
	var desired_pos: Vector3 = ball_pos - forward * distance + Vector3.UP * height

	
	global_position = global_position.lerp(desired_pos, smooth * delta)

   
	look_at(ball_pos, Vector3.UP)
