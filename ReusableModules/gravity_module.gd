extends Node
class_name GravityModule

@export var Entity : CharacterBody3D

@export var GravOn : bool = true


func _ready() -> void:
	if get_parent().has_method("_on_gravity_reorient"):
		GlobalGravity.on_gravity_reorient.connect(get_parent()._on_gravity_reorient)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not Entity.is_on_floor() and GravOn:
		Entity.velocity += GlobalGravity.gravity_dir * GlobalGravity.gravity_strength * delta
		if not Entity.has_method("_physics_process"):
			Entity.move_and_slide()
