extends Node
class_name InteractionModule

@export var highlight_overlay: ShaderMaterial = preload("res://Assets/Shaders/outline_mat.tres")
@export var pickup_module: PickupModule
var parent: Object

# This module designates the attached object as interactable, handles
# visual UI elements that show what the player is currently interacting
# with, and relays player input to the attached object's "interact()"
# function.

func _ready():
	parent = get_parent()
	if not get_parent().has_node("Mesh"):
		push_warning("Parent has no mesh")
	elif not get_parent().get_node("Mesh").is_class("MeshInstance3D"):
		push_warning("Mesh is not a MeshInstance3D")
	else:
		get_parent().get_node("Mesh").material_overlay = highlight_overlay


func _input(event: InputEvent) -> void:
	if PlayerGlobals.selected_obj == parent and event.is_action_pressed("grasp"):
		if parent.has_method("_on_interact"):
			parent._on_interact()
		if pickup_module:
			pickup_module.toggle_grab()



func select():
	pass
	#get_parent().get_node("Mesh").set_instance_shader_parameter("active", true)


func deselect():
	pass
	#get_parent().get_node("Mesh").set_instance_shader_parameter("active", false)
