###############################################################################
# Librerama                                                                   #
# Copyright (C) 2022 Michael Alexsander                                       #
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


# Emitted by a nanogame button being pressed.
# warning-ignore:unused_signal
signal nanogame_selected(nanogame)

const LIST_QUANTITY = 4

var _nanogames := []
var _nanogames_filtered := []

var _page_current := 0

var _is_updating_nanogame_buttons := false

var _search := LineEdit.new()
var _nanogame_list := VBoxContainer.new()
var _empty_message := Label.new()

var _first_button := Button.new()
var _previous_button := Button.new()
var _next_button := Button.new()
var _last_button := Button.new()
var _pages := Label.new()


func _ready() -> void:
	set_process_input(false)

	# translation-extract:"Search"
	_search.clear_button_enabled = true
	_search.placeholder_text = "Search"
	_search.caret_blink = true
	add_control(_search)

	# Defer it, to avoid wrong button handling when typing too fast.
	# warning-ignore:return_value_discarded
	_search.connect("text_changed", self, "_on_search_text_changed", [],
			CONNECT_DEFERRED)

	var panel := Panel.new()
	panel.size_flags_vertical = SIZE_EXPAND_FILL

	_nanogame_list.set_anchors_and_margins_preset(
			PRESET_WIDE, PRESET_MODE_MINSIZE, 8)
	panel.add_child(_nanogame_list)

	# translation-extract:"No nanogames found."
	_empty_message.text = "No nanogames found."
	_empty_message.align = Label.ALIGN_CENTER
	_empty_message.valign = Label.VALIGN_CENTER
	_empty_message.set_anchors_preset(Control.PRESET_WIDE)
	panel.add_child(_empty_message)

	add_control(panel)

	var page_buttons := HBoxContainer.new()

	_first_button.icon =\
			preload("res://places/_assets/pagination/first_page.svg")
	page_buttons.add_child(_first_button)
	# warning-ignore:return_value_discarded
	_first_button.connect("pressed", self, "_on_first_pressed")

	_previous_button.icon =\
			preload("res://places/_assets/pagination/previous_page.svg")
	page_buttons.add_child(_previous_button)
	# warning-ignore:return_value_discarded
	_previous_button.connect("pressed", self, "_on_previous_pressed")

	_pages.align = Label.ALIGN_CENTER
	_pages.size_flags_horizontal = SIZE_EXPAND_FILL
	page_buttons.add_child(_pages)

	_next_button.icon =\
			preload("res://places/_assets/pagination/next_page.svg")
	page_buttons.add_child(_next_button)
	# warning-ignore:return_value_discarded
	_next_button.connect("pressed", self, "_on_next_pressed")

	_last_button.icon =\
			preload("res://places/_assets/pagination/last_page.svg")
	page_buttons.add_child(_last_button)
	# warning-ignore:return_value_discarded
	_last_button.connect("pressed", self, "_on_last_pressed")

	add_control(page_buttons)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_VISIBILITY_CHANGED:
			set_process_input(visible)

			if visible:
				_focus_correct_ui_element()
		NOTIFICATION_TRANSLATION_CHANGED:
			_sort_nanogames()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu_search"):
		# Delay focus grab to avoid entering the typed key into the search box.
		yield(get_tree(), "idle_frame")
		_search.grab_focus()


func set_nanogames(nanogames: Array) -> void:
	_nanogames = nanogames
	_sort_nanogames()


func remove_nanogame(nanogame: Nanogame) -> void:
	if not _nanogames.has(nanogame):
		push_error('The nanogame "' + nanogame.get_name() +
				'" is not present at the list of specific nanogames to buy.')

		return

	_nanogames.erase(nanogame)
	_nanogames_filtered.erase(nanogame)
	_update_nanogame_list()


func _focus_correct_ui_element() -> void:
	if GameManager.get_control_type() == GameManager.ControlTypes.KEYBOARD:
		_search.grab_focus()
	elif _nanogame_list.get_child_count() > 0:
		_nanogame_list.get_child(0).grab_focus()


