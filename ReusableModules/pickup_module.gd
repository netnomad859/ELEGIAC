extends Node
class_name PickupModule

@export var holdable_object : CharacterBody3D
@export var grav_mod : GravityModule

var speed : float
var accel_speed : float = 500

var held := false
var mouse_over := false

var player_hold : Vector3



func _physics_process(delta: float) -> void:
	player_hold = PlayerGlobals.player_hold_position
	if held:
		const MARGIN = 0.05
		speed = (player_hold.distance_to(holdable_object.position) * accel_speed) + 50
		#print(player_hold.distance_to(holdable_object.position))
		if (player_hold.distance_to(holdable_object.position) > MARGIN):
			holdable_object.velocity = (player_hold - holdable_object.position).normalized() * speed * delta
		else:
			holdable_object.velocity = Vector3.ZERO
		if not holdable_object.has_method("_physics_process"):
			holdable_object.move_and_slide()


func toggle_grab():
	if held:
		release()
	else:
		grab()


func grab():
	held = true
	PlayerGlobals.is_player_holding = true
	# NOTE: If we ever update the Physical Objects layer to be
	# something else, CHANGE THIS NUMBER TO THE NEW ONE
											 #v
	holdable_object.set_collision_layer_value(4, false)
	if grav_mod:
		grav_mod.GravOn = false


func release():
	held = false
	PlayerGlobals.is_player_holding = false
	# NOTE: If we ever update the Physical Objects layer to be
	# something else, CHANGE THIS NUMBER TO THE NEW ONE
											 #v
	holdable_object.set_collision_layer_value(4, true)
	if grav_mod:
		grav_mod.GravOn = true
