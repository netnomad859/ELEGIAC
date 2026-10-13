extends CharacterBody3D
class_name PlayerCharacter

@onready var hold_position: Marker3D = %HoldPosition

@export var speed = 5.0
@export var jump_velocity = 4.5
@export var mouse_sensitivity = 0.0025

@export var head: Node3D
@export var camera: Camera3D
@export var debug_camera: Camera3D
@export var grasp_detector: RayCast3D
var use_debug_cam: bool = false

#region INTERACTION VARIABLES
var is_holding: bool = false
#endregion


func _ready():
	# Upon start of game, set the mouse mode to captured so mouse
	# movement isn't limited to the sides of the screen.
	# NOTE: REMEMBER TO USE Fn + F8 TO EXIT THE PLAYSTATE!
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass


func _process(_delta: float):
	if Input.is_action_just_pressed("camera"):
		debug_camera.current = not debug_camera.current
		match use_debug_cam:
			false:
				debug_camera.current = true
				camera.current = false
				use_debug_cam = not use_debug_cam
			true:
				camera.current = true
				debug_camera.current = false
				use_debug_cam = not use_debug_cam
	
	var detected_obj = grasp_detector.get_collider()
	if detected_obj != PlayerGlobals.selected_obj and not PlayerGlobals.is_player_holding:
		update_selected_obj(grasp_detector.get_collider())



func _physics_process(_delta: float) -> void:
	PlayerGlobals.player_hold_position = hold_position.global_position
	
	# DMCA'd for Mario copyright infringement
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Walking simulator
	var input_dir := Input.get_vector("strafe_left", "strafe_right", "forward", "backpedal")
	var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# TODO: This movement currently hard sets the player's X and Z
	# velocity to match the input. THIS DOES NOT WORK WITH ALTERED
	# GRAVITY. We need to find a way to rotate the movements to match
	# the player's transform.basis without messing with the gravity
	# module's gravity pull.
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		# Rotate the player along their yaw.
			# NOTE: I originally had this only queue up the rotation and then
			# run it on the next physics frame, because I've heard it's good
			# practice to run any changes to a physics body on physics frames
			# only. If we run into bugs with player direction and physics,
			# this change is probably why. (I didn't do this for the camera's
			# pitch, since it's moving independently of the physics object)
		head.rotate(Vector3.DOWN, event.relative.x * mouse_sensitivity)
		# Rotate the camera along the player's pitch.
		head.rotate_object_local(Vector3.RIGHT, -event.relative.y * (mouse_sensitivity * 0.85))
		head.rotation.x = clamp(head.rotation.x, -1.2, 1.2)


func _on_gravity_reorient(old_axis:Vector3):
	print("Old gravity: ", old_axis)
	print("New gravity: ", GlobalGravity.gravity_dir)


func update_selected_obj(new_obj):
	if not PlayerGlobals.selected_obj == null and PlayerGlobals.selected_obj.has_node("InteractionModule"):
		PlayerGlobals.selected_obj.get_node("InteractionModule").deselect()
	
	if not new_obj == null and new_obj.has_node("InteractionModule"):
		new_obj.get_node("InteractionModule").select()
	PlayerGlobals.selected_obj = new_obj
	print(PlayerGlobals.selected_obj)
