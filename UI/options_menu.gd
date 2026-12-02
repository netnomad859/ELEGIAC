extends Control

@onready var options_menu : Control = $"."
@onready var MasterAudioBus = AudioServer.get_bus_index("Master")
@onready var MusicAudioBus = AudioServer.get_bus_index("Music")
@onready var SFXAudioBus = AudioServer.get_bus_index("SFX")
const input_button_scene = preload("res://UI/input_button.tscn")
@onready var action_list : VBoxContainer = %ActionList
@onready var master_volume_slider : HSlider = %MasterVolumeSlider
@onready var music_volume_slider : HSlider = %MusicVolumeSlider
@onready var sfx_volume_slider : HSlider = %SFXVolumeSlider
@onready var windowed_toggle : CheckBox = %Windowed
@onready var fullscreen_toggle : CheckBox = %Fullscreen
@onready var borderless_toggle : CheckBox = %Borderless
@onready var mute_master : CheckBox = %MuteMaster
@onready var mute_music : CheckBox = %MuteMusic
@onready var mute_sfx : CheckBox = %MuteSFX
@onready var resolutions : OptionButton = %Resolutions


var is_remapping := false
var action_to_remap = null
var remapping_button = null

var input_actions = {
	"forward": "Forward",
	"backpedal": "Backpedal",
	"strafe_left": "Left",
	"strafe_right": "Right",
	"jump": "Jump",
	"grasp": "Interact",
}

#Updates settings to what they are in config file
func _ready():
	_load_keybinds_from_settings()
	_create_action_list()
	
	var video_settings = ConfigFileHandler.load_video_settings()
	
	
	print(video_settings.window_size)
	resolutions.selected = video_settings.window_size
	if video_settings.window_state == "windowed":
		set_windowed()
		windowed_toggle.button_pressed = true
	elif video_settings.window_state == "fullscreen":
		set_fullscreen()
		fullscreen_toggle.button_pressed = true
	elif video_settings.window_state == "borderless":
		set_borderless()
		borderless_toggle.button_pressed = true
	else:
		print("Invalid Window State")
	_on_resolutions_item_selected(video_settings.window_size)
	var audio_settings = ConfigFileHandler.load_audio_settings()
	master_volume_slider.value = min(audio_settings.master_volume, 1.0)
	music_volume_slider.value = min(audio_settings.music_volume, 1.0)
	sfx_volume_slider.value = min(audio_settings.sfx_volume, 1.0)
	mute_master.button_pressed = audio_settings.master_mute
	mute_music.button_pressed = audio_settings.music_mute
	mute_sfx.button_pressed = audio_settings.sfx_mute


#Hides Option Menu
func _on_back_pressed():
	options_menu.hide()

#Changes window size (does not actually effect resolution)
func _on_resolutions_item_selected(index):
	ConfigFileHandler.save_video_setting("window_size", index)
	match index:
		0:
			DisplayServer.window_set_size(Vector2i(3840,2160))
		1:
			DisplayServer.window_set_size(Vector2i(2560,1440))
		2:
			DisplayServer.window_set_size(Vector2i(1920,1080))
		3:
			DisplayServer.window_set_size(Vector2i(1600,900))
		4:
			DisplayServer.window_set_size(Vector2i(1280,720))
		5:
			DisplayServer.window_set_size(Vector2i(640,360))
	get_window().move_to_center()

#Sets game to windowed
func _on_windowed_toggled(toggled_on):
	if toggled_on:
		ConfigFileHandler.save_video_setting("window_state", "windowed")
		set_windowed()

func set_windowed():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,0)

#Sets game to fullscreen
func _on_fullscreen_toggled(toggled_on):
	if toggled_on:
		ConfigFileHandler.save_video_setting("window_state", "fullscreen")
		set_fullscreen()

func set_fullscreen():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

#Sets game to borderless windowed
func _on_borderless_toggled(toggled_on):
	if toggled_on:
		ConfigFileHandler.save_video_setting("window_state", "borderless")
		set_borderless()

