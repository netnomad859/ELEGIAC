extends Node
class_name GravityModule

@export var Entity : CharacterBody3D

@export var GravOn : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not Entity.is_on_floor() and GravOn:
		Entity.velocity += GlobalGravity.gravity * delta
		if not Entity.has_method("_physics_process"):
			Entity.move_and_slide()
