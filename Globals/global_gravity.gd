extends Node


signal on_gravity_reorient(new_axis:Vector3)


var gravity_dir: Vector3 = Vector3.DOWN
var gravity_strength: float = 10.0


func set_gravity(new_dir: Vector3, new_strength: float = gravity_strength):
	var old_dir = gravity_dir
	gravity_dir = new_dir
	gravity_strength = new_strength
	on_gravity_reorient.emit(old_dir)
