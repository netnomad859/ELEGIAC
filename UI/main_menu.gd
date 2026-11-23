extends Control

@export_file() var first_level

@onready var button_quit: Button = %ButtonQuit


func _ready() -> void:
	if OS.has_feature('web'):
		button_quit.hide()


func _on_button_play_pressed() -> void:
	get_tree().change_scene_to_file(first_level)


func _on_button_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://UI/credits.tscn")


func _on_button_quit_pressed() -> void:
	get_tree().quit()