func _sort_nanogames() -> void:
	var nanogames_sorted := []

	for i in _nanogames:
		var nanogame: Nanogame = i
		var nanogame_name: String = tr(nanogame.get_name()).to_lower()
		var is_inserted := false

		for j in nanogames_sorted.size():
			if nanogame_name < tr(nanogames_sorted[j].get_name()).to_lower():
				nanogames_sorted.insert(j, nanogame)
				is_inserted = true

				break

		if not is_inserted:
			nanogames_sorted.append(nanogame)

	_nanogames = nanogames_sorted

	_update_filtered_nanogames()


func _update_filtered_nanogames() -> void:
	_nanogames_filtered = _nanogames.duplicate()

	var has_nanogames := not _nanogames_filtered.empty()
	if has_nanogames:
		var search_text: String = _search.text.to_lower()
		if not search_text.empty():
			var nanogame_index := 0
			while true:
				if _nanogames_filtered[nanogame_index].get_name(true).\
						to_lower().find(search_text) == -1:
					_nanogames_filtered.remove(nanogame_index)
				else:
					nanogame_index += 1

				if nanogame_index > _nanogames_filtered.size() - 1:
					break

	# Defer it, to avoid wrong button handling when typing too fast.
	call_deferred("_update_nanogame_list")


func _update_nanogame_list() -> void:
	# Avoid visual glitches when updating at the same frame.
	if _is_updating_nanogame_buttons:
		return

	var had_focus := false

	for i in _nanogame_list.get_children():
		if i.has_focus():
			had_focus = true

		i.queue_free()

	_is_updating_nanogame_buttons = true

	# Wait for the buttons to be freed.
	yield(get_tree(), "idle_frame")

	_is_updating_nanogame_buttons = false

	var page_max :=\
			int(ceil(_nanogames_filtered.size() / float(LIST_QUANTITY)))
	if _page_current == -1 or _page_current > page_max - 1:
		_page_current = page_max
		if page_max > 0:
			_page_current -= 1

	_first_button.disabled = _page_current == 0
	_previous_button.disabled = _page_current == 0
	_next_button.disabled = _page_current >= page_max - 1
	_last_button.disabled = _page_current >= page_max - 1
	_pages.text = str(_page_current + 1 if page_max > 0
			else _page_current) + " / " + str(page_max)

	if _nanogames_filtered.empty():
		_empty_message.show()

		if had_focus:
			_focus_correct_ui_element()

		return

	_empty_message.hide()

	var nanogame_index: int = _page_current * LIST_QUANTITY
	var nanogame_index_max := int(min(_nanogames_filtered.size(),
			(_page_current + 1) * LIST_QUANTITY)) - 1
	while true:
		var new_button := Button.new()
		var nanogame: Nanogame = _nanogames_filtered[nanogame_index]

		new_button.icon = nanogame.get_icon()
		new_button.expand_icon = true
		new_button.size_flags_vertical = SIZE_EXPAND_FILL
		_nanogame_list.add_child(new_button)

		# Use a `Label` node instead of the button's own text so the name is
		# fully centered.
		var label := Label.new()
		label.text = nanogame.get_name(true)
		label.align = Label.ALIGN_CENTER
		label.valign = Label.VALIGN_CENTER
		label.set_anchors_preset(Control.PRESET_WIDE)
		new_button.add_child(label)

		# warning-ignore:return_value_discarded
		new_button.connect("pressed", self, "emit_signal",
				["nanogame_selected", nanogame])

		if nanogame_index == nanogame_index_max:
			break

		nanogame_index += 1

	# Add spacers to keep the buttons at the same size in the list.
	while _nanogame_list.get_child_count() < LIST_QUANTITY:
		var space := Control.new()
		space.size_flags_vertical = SIZE_EXPAND_FILL
		_nanogame_list.add_child(space)

	if had_focus:
		_focus_correct_ui_element()


func _on_search_text_changed(_new_text: String) -> void:
	_update_filtered_nanogames()


func _on_first_pressed() -> void:
	_page_current = 0

	_update_nanogame_list()


func _on_previous_pressed() -> void:
	_page_current -= 1

	_update_nanogame_list()


func _on_next_pressed() -> void:
	_page_current += 1

	_update_nanogame_list()


func _on_last_pressed() -> void:
	_page_current = -1

	_update_nanogame_list()
