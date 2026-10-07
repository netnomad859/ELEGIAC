extends Node3D
class_name GravityModule

@export var Entity : CharacterBody3D

@export var GravOn : bool = true

var gravity : Vector3 = Vector3(0.0, -10.0, 0.0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not Entity.is_on_floor() and GravOn:
		Entity.velocity += gravity * delta
