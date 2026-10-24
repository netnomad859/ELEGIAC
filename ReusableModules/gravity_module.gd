extends Node
class_name GravityModule

@export var Entity : CharacterBody3D

@export var GravOn : bool = true


func _ready() -> void:
	GlobalGravity.on_gravity_reorient.connect(on_gravity_reorient)

# Updates the up direction of the entity, unsticks it from the floor,
# then calls its _on_gravity_reorient function (if any)
func on_gravity_reorient():
	Entity.up_direction = GlobalGravity.gravity_dir * -1
	Entity.velocity = Vector3.ZERO
	Entity.move_and_slide()
	if Entity.has_method("_on_gravity_reorient"):
		Entity._on_gravity_reorient()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not Entity.is_on_floor() and GravOn:
		Entity.velocity += GlobalGravity.gravity_dir * GlobalGravity.gravity_strength * delta
		if not Entity.has_method("_physics_process"):
			Entity.move_and_slide()
