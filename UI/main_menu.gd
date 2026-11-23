extends Control

@onready var button_quit: Button = %ButtonQuit


func _ready() -> void:
	if OS.has_feature('web'):
		button_quit.hide()


func _on_button_quit_pressed() -> void:
	get_tree().quit()
