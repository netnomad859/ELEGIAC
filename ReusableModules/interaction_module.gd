extends Node
class_name InteractionModule

@export var highlight_overlay: ShaderMaterial = preload("res://Assets/Shaders/outline_mat.tres")

# This module designates the attached object as interactable, handles
# visual UI elements that show what the player is currently interacting
# with, and relays player input to the attached object's "interact()"
# function.

func _ready():
	if not get_parent().has_node("Mesh"):
		push_warning("Parent has no mesh")
	elif not get_parent().get_node("Mesh").is_class("MeshInstance3D"):
		push_warning("Mesh is not a MeshInstance3D")
	else:
		get_parent().get_node("Mesh").material_overlay = highlight_overlay



func select():
	get_parent().get_node("Mesh").set_instance_shader_parameter("active", true)


func deselect():
	get_parent().get_node("Mesh").set_instance_shader_parameter("active", false)
