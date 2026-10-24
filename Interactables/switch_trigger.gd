extends StaticBody3D
class_name SwitchTrigger



@export var new_direction: Vector3 = GlobalGravity.gravity_dir
@export var new_strength: float = GlobalGravity.gravity_strength

func _on_interact():
	GlobalGravity.set_gravity(new_direction, new_strength)
	
	
