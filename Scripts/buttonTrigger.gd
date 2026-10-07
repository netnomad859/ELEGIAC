extends Node3D
class_name ButtonTrigger

signal triggerPing

@export var register_hitbox: Area3D
var is_pressed: bool = false

# Connect to the entry/release signals of the hitbox.
func _ready() -> void:
	if register_hitbox:
		register_hitbox.body_entered.connect(_on_register_area_body_entered)
		register_hitbox.body_exited.connect(_on_register_area_body_exited)
	else:
		push_error(String(self.name + " has no connected hitbox!"))


func _on_register_area_body_entered(body: Node3D) -> void:
	if not is_pressed:
		is_pressed = true
		press()

func _on_register_area_body_exited(body: Node3D) -> void:
	if not register_hitbox.has_overlapping_bodies():
		is_pressed = false
		release()


func press():
	print("Pressed")
	triggerPing.emit()

func release():
	print("Released")
	triggerPing.emit()
