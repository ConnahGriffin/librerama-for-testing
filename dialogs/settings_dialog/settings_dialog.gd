###############################################################################
# Librerama                                                                   #
# Copyright (C) 2023 Michael Alexsander                                       #
#-----------------------------------------------------------------------------#
# This file is part of Librerama.                                             #
#                                                                             #
# Librerama is free software: you can redistribute it and/or modify           #
# it under the terms of the GNU General Public License as published by        #
# the Free Software Foundation, either version 3 of the License, or           #
# (at your option) any later version.                                         #
#                                                                             #
# Librerama is distributed in the hope that it will be useful,                #
# but WITHOUT ANY WARRANTY; without even the implied warranty of              #
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the               #
# GNU General Public License for more details.                                #
#                                                                             #
# You should have received a copy of the GNU General Public License           #
# along with Librerama.  If not, see <http://www.gnu.org/licenses/>.          #
###############################################################################

extends TabDialog


var _language_button := OptionButton.new()

var _inputs_section := VBoxContainer.new()
var _control_type_button := OptionButton.new()
var _input_buttons := ButtonGroup.new()
var _input_dialog :=\
		preload("res://dialogs/simple_dialog/simple_dialog.tscn").\
		instantiate() as SimpleDialog

var _switch_touch_controls := CheckBox.new()

var _volume_buttons: Array[CheckButton] = []


