extends Area3D

@export var NextLevel : PackedScene
var advance_spam_failsafe: bool = false

func _ready():
	if not NextLevel:
		print("LOAD_ERROR: Next level not found")
		push_error("Failed to load next level.")

func _physics_process(delta: float) -> void:
	if not advance_spam_failsafe:
		for box: ObjectiveBox in get_overlapping_bodies():
			if box.is_on_floor() and not PlayerGlobals.is_player_holding:
				advance_spam_failsafe = true
				if NextLevel:
					print("LEVEL TRANSITION TO (", NextLevel, ") HERE")
					GlobalGravity.gravity_dir = Vector3.DOWN
					get_tree().call_deferred("change_scene_to_packed", NextLevel)
				else:
					push_error("Cannot load nonexistent level.")


func _on_body_exited(body: Node3D) -> void:
	if body is ObjectiveBox:
		advance_spam_failsafe = false
		# Once the box has left the check area, we allow the area to
		# check again. This prevents the game from attempting to send
		# us to the next level EVERY FRAME if something goes wrong.
		# Is this pointless? Probably, but I figured I'd add it anyway
		# on the 0.1% chance it ends up bricking someone's pc or something.
