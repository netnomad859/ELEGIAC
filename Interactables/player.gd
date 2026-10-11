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
var selected_obj: Node3D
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
	
	#region INTERACTION CHECKS
	
	# If you're looking at something on the interaction layer 
	# and you're not already holding anything, highlight it.
	# (If you ARE holding something, we stop checking for new
	# targets until you release your current object. Think how
	# in TF2 the Medic's beam sticks to the target once selected,
	# even if the medic isn't actively keeping their crosshair
	# on that player.)
	
	var detected_obj = grasp_detector.get_collider()
	if not is_holding and detected_obj != selected_obj:
		update_selected_obj(grasp_detector.get_collider())
	
	# If you have something highlighted, aren't holding anything
	# and press the grasp button, pick it up!
	
	if Input.is_action_just_pressed("grasp") and not is_holding:
		if selected_obj != null:
			grasp_obj()
	
	# If you're holding something and you release the grasp
	# button, release your grip.
	
	if Input.is_action_just_released("grasp") and is_holding:
		release_obj()
	
	#endregion


func _physics_process(_delta: float) -> void:
	PlayerGlobals.player_hold_position = hold_position.global_position
	# Free fallin'
	#if not is_on_floor():
		#velocity += get_gravity() * delta
	
	# DMCA'd for Mario copyright infringement
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Walking simulator
	var input_dir := Input.get_vector("strafe_right", "strafe_left", "backpedal", "forward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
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
		rotate(Vector3.UP, -event.relative.x * mouse_sensitivity)
		# Rotate the camera along the player's pitch.
		head.rotate(Vector3.RIGHT, event.relative.y * (mouse_sensitivity * 0.85))
		head.rotation.x = clamp(head.rotation.x, -1.2, 1.2)


func _on_gravity_reorient(new_axis:Vector3):
	print("New gravity: ", new_axis)


#region INTERACTION FUNCTIONS
## Updates the object currently being highlighted.
func update_selected_obj(new_obj):
	if selected_obj != null and selected_obj.get_node("Mesh").material_overlay != null:
		selected_obj.get_node("Mesh").material_overlay.set_shader_parameter("active", false)
	
	selected_obj = new_obj
	
	if selected_obj != null and selected_obj.get_node("Mesh").material_overlay != null:
		selected_obj.get_node("Mesh").material_overlay.set_shader_parameter("active", true)


## Grasps the currently selected object, if able.
func grasp_obj():
	is_holding = true
	#print("Grasped!")


## Releases the currently held object.
func release_obj():
	is_holding = false
	#print("Released!")
#endregion