func _ready() -> void:
	super._ready()

	var is_not_mobile: bool = not OS.has_feature("mobile")

	### General ###

	var general := VBoxContainer.new()

	var language_container := HBoxContainer.new()
	general.add_child(language_container)

	var language_label := Label.new()
	language_label.text = tr("Language:")
	language_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	language_label.clip_text = true
	language_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_label.size_flags_vertical = Control.SIZE_FILL
	language_label.theme_type_variation = "LabelBold"
	language_container.add_child(language_label)

	_language_button.clip_text = true
	_language_button.custom_minimum_size.x = 400
	_language_button.add_item(tr("System Default"))
	_language_button.add_separator()

	var translations := []
	for i in ProjectSettings.get_setting("locale/translations"):
		translations.append(load(i))

	var is_locale_system_default := GameManager.is_locale_system_default()
	var selected_id := 2 # Skip the "System Default" and the separator IDs.
	for i in ProjectSettings.get_setting("locale/locale_filter")[1]:
		var item_name: String = TranslationServer.get_locale_name(i)

		if i != "en":
			for j in translations:
				if j.locale == i:
					var locale_name: String = j.get_message(item_name)
					if not locale_name.is_empty():
						item_name = locale_name

					break

		_language_button.add_item(item_name)

		if is_locale_system_default:
			continue

		if i == TranslationServer.get_locale():
			_language_button.selected = selected_id
		else:
			selected_id += 1
	if is_locale_system_default:
		_language_button.selected = 0

	language_container.add_child(_language_button)
	_language_button.item_selected.connect(_on_language_button_item_selected)

	if is_not_mobile:
		var fullscreen_window := CheckBox.new()
		fullscreen_window.text = tr("Fullscreen Window")
		fullscreen_window.clip_text = true
		fullscreen_window.button_pressed =\
				get_tree().root.mode == Window.MODE_EXCLUSIVE_FULLSCREEN
		general.add_child(fullscreen_window)
		fullscreen_window.toggled.connect(_on_fullscreen_window_toggled)

	var pause_focus_lost := CheckBox.new()
	pause_focus_lost.text = tr("Pause When the Game Loses Focus")
	pause_focus_lost.clip_text = true
	pause_focus_lost.button_pressed =\
			ProjectSettings.get_setting("game_settings/pause_focus_lost")
	general.add_child(pause_focus_lost)
	pause_focus_lost.toggled.connect(_on_pause_focus_lost_toggled)

	if is_not_mobile:
		var mute_focus_lost := CheckBox.new()
		mute_focus_lost.text = tr("Mute When the Game Loses Focus")
		mute_focus_lost.clip_text = true
		mute_focus_lost.button_pressed =\
				ProjectSettings.get_setting("game_settings/mute_focus_lost")
		general.add_child(mute_focus_lost)
		mute_focus_lost.toggled.connect(_on_mute_focus_lost_toggled)

	var show_community_warning := CheckBox.new()
	show_community_warning.text = tr("Show Warning About Community Nanogames")
	show_community_warning.clip_text = true
	show_community_warning.button_pressed =\
			ProjectSettings.get_setting("game_settings/show_community_warning")
	general.add_child(show_community_warning)
	show_community_warning.toggled.connect(_on_show_community_warning_toggled)

	add_tab(tr("General"), general)


	### Controls ###

	var controls := VBoxContainer.new()

	var control_type_container := HBoxContainer.new()
	controls.add_child(control_type_container)

	var control_type_label := Label.new()
	control_type_label.text = tr("Main Control:")
	control_type_label.clip_text = true
	control_type_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control_type_label.theme_type_variation = "LabelBold"
	control_type_container.add_child(control_type_label)

	_control_type_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_control_type_button.add_item(tr("Automatic"))
	_control_type_button.add_separator()
	_control_type_button.add_item(tr("Touchscreen"))
	_control_type_button.add_item(tr("Joypad"))
	_control_type_button.add_item(tr("Joypad and Touchscreen"))
	if is_not_mobile:
		_control_type_button.add_item(tr("Keyboard and Mouse"))

	var main_control: int = GameManager.main_control
	# Skip the separator ID if necessary.
	_control_type_button.selected =\
			main_control if main_control == 0 else main_control + 1

	control_type_container.add_child(_control_type_button)
	_control_type_button.item_selected.connect(
			_on_control_type_button_item_selected)

	var control_separator := HSeparator.new()
	controls.add_child(control_separator)

	_switch_touch_controls.text = tr("Switch Touch Controls Positions")
	_switch_touch_controls.clip_text = true
	_switch_touch_controls.button_pressed = ProjectSettings.get_setting(
			"game_settings/switch_touch_controls")
	_switch_touch_controls.hide()
	controls.add_child(_switch_touch_controls)
	_switch_touch_controls.toggled.connect(_on_switch_touch_controls_toggled)

	var nanogame_input_actions: Array[String] =\
			GameManager.get_nanogame_input_actions()
	var inputs := {
		tr("Up:"): nanogame_input_actions[0],
		tr("Down:"): nanogame_input_actions[1],
		tr("Left:"): nanogame_input_actions[2],
		tr("Right:"): nanogame_input_actions[3],
		tr("Action:"): nanogame_input_actions[4],
	}

	var input_buttons_container := GridContainer.new()
	input_buttons_container.columns = 2
	_inputs_section.add_child(input_buttons_container)

	for i in inputs.keys():
		var label := Label.new()
		label.text = i
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.theme_type_variation = "LabelBold"
		input_buttons_container.add_child(label)

		var input_button := Button.new()
		input_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		input_button.toggle_mode = true
		input_button.button_group = _input_buttons
		input_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		input_button.set_meta("action", inputs[i])
		input_buttons_container.add_child(input_button)
		input_button.pressed.connect(_input_dialog.popup_centered)

	_inputs_section.hide()
	controls.add_child(_inputs_section)

	_input_dialog.set_script(
			preload("res://dialogs/settings_dialog/input_dialog.gd"))
	_inputs_section.add_child(_input_dialog)
	_input_dialog.ok_pressed.connect(_on_input_dialog_ok_pressed)
	_input_dialog.closed.connect(_on_input_dialog_closed)
	_input_dialog.hide()

	GameManager.control_type_changed.connect(_update_inputs_section)
	_update_inputs_section()

	add_tab(tr("Controls"), controls)


	### Volume ###

	var volume := VBoxContainer.new()

	for i in AudioServer.bus_count:
		if i == 0:
			continue # Skip "Master" bus.

		var volume_button_container := HBoxContainer.new()
		volume.add_child(volume_button_container)

		var label := Label.new()
		# translation-extract:"Everything:"
		# translation-extract:"Music:"
		# translation-extract:"Effects:"
		label.text = AudioServer.get_bus_name(i) + ":"
		label.clip_text = true
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.theme_type_variation = "LabelBold"
		volume_button_container.add_child(label)

		var volume_button := CheckButton.new()
		volume_button.button_pressed = not AudioServer.is_bus_mute(i)
		_volume_buttons.append(volume_button)
		volume_button_container.add_child(volume_button)
		volume_button.toggled.connect(_on_volume_button_toggled.bind(i))

		var slider := HSlider.new()
		slider.max_value = 1
		slider.step = 0.01
		slider.value = db_to_linear(AudioServer.get_bus_volume_db(i))
		volume.add_child(slider)
		slider.value_changed.connect(_on_volume_slider_value_changed.bind(i))

	_update_volume_buttons()

	add_tab(tr("Volume"), volume)


	tab_changed.connect(_on_tab_changed)


func _notification(what: int):
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_update_inputs_section()


