extends Node
class_name TriggerReceiverModule

## This node must have a "triggerPing" signal to function.
@export var trigger_source: Node3D


func _ready():
	if not trigger_source:
		push_error(get_parent().name, " has no trigger source.")
	elif not trigger_source.has_signal("triggerPing"):
		push_error(trigger_source.name, " has no signal named triggerPing.")
	elif not get_parent().has_method("trigger"):
		push_error(get_parent().name, " has no trigger() function.")
	else:
		trigger_source.triggerPing.connect(get_parent().trigger)