#Makes the game borderless
func set_borderless():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,1)

#Adjusts Master Volume
func _on_master_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_db(MasterAudioBus, linear_to_db(value))
	AudioServer.set_bus_mute(MasterAudioBus, value < 0.05)

#Mutes Master Volume
func _on_mute_master_toggled(toggled_on):
	ConfigFileHandler.save_audio_setting("master_mute", toggled_on)
	AudioServer.set_bus_mute(MasterAudioBus, toggled_on)

#Adjusts Music Volume
func _on_music_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_db(MusicAudioBus, linear_to_db(value))
	AudioServer.set_bus_mute(MusicAudioBus, value < 0.05)

#Mutes Music
func _on_mute_music_toggled(toggled_on):
	ConfigFileHandler.save_audio_setting("music_mute", toggled_on)
	AudioServer.set_bus_mute(MusicAudioBus, toggled_on)

#Adjusts SFX Volume
func _on_sfx_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_db(SFXAudioBus, linear_to_db(value))
	AudioServer.set_bus_mute(SFXAudioBus, value < 0.05)

#Mutes SFX
func _on_mute_sfx_toggled(toggled_on):
	ConfigFileHandler.save_audio_setting("sfx_mute", toggled_on)
	AudioServer.set_bus_mute(SFXAudioBus, toggled_on)

#Creates keybind buttons
func _create_action_list():
	for item in action_list.get_children():
		item.queue_free()
	for action in input_actions:
		var button = input_button_scene.instantiate()
		var action_label = button.find_child("LabelAction")
		var input_label = button.find_child("LabelInput")
		action_label.text = input_actions[action]
		var events = InputMap.action_get_events(action)
		if events.size() > 0:
			input_label.text = events[0].as_text().trim_suffix(" (Physical)")
		else:
			input_label.text = ""
		action_list.add_child(button)
		button.pressed.connect(_on_input_button_pressed.bind(button, action))

#Handles pressing buttons to rebind keys
func _on_input_button_pressed(button, action):
	if not is_remapping:
		is_remapping = true
		action_to_remap = action
		remapping_button = button
		button.find_child("LabelInput").text = "Press Key to Bind..."

#Gets keypress when rebinding
func _input(event):
	if is_remapping:
		if (event is InputEventKey) or (event is InputEventMouseButton and event.pressed):
			if event is InputEventMouseButton and event.double_click:
				event.double_click = false
			InputMap.action_erase_events(action_to_remap)
			InputMap.action_add_event(action_to_remap, event)
			ConfigFileHandler.save_keybinding(action_to_remap, event)
			_update_action_list(remapping_button, event)
			is_remapping = false
			action_to_remap = null
			remapping_button = null
			accept_event()

#Updates key text
func _update_action_list(button, event):
	button.find_child("LabelInput").text = event.as_text().trim_suffix(" (Physical)")

#Resets keybinds to default
func _on_keybind_reset_pressed():
	InputMap.load_from_project_settings()
	for action in input_actions:
		var events = InputMap.action_get_events(action)
		if events.size() > 0:
			ConfigFileHandler.save_keybinding(action, events[0])
	_create_action_list()

#Saves master volume upon completing adjustment
func _on_master_volume_slider_drag_ended(value_changed):
	if value_changed:
		ConfigFileHandler.save_audio_setting("master_volume", master_volume_slider.value)

#Saves music volume upon completing adjustment
func _on_music_volume_slider_drag_ended(value_changed):
	if value_changed:
		ConfigFileHandler.save_audio_setting("music_volume", music_volume_slider.value)

#Saves sound effects volume upon completing adjustment
func _on_sfx_volume_slider_drag_ended(value_changed):
	if value_changed:
		ConfigFileHandler.save_audio_setting("sfx_volume", sfx_volume_slider.value)

#Loads keybinds from config file
func _load_keybinds_from_settings():
	var keybinds = ConfigFileHandler.load_keybinding()
	for action in keybinds.keys():
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, keybinds[action])
