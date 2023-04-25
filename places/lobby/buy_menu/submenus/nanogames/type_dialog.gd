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

extends SimpleDialog


var _nanogame_types := []

var _input_button := OptionButton.new()
var _timer_button := OptionButton.new()


func _ready() -> void:
	for i in Nanogame.Inputs.size():
		_nanogame_types.append([])
		for j in Nanogame.Timers.size():
			_nanogame_types[i].append(0)


	### Dialog Creation ###

	var options := VBoxContainer.new()
	options.alignment = BoxContainer.ALIGN_CENTER
	options.rect_min_size.x = 500
	options.size_flags_horizontal = SIZE_SHRINK_CENTER
	options.size_flags_vertical = SIZE_EXPAND_FILL

	var font_bold: DynamicFont = preload("res://fonts/font_bold.tres")

	var input_label := Label.new()
	# translation-extract:"Input:"
	input_label.text = "Input:"
	input_label.align = Label.ALIGN_CENTER
	input_label.add_font_override("font", font_bold)
	options.add_child(input_label)

	for i in Nanogame.Inputs.size():
		var icon: Texture
		match i:
			Nanogame.Inputs.NAVIGATION:
				icon = preload(
						"res://places/_assets/input_types_small/" +
								"navigation.svg")
			Nanogame.Inputs.ACTION:
				icon = preload(
						"res://places/_assets/input_types_small/action.svg")
			Nanogame.Inputs.NAVIGATION_ACTION:
				icon = preload("res://places/_assets/input_types_small/" +
						"navigation_action.svg")
			Nanogame.Inputs.DRAG_DROP:
				icon = preload(
						"res://places/_assets/input_types_small/drag_drop.svg")

		_input_button.add_icon_item(icon, Nanogame.get_input_name(i))
	options.add_child(_input_button)
	# warning-ignore:return_value_discarded
	_input_button.connect(
			"item_selected", self, "_on_input_button_item_selected")

	var timer_label := Label.new()
	# translation-extract:"Timer:"
	timer_label.text = "Timer:"
	timer_label.align = Label.ALIGN_CENTER
	timer_label.add_font_override("font", font_bold)
	options.add_child(timer_label)

	for i in Nanogame.Timers.size():
		var icon: Texture
		match i:
			Nanogame.Timers.OBJECTIVE:
				icon = preload("res://places/_assets/timer_objective.svg")
			Nanogame.Timers.SURVIVAL:
				icon = preload("res://places/_assets/timer_survival.svg")

		_timer_button.add_icon_item(icon, Nanogame.get_timer_name(i))
	options.add_child(_timer_button)

	add_control(options)


func set_type_quantity(input: int, timer: int, quantity: int) -> void:
	if input < 0 or input >= Nanogame.Inputs.size():
		push_error('Invalid input type of value "' + str(input) +
				'". Value must be between "0" and "' +
				str(Nanogame.Inputs.size() - 1) + '".')

		return
	if timer < 0 or timer >= Nanogame.Inputs.size():
		push_error('Invalid timer type of value "' + str(timer) +
				'". Value must be between "0" and "' +
				str(Nanogame.Timers.size() - 1) + '".')

		return
	if quantity < 0:
		push_error('Invalid quantity for types of value "' + str(quantity) +
				'", Value must be above or equal to "0"')

		return

	_nanogame_types[input][timer] = quantity
	_update_all_items()


func decrease_from_type(input: int, timer: int) -> void:
	if input < 0 or input >= Nanogame.Inputs.size():
		push_error('Invalid input type of value "' + str(input) +
				'". Value must be between "0" and "' +
				str(Nanogame.Inputs.size() - 1) + '".')

		return
	if timer < 0 or timer >= Nanogame.Inputs.size():
		push_error('Invalid timer type of value "' + str(timer) +
				'". Value must be between "0" and "' +
				str(Nanogame.Timers.size() - 1) + '".')

		return
	if _nanogame_types[input][timer] - 1 < 0:
		push_error('Quantity for input "' + str(input) + '" and timer "' +
				str(timer) + '" types is already empty.')

		return

	_nanogame_types[input][timer] -= 1
	_update_all_items()


func get_input() -> int:
	return _input_button.selected


func get_timer() -> int:
	return _timer_button.selected


func _update_all_items() -> void:
	for i in _nanogame_types.size():
		var is_empty := true
		for j in _nanogame_types[i]:
			if j > 0:
				is_empty = false

				break

		_input_button.set_item_disabled(i, is_empty)

	_update_timer_items()


func _update_timer_items() -> void:
	var should_change_selected: bool = _nanogame_types[_input_button.selected]\
			[_timer_button.selected] == 0
	for i in _nanogame_types[_input_button.selected].size():
		var is_empty: bool = _nanogame_types[_input_button.selected][i] == 0
		_timer_button.set_item_disabled(i, is_empty)

		if should_change_selected and not is_empty:
			_timer_button.select(i)


func _on_input_button_item_selected(_index: int) -> void:
	_update_timer_items()
