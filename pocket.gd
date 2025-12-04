extends Area3D
@export var game: Node3D  

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if not (body is RigidBody3D):
		return

	if body.name == "CueBall":
		if game and game.has_method("respawn_cue_ball"):
			game.respawn_cue_ball()
		body.queue_free()
		return

	
	if game and game.has_method("on_ball_pocketed"):
		game.on_ball_pocketed(body)

	body.queue_free()
