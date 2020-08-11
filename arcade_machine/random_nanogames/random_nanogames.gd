###############################################################################
# Librerama                                                                   #
# Copyright (C) 2020 Michael Alexsander                                       #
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

extends Control


signal start_status_changed(is_disabled)

var _start_quantity := 1

var _nanogames_selected := []


func _ready() -> void:
	### Filter Setup ###

	var inputs :=\
			$HBoxContainer/NanogameRandomizer/VBoxContainer/Types/Inputs\
			as VBoxContainer
	for i in Nanogame.Inputs.size():
		var check_box := CheckBox.new()
		check_box.text = Nanogame.get_input_name(i)
		check_box.clip_text = true
		check_box.pressed = true
		check_box.rect_min_size.x = 400
		check_box.size_flags_horizontal = SIZE_SHRINK_CENTER
		inputs.add_child(check_box)

	var timers :=\
			$HBoxContainer/NanogameRandomizer/VBoxContainer/Types/Timers\
			as VBoxContainer
	for i in Nanogame.Timers.size():
		var check_box := CheckBox.new()
		check_box.text = Nanogame.get_timer_name(i)
		check_box.clip_text = true
		check_box.pressed = true
		check_box.rect_min_size.x = 400
		check_box.size_flags_horizontal = SIZE_SHRINK_CENTER
		timers.add_child(check_box)


	_update_empty_state()
	_update_nanogame_spots()

	# warning-ignore:return_value_discarded
	ArcadeManager.connect("community_mode_changed", self,
			"_on_arcade_manager_community_mode_changed")
	_on_arcade_manager_community_mode_changed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
		if not OS.has_feature("mobile"):
			($HBoxContainer/NanogameRandomizer/VBoxContainer/HBoxContainer/\
					Filter as LineEdit).grab_focus()

		emit_signal("start_status_changed", _nanogames_selected.empty() or\
				_nanogames_selected.size() < min(
						ArcadeManager.get_owned_official_nanogames().size()
						if not ArcadeManager.community_mode
						else ArcadeManager.get_community_nanogames().size(),
						_start_quantity))


func set_start_quantity(value: int) -> void:
	if value <= 0:
		push_error("Start quantity for random nanogames must be above '0'.")

		return

	_start_quantity = value

	_update_nanogame_spots()

	if _nanogames_selected.empty():
		return

	_nanogames_selected.clear()

	for i in ($HBoxContainer/NanogamesSelected/Panel/NanogamesActive\
			as VBoxContainer).get_children():
		i.queue_free()

	if is_visible_in_tree():
		emit_signal("start_status_changed",
				_nanogames_selected.size() < min(
						ArcadeManager.get_owned_official_nanogames().size()
						if not ArcadeManager.community_mode
						else ArcadeManager.get_community_nanogames().size(),
						value))


func get_nanogames_selected() -> Array:
	return _nanogames_selected.duplicate()


func _update_empty_state() -> void:
	var has_nanogames: bool =\
			not ArcadeManager.get_owned_official_nanogames().empty()\
			if not ArcadeManager.community_mode else\
			not ArcadeManager.get_community_nanogames().empty()

	($HBoxContainer/NanogameRandomizer/VBoxContainer/HBoxContainer/Filter\
			as LineEdit).editable = has_nanogames
	($HBoxContainer/NanogameRandomizer/VBoxContainer/HBoxContainer/Randomize\
			as Button).disabled = not has_nanogames
	($HBoxContainer/NanogameRandomizer/VBoxContainer/Types as HBoxContainer).\
			visible = has_nanogames

	var empty_message := $HBoxContainer/NanogameRandomizer/VBoxContainer/\
			EmptyMessage as RichTextLabel
	empty_message.visible = not has_nanogames

	if has_nanogames:
		return

	empty_message.rect_min_size.y = 0

	empty_message.clear()

	empty_message.push_align(RichTextLabel.ALIGN_CENTER)

	# translation-extract:"No nanogames available."
	empty_message.add_text(tr("No nanogames available."))
	empty_message.newline()

	if ArcadeManager.community_mode and OS.has_feature("pc"):
		# translation-extract:"Place them in the \"[url=%s]%s[/url]\"
		# directory,\nthen restart the game."
		# warning-ignore:return_value_discarded
		empty_message.append_bbcode(tr(
				"Place them in the \"[url=%s]%s[/url]\" directory," +
				"\nthen restart the game.") % [
						ProjectSettings.globalize_path(ArcadeManager.\
								COMMUNITY_NANOGAMES_PATH_USER),
						ArcadeManager.COMMUNITY_NANOGAMES_PATH_USER.\
						get_base_dir().get_file()])

	empty_message.pop()

	empty_message.rect_min_size.y = get_font("font").get_height() *\
			empty_message.text.split("\n").size() + 1


func _update_nanogame_spots() -> void:
	var nanogame_spots :=\
			$HBoxContainer/NanogamesSelected/Panel/NanogameSpots as TextureRect
	nanogame_spots.rect_position.y =\
			_nanogames_selected.size() * nanogame_spots.texture.get_size().x

	var height: float =\
			(min(ArcadeManager.get_owned_official_nanogames().size()
					if not ArcadeManager.community_mode else
					ArcadeManager.get_community_nanogames().size(),
					_start_quantity) - _nanogames_selected.size()) *\
			nanogame_spots.texture.get_size().x
	if height > 0:
		nanogame_spots.show()
		nanogame_spots.rect_size.y = height
	else:
		nanogame_spots.hide()


