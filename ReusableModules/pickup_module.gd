extends Node
class_name PickupModule

@export var holdable_object : CharacterBody3D
@export var grav_mod : GravityModule

var speed = 10000.0
var held := false
var mouse_over := false

var player_hold : Vector3


func _physics_process(delta: float) -> void:
	player_hold = Vector3(1,10,1)
	if held:
		const MARGIN = 5
		if (player_hold.distance_to(holdable_object.position) > MARGIN):
			holdable_object.velocity = (player_hold - holdable_object.position).normalized() * speed * delta
			print(holdable_object.velocity)
		else:
			holdable_object.velocity = Vector3.ZERO
		holdable_object.move_and_slide()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("grasp"):
		if held:
			print("Let Go")
			held = false
			if grav_mod:
				grav_mod.GravOn = true
		elif not held:
			print("Grab")
			held = true
			if grav_mod:
				grav_mod.GravOn = false
