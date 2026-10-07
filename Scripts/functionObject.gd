extends Node3D
class_name FunctionObject

@export var activator: Node3D

func _ready():
	if activator.has_signal("triggerPing"):
		activator.connect("triggerPing", trigger)
	else:
		push_error(activator.name, " has no trigger signal.")


func trigger():
	pass
