extends Node3D

@export var cue: Node3D              
@export var ball_scene: PackedScene  
@export var rack_origin: Vector3       
@export var ball_radius: float = 0.06   

var cue_ball_moving: bool = false
var speed_threshold: float = 0.05  # how slow counts as "stopped"
var table_x_limit: float = 3.0     # tweak to match table size
var table_z_limit: float = 6.0

var cue_ball: RigidBody3D
var cue_ball_start_transform: Transform3D


func _ready() -> void:
	cue_ball = $CueBall
	cue_ball_start_transform = cue_ball.global_transform

	if cue and cue.has_method("set_cue_ball"):
		cue.call("set_cue_ball", cue_ball)

	if rack_origin == Vector3.ZERO:
		rack_origin = Vector3(
			0.0,
			cue_ball_start_transform.origin.y,
			cue_ball_start_transform.origin.z + 1.2
		)

	rack_balls()
	move_cue_behind_ball()

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(cue_ball):
		return

	var pos: Vector3 = cue_ball.global_transform.origin

	# 1) If cue ball flies off the table (too far in X/Z) → respawn
	# These limits are rough; tweak to match your table size
	if abs(pos.x) > table_x_limit or abs(pos.z) > table_z_limit:
		cue_ball.queue_free()
		respawn_cue_ball()
		return

	
	var speed := cue_ball.linear_velocity.length()


	if speed > speed_threshold:
		cue_ball_moving = true
	else:
		
		if cue_ball_moving:
			cue_ball_moving = false
			
			move_cue_behind_ball()


func respawn_cue_ball() -> void:
	if ball_scene == null:
		push_warning("ball_scene is not set on Main (assign ball.tscn in Inspector).")
		return

	var new_ball := ball_scene.instantiate() as RigidBody3D
	new_ball.name = "CueBall"
	add_child(new_ball)
	new_ball.global_transform = cue_ball_start_transform

	cue_ball = new_ball

	if cue and cue.has_method("set_cue_ball"):
		cue.call("set_cue_ball", cue_ball)
		
		move_cue_behind_ball()
		cue_ball_moving = false


func on_ball_pocketed(ball: RigidBody3D) -> void:
	print("Ball pocketed: ", ball.name)

func rack_balls() -> void:
	var balls: Array = [
		$"1Ball", $"2Ball", $"3Ball", $"4Ball", $"5Ball",
		$"6Ball", $"7Ball", $"8Ball", $"9Ball", $"10Ball",
		$"11Ball", $"12Ball", $"13Ball", $"14Ball", $"15Ball"
	]

	var index := 0
	var diameter := ball_radius * 2.0
	var row_gap := sqrt(3.0) * ball_radius  # vertical spacing between rows

	for row in range(5):        # 5 rows: 5,4,3,2,1 balls
		var count := 5 - row
		var z := rack_origin.z - row * row_gap

		for i in range(count):
			if index >= balls.size():
				return

			var offset_x := (i - (count - 1) / 2.0) * diameter
			var x := rack_origin.x + offset_x
			var pos := Vector3(x, rack_origin.y, z)

			var b: RigidBody3D = balls[index]
			b.global_position = pos
			b.linear_velocity = Vector3.ZERO
			b.angular_velocity = Vector3.ZERO
			b.sleeping = false

			index += 1
func move_cue_behind_ball() -> void:
	if cue == null or not is_instance_valid(cue_ball):
		return

	# Get the cue script, so we can access its 'tip' marker
	if not cue.has_meta("script_initialized") and cue.has_method("get_script"):
		pass

	var tip_node := cue.get_node_or_null("Tip")
	if tip_node == null:
		return

 
	var dir: Vector3 = (cue_ball.global_transform.origin - cue.global_transform.origin)
	dir.y = 0.0
	if dir.length() == 0.0:
		dir = Vector3(0, 0, -1)
	dir = dir.normalized()


	var gap: float = 0.05  
	var desired_tip_pos: Vector3 = cue_ball.global_transform.origin - dir * (ball_radius + gap)


	var current_tip_pos: Vector3 = tip_node.global_transform.origin
	var delta: Vector3 = desired_tip_pos - current_tip_pos

	var t := cue.global_transform
	t.origin += delta
	cue.global_transform = t


	var cue_pos := cue.global_transform.origin
	cue.look_at(cue_ball.global_transform.origin, Vector3.UP)
	t = cue.global_transform
	t.origin = cue_pos
	cue.global_transform = t
