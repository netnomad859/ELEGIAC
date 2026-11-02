extends CharacterBody3D
class_name PlayerCharacter

@onready var hold_position: Marker3D = %HoldPosition

@export var speed = 5.0
@export var jump_velocity = 4.5
@export var mouse_sensitivity = 0.0025

var xform: Transform3D
var xform_adjust_speed: float = 0.2

@export var head: Node3D
var look_rot: Vector2 = Vector2(0,0)
var vert_look_clamp := 1.5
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
	add_to_group("player_group")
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
	align_with_gravity(GlobalGravity.gravity_dir)
	if global_transform != xform:
		global_transform = global_transform.interpolate_with(xform, xform_adjust_speed)
	
	# DMCA'd for Mario copyright infringement
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity += GlobalGravity.gravity_dir * jump_velocity * -1
	
	# Walking simulator
	var input_dir := Input.get_vector("strafe_left", "strafe_right", "forward", "backpedal")
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	direction = direction.rotated(Vector3.UP, look_rot.x)
	direction = direction * transform.basis.transposed()
	
	# I hate this movement code, it only works in the six
	# directions and I'm sure there's a more elegant way to 
	# implement this. Overwriting the player's velocity every frame
	# doesn't work if we also set the movement in the direction
	# of gravity (since the downwards acceleration is at best ignored
	# and at worst overwrites gravity altogether) so I have to do
	# this spaghetti if-else nonsense to leave the gravity axis
	# untouched.
	#
	# POSSIBLE SOLUTIONS:
	# - Instead of overwriting player gravity every frame, ADD to
	#	it every frame. This does cause the problem of sliding around,
	#	but with proper implementation (for example, a way to reduce
	#	the player's directional force the closer they get to the "target
	#	speed") we wouldn't have to do any of this nonsense at all.
	if direction:
		if GlobalGravity.gravity_dir == Vector3.UP or GlobalGravity.gravity_dir == Vector3.DOWN:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		elif GlobalGravity.gravity_dir == Vector3.LEFT or GlobalGravity.gravity_dir == Vector3.RIGHT:
			velocity.y = direction.y * speed
			velocity.z = direction.z * speed
		else:
			velocity.y = direction.y * speed
			velocity.x = direction.x * speed
	else:
		if GlobalGravity.gravity_dir == Vector3.UP or GlobalGravity.gravity_dir == Vector3.DOWN:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
		elif GlobalGravity.gravity_dir == Vector3.LEFT or GlobalGravity.gravity_dir == Vector3.RIGHT:
			velocity.y = move_toward(velocity.y, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
		else:
			velocity.y = move_toward(velocity.y, 0, speed)
			velocity.x = move_toward(velocity.x, 0, speed)
	move_and_slide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		look_rot -= Vector2(
			event.relative.x * mouse_sensitivity, 
			event.relative.y * mouse_sensitivity)
		look_rot.y = clamp(look_rot.y, -vert_look_clamp, vert_look_clamp)
		head.transform.basis = Basis()
		head.rotate_object_local(Vector3.UP, look_rot.x)
		head.rotate_object_local(Vector3.RIGHT, look_rot.y)


func align_with_gravity(gravity_dir):
	xform = global_transform
	xform.basis.y = -gravity_dir
	xform.basis.x = -xform.basis.z.cross(-gravity_dir)
	xform.basis = xform.basis.orthonormalized()


func update_selected_obj(new_obj):
	if not PlayerGlobals.selected_obj == null and PlayerGlobals.selected_obj.has_node("InteractionModule"):
		PlayerGlobals.selected_obj.get_node("InteractionModule").deselect()
	
	if not new_obj == null and new_obj.has_node("InteractionModule"):
		new_obj.get_node("InteractionModule").select()
	PlayerGlobals.selected_obj = new_obj
	#print(PlayerGlobals.selected_obj)
