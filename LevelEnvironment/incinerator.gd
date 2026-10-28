extends Area3D

@export var NextLevel : PackedScene

func _on_body_entered(_body: Node3D) -> void:
	print("LEVEL TRANSITION TO (", NextLevel, ") HERE")
	if NextLevel:
		get_tree().call_deferred("change_scene_to_packed", NextLevel)
