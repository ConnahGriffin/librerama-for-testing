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

extends TextDialog


var _is_waiting_input := false

var _has_joypad := false

var _input_name := ""
var _event: InputEvent


func _ready() -> void:
	super._ready()

	update_on_translation_change = false

	min_size = Vector2(700, 300)
	reset_size()

	set_confirmation_mode(true)

	set_process_input(false)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_VISIBILITY_CHANGED:
			if visible:
				_is_waiting_input = true

				_has_joypad = GameManager.is_using_joypad()

				_input_name = ""
				_event = null

				_update_text()

				set_ok_enabled(false)
			else:
				_is_waiting_input = false
		NOTIFICATION_TRANSLATION_CHANGED:
			_update_text()


func _input(event: InputEvent) -> void:
	super._input(event)

	if not _is_waiting_input or not visible:
		return

	if _has_joypad:
		if not event is InputEventJoypadButton and\
				not event is InputEventJoypadMotion:
			return
	elif not event is InputEventKey:
		return

	if event.is_action("pause"):
		_update_text(true)

		return

	gui_release_focus()

	if event is InputEventJoypadMotion:
		if abs(event.axis_value) < NanogamePlayer.JOYSTICK_DEADZONE:
			return

		event.axis_value = -1 if event.axis_value < 0 else 1
	else:
		event.pressed = true

	_is_waiting_input = false

	_event = event

	_update_text()

	set_ok_enabled(true)
	give_close_focus.call_deferred()


func _update_text(is_invalid:=false) -> void:
	var instructions := ""
	if is_invalid:
		instructions = tr("Invalid input, try another.")
	elif _event == null:
		instructions = tr("Press the desired new input in your joypad.")\
				if _has_joypad else\
				tr("Press the desired new input in your keyboard.")
	else:
		instructions = tr("Is this the new desired input?")

	var input_status := ""
	if is_invalid:
		input_status = "[color=#" + Color.TOMATO.to_html() + "]" +\
				tr("[Invalid Input]") + "[/color]"
	elif _event == null:
		input_status = "[color=silver]" + tr("[None Selected]") + "[/color]"
	else:
		if GameManager.is_using_joypad():
			input_status = format_joypad_input_text(_event)
		elif _event is InputEventKey:
			input_status = _event.as_text_keycode()

			if input_status == "Space":
				input_status = tr("Space", "Keyboard")

		_input_name = input_status

	set_text("[center]" + tr(instructions) + "\n\n[b]" + tr(input_status) +
			"[/b][/center]")


func format_joypad_input_text(event: InputEvent) -> String:
	if not event is InputEventJoypadButton and\
			not event is InputEventJoypadMotion:
		return ""

	var input_text: String = event.as_text()
	input_text = input_text.substr(input_text.find("(") + 1)

	var end: int = input_text.find(",")
	if end == -1:
		end = input_text.find(")")
	input_text = input_text.split(input_text[end])[0]

	return input_text


func get_input() -> InputEvent:
	return _event


func get_input_name() -> String:
	return _input_name
