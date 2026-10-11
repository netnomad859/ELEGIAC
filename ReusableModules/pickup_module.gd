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


func begin_hold():
	print("Grab")
	held = true
	if grav_mod:
		grav_mod.GravOn = false
	holdable_object.set_collision_layer_value(2, false)


func end_hold():
	print("Let Go")
	held = false
	if grav_mod:
		grav_mod.GravOn = true
	holdable_object.set_collision_layer_value(2, true)



#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("grasp"):
		#if held:
			#print("Let Go")
			#held = false
			#if grav_mod:
				#grav_mod.GravOn = true
			#holdable_object.set_collision_layer_value(2, true)
		#elif not held:
			#print("Grab")
			#held = true
			#if grav_mod:
				#grav_mod.GravOn = false
			#holdable_object.set_collision_layer_value(2, false)