func _on_arcade_manager_community_mode_changed() -> void:
	_nanogames_selected.clear()

	for i in ($HBoxContainer/NanogamesSelected/Panel/NanogamesActive\
			as VBoxContainer).get_children():
		i.queue_free()

	_update_empty_state()
	_update_nanogame_spots()

	if is_visible_in_tree():
		emit_signal("start_status_changed", true)


func _on_Randomize_pressed() -> void:
	_nanogames_selected.clear()

	var filter_list: PoolStringArray =\
			($HBoxContainer/NanogameRandomizer/VBoxContainer/HBoxContainer/\
					Filter as LineEdit).text.split(",", false)

	var inputs_toggled := []
	for i in ($HBoxContainer/NanogameRandomizer/VBoxContainer/Types/Inputs\
			as VBoxContainer).get_children():
		# Skip the title.
		if not i is CheckBox:
			continue

		if i.pressed:
			inputs_toggled.append(i.get_index() - 1)

	var timers_toggled := []
	for i in ($HBoxContainer/NanogameRandomizer/VBoxContainer/Types/Timers\
			as VBoxContainer).get_children():
		# Skip the title.
		if not i is CheckBox:
			continue

		if i.pressed:
			timers_toggled.append(i.get_index() - 1)

	var nanogames: Array = ArcadeManager.get_owned_official_nanogames()\
			if not ArcadeManager.community_mode\
			else ArcadeManager.get_community_nanogames()
	nanogames.shuffle()


	### Nanogame Filtering ###

	for i in nanogames:
		var match_count := 0
		var is_full_match_obligatory := false

		if not filter_list.empty():
			var name_lower: String = i.get_name(true).to_lower()
			var kickoff_lower: String = i.get_kickoff(true).to_lower()
			var tags_lower: String = i.get_tags(ArcadeManager.community_mode or
					TranslationServer.get_locale() != "en_US").to_lower()
			var author_lower: String = i.get_author().to_lower()

			for j in filter_list:
				var is_filter_negative: bool = j.begins_with("-")
				var is_filter_obligatory: bool = j.begins_with("*")
				if is_filter_negative or is_filter_obligatory:
					j.erase(0, 1)

				if name_lower.find(j) != -1 or kickoff_lower.find(j) != -1 or\
						tags_lower.find(j) != -1 or\
						(ArcadeManager.community_mode and\
								author_lower.find(j) != -1):
					if is_filter_negative:
						match_count = 0

						break

					match_count += 1
				elif is_filter_obligatory:
					is_full_match_obligatory = true

					break

		if ((is_full_match_obligatory and match_count == filter_list.size()) or
				(not is_full_match_obligatory and
						(filter_list.empty() or match_count > 0))) and\
				inputs_toggled.has(i.get_input()) and\
				timers_toggled.has(i.get_timer()):
			_nanogames_selected.append(i)

			if _nanogames_selected.size() ==\
					min(nanogames.size(), _start_quantity):
				break


	var nanogames_active :=\
			$HBoxContainer/NanogamesSelected/Panel/NanogamesActive\
			as VBoxContainer
	var nanogames_active_size: int = nanogames_active.get_child_count()

	if nanogames_active_size < _nanogames_selected.size():
		for i in _nanogames_selected.size() - nanogames_active_size:
			var icon := TextureRect.new()
			icon.expand = true
			icon.texture = preload("res://arcade_machine/assets/unknown.svg")
			icon.hint_tooltip = "??????"
			icon.size_flags_horizontal = SIZE_EXPAND_FILL
			# Make the button a perfect square.
			icon.rect_min_size.y = nanogames_active.rect_size.x

			nanogames_active.add_child(icon)
	else:
		for i in nanogames_active_size - _nanogames_selected.size():
			nanogames_active.get_child(i).queue_free()

	_update_nanogame_spots()

	if _nanogames_selected.size() < min(nanogames.size(), _start_quantity):
		emit_signal("start_status_changed", true)

		($InsufficientNanogames as PopupDialog).popup_centered()
	else:
		emit_signal("start_status_changed", false)

	if nanogames_active_size > 0 and nanogames_active.visible:
		# Blink the icons to give a visual feedback that the nanogames have
		# been re-randomized.
		nanogames_active.visible = false

		($ActiveReappear as Timer).start()


func _on_EmptyMessage_meta_clicked(meta) -> void:
	# warning-ignore:return_value_discarded
	OS.shell_open(meta)


func _on_ArcadePopup_ok_pressed() -> void:
	var nanogames: Array = ArcadeManager.get_owned_official_nanogames()\
			if not ArcadeManager.community_mode\
			else ArcadeManager.get_community_nanogames()
	nanogames.shuffle()

	var start_quantity := int(min(nanogames.size(), _start_quantity))
	var nanogames_active :=\
			$HBoxContainer/NanogamesSelected/Panel/NanogamesActive\
			as VBoxContainer
	for i in nanogames:
		if _nanogames_selected.has(i):
			continue

		_nanogames_selected.append(i)

		var icon := TextureRect.new()
		icon.expand = true
		icon.texture = preload("res://arcade_machine/assets/unknown.svg")
		icon.size_flags_horizontal = SIZE_EXPAND_FILL
		# Make the button a perfect square.
		icon.rect_min_size.y = nanogames_active.rect_size.x

		nanogames_active.add_child(icon)

		if _nanogames_selected.size() == start_quantity:
			break

	_update_nanogame_spots()

	emit_signal("start_status_changed", false)