func _update_inputs_section() -> void:
	var control_type: int = GameManager.get_control_type()

	_switch_touch_controls.visible =\
			control_type == GameManager.ControlTypes.TOUCH

	_inputs_section.visible = not _switch_touch_controls.visible
	if not _inputs_section.visible:
		return

	var has_joypad: bool = GameManager.is_using_joypad()
	for i in _input_buttons.get_buttons():
		for j in InputMap.action_get_events(i.get_meta("action")):
			if has_joypad:
				if not j is InputEventJoypadButton and\
						not j is InputEventJoypadMotion:
					continue

				# translation-extract:"D-pad Up"
				# translation-extract:"D-pad Down"
				# translation-extract:"D-pad Left"
				# translation-extract:"D-pad Right"
				# translation-extract:"Top Action"
				# translation-extract:"Bottom Action"
				# translation-extract:"Left Action"
				# translation-extract:"Right Action"
				i.text = _input_dialog.format_joypad_input_text(j)

				break
			elif j is InputEventKey:
				# translation-extract:"Up"
				# translation-extract:"Down"
				# translation-extract:"Left"
				# translation-extract:"Right"
				i.text = j.as_text_keycode()

				if i.text == "Space":
					i.text = tr("Space", "Keyboard")

				break


func _update_volume_buttons() -> void:
	for i in _volume_buttons.size():
		_volume_buttons[i].text = str(int(db_to_linear(
				AudioServer.get_bus_volume_db(i + 1)) * 100)) + "%"


func _on_tab_changed(tab: int) -> void:
	match tab:
		0: # "General".
			_language_button.grab_focus()
		1: # "Controls".
			_control_type_button.grab_focus()
		2: # "Volume".
			_volume_buttons.front().grab_focus()


func _on_language_button_item_selected(id: int) -> void:
	if id == 0:
		GameManager.set_locale_system_default()
	else:
		# Change ID to ignore the "System Default" and separator items.
		TranslationServer.set_locale(ProjectSettings.get_setting(
				"locale/locale_filter")[1][id - 2])

	GameManager.save_settings()


func _on_fullscreen_window_toggled(button_pressed: bool) -> void:
	get_tree().root.mode = Window.MODE_EXCLUSIVE_FULLSCREEN if button_pressed\
			else Window.MODE_WINDOWED

	GameManager.save_settings()


func _on_pause_focus_lost_toggled(button_pressed: bool) -> void:
	ProjectSettings.set_setting(
			"game_settings/pause_focus_lost", button_pressed)

	GameManager.save_settings()


func _on_mute_focus_lost_toggled(button_pressed: bool) -> void:
	ProjectSettings.set_setting(
			"game_settings/mute_focus_lost", button_pressed)

	GameManager.save_settings()


func _on_show_community_warning_toggled(button_pressed: bool) -> void:
	ProjectSettings.set_setting(
			"game_settings/show_community_warning", button_pressed)

	GameManager.save_settings()


func _on_control_type_button_item_selected(id: int) -> void:
	# Change ID to ignore the separator item.
	if id != GameManager.ControlTypes.AUTOMATIC:
		id -= 1

	GameManager.main_control = id

	_update_inputs_section()

	GameManager.save_settings()


func _on_switch_touch_controls_toggled(button_pressed: bool) -> void:
	ProjectSettings.set_setting(
			"game_settings/switch_touch_controls", button_pressed)

	GameManager.save_settings()


func _on_volume_button_toggled(button_pressed: bool, bus: int) -> void:
	AudioServer.set_bus_mute(bus, not button_pressed)

	GameManager.save_settings()


func _on_volume_slider_value_changed(value: float, bus: int) -> void:
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))

	_update_volume_buttons()

	GameManager.save_settings()


func _on_input_dialog_ok_pressed() -> void:
	var input_button: Button = _input_buttons.get_pressed_button()

	var action_name: String = input_button.get_meta("action")
	if GameManager.get_control_type() == GameManager.ControlTypes.KEYBOARD:
		var events: Array[InputEvent] = InputMap.action_get_events(action_name)
		InputMap.action_erase_events(action_name)

		events[0].keycode = _input_dialog.get_input().keycode
		for i in events:
			InputMap.action_add_event(action_name, i)
	else:
		InputMap.action_erase_event(
				action_name, InputMap.action_get_events(action_name)[1])
		InputMap.action_add_event(action_name, _input_dialog.get_input())

	input_button.text = _input_dialog.get_input_name()

	GameManager.save_settings()


func _on_input_dialog_closed() -> void:
	_input_buttons.get_pressed_button().button_pressed = false
