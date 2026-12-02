extends Control

@onready var pause_menu = $"."
@onready var options_menu = $OptionsMenu

func _ready():
	options_menu.hide()

func _on_resume_pressed():
	get_tree().paused = false
	pause_menu.hide()

func _on_options_pressed():
	options_menu.show()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_retry_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
