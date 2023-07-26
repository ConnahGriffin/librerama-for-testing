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


signal practice_mode_started(nanogame: Nanogame, difficulty: int)

var _about := RichTextLabel.new()
var _thirdparty := RichTextLabel.new()
var _practice_button := MenuButton.new()

var _nanogame: Nanogame


func _ready() -> void:
	### About ###

	_about.bbcode_enabled = true
	_about.focus_mode = Control.FOCUS_ALL

	add_tab(tr("About"), _about)

	_about.meta_clicked.connect(OS.shell_open)


	### Practice Mode ###

	var practice_container := VBoxContainer.new()

	var practice_label := Label.new()
	practice_label.text = tr("The practice mode lets your sharpen your " +
			"skills on a particular nanogame, without needing to worry " +
			"about energy points.\n\nBe aware that tickets will not be " +
			"given, and statistics will not be updated.")
	practice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	practice_container.add_child(practice_label)
	practice_label.size_flags_vertical = Control.SIZE_EXPAND_FILL

	_practice_button.flat = false
	_practice_button.text = tr("Choose Start Difficulty")
	_practice_button.focus_mode = Control.FOCUS_ALL
	_practice_button.custom_minimum_size.x = 250
	_practice_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_practice_button.theme_type_variation = "ButtonPositive"
	_practice_button.get_popup().theme_type_variation = "PopupMenuPositive"
	practice_container.add_child(_practice_button)

	_update_practice_menu()

	add_tab(tr("Practice Mode"), practice_container)

	_practice_button.get_popup().visibility_changed.connect(
			_on_practice_menu_visibility_changed)
	_practice_button.get_popup().id_pressed.connect(
			_on_practice_menu_id_pressed)


	### Third-party ###

	_thirdparty.bbcode_enabled = true
	_thirdparty.focus_mode = Control.FOCUS_ALL

	add_tab(tr("Third-party"), _thirdparty)

	_thirdparty.meta_clicked.connect(OS.shell_open)


	tab_changed.connect(_on_tab_changed)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_VISIBILITY_CHANGED:
			if not visible:
				_nanogame = null

				reset()
		NOTIFICATION_TRANSLATION_CHANGED:
			_update_practice_menu()

			if _nanogame != null:
				popup_nanogame(_nanogame)


func popup_nanogame(nanogame: Nanogame) -> void:
	if not nanogame.has_data():
		push_error("Can't show information about a nanogame without data.")

		return

	_nanogame = nanogame

	### About ##

	_about.scroll_to_line(0)
	_about.clear()

	_about.push_paragraph(HORIZONTAL_ALIGNMENT_CENTER)

	_about.push_color(Color.WHITE
			if not nanogame.get_nanogame_name().is_empty() else Color.SILVER)
	_about.push_bold()
	_about.add_text(nanogame.get_nanogame_name(true) if not nanogame.\
			get_nanogame_name().is_empty() else tr("[No Name]"))
	_about.pop()
	_about.pop()
	_about.newline()

	_about.push_color(Color.WHITE if not nanogame.get_kickoff().is_empty()
			else Color.SILVER)
	_about.push_italics()
	_about.add_text(tr('"%s"') % nanogame.get_kickoff(true)
			if not nanogame.get_kickoff().is_empty() else tr("[No Kickoff]"))
	_about.pop()
	_about.pop()
	_about.newline()

	_about.push_color(Color.WHITE if not nanogame.get_author().is_empty()
			else Color.SILVER)
	_about.add_text(tr("By %s") % nanogame.get_author()
			if not nanogame.get_author().is_empty() else tr("[No Author]"))
	_about.pop()
	_about.newline()

	if not nanogame.get_source().is_empty():
		_about.push_meta(nanogame.get_source())
		_about.add_text(tr("Source"))
		_about.pop()
	else:
		_about.push_color(Color.SILVER)
		_about.add_text(tr("[No Source]"))
		_about.pop()

	_about.pop()
	_about.newline()

	_about.newline()

	_about.push_color(Color.WHITE if not nanogame.get_description().is_empty()
			else Color.SILVER)
	_about.add_text(nanogame.get_description(true) if not nanogame.\
			get_description().is_empty() else tr("[No Description]"))
	_about.pop()
	_about.newline()

	_about.newline()

	_about.append_text(tr("[b]Input:[/b] %s") %
			tr(Nanogame.get_input_name(nanogame.get_input())))
	_about.newline()

	_about.append_text(tr("[b]Timer:[/b] %s") %
			tr(Nanogame.get_timer_name(nanogame.get_timer())))
	_about.newline()

	_about.append_text(tr("[b]Tags:[/b] %s") %
			(nanogame.get_tags(ArcadeManager.community_mode or
							TranslationServer.get_locale() != "en_US")
					if not nanogame.get_tags().is_empty() else
					("[color=silver]" + tr("[None]") + "[/color]")))
	_about.newline()

	_about.append_text(tr("[b]Code License:[/b] %s") % ("[url=%s]%s[/url]" %
			[Nanogame.get_license_link(nanogame.get_license_code()),
					Nanogame.get_license_name(nanogame.get_license_code())]
			if not Nanogame.get_license_link(
					nanogame.get_license_code()).is_empty() else
			Nanogame.get_license_name(nanogame.get_license_code())))
	_about.newline()

	_about.append_text(tr("[b]Assets License:[/b] %s") % ("[url=%s]%s[/url]" %
			[Nanogame.get_license_link(nanogame.get_license_assets()),
					Nanogame.get_license_name(nanogame.get_license_assets())]
			if not Nanogame.get_license_link(
					nanogame.get_license_assets()).is_empty() else
			Nanogame.get_license_name(nanogame.get_license_assets())))


	### Third-party ###

	_thirdparty.scroll_to_line(0)
	_thirdparty.clear()

	var index_max: int
	var index_current: = 0
	if not nanogame.get_thirdparty().is_empty():
		# TODO: Implement checking of right-to-left languages.
		# Use a non-breaking space, so long names are still kept besides the
		# bullet point.
		var bullet_point := "•" + char(0032) + "%s"
		index_max = nanogame.get_thirdparty().size() - 1
		for i in nanogame.get_thirdparty():
			_thirdparty.push_bold()
			_thirdparty.add_text(bullet_point %
					i["name"] if not i["name"].is_empty() else tr("[No Name]"))
			_thirdparty.pop()
			_thirdparty.newline()

			_thirdparty.push_indent(2)

			_thirdparty.add_text(tr("By %s") % i["author"]
					if not i["author"].is_empty() else tr("[No Author]"))
			_thirdparty.newline()

			if not Nanogame.get_license_link(i["license"]).is_empty():
				_thirdparty.push_meta(Nanogame.get_license_link(i["license"]))
				_thirdparty.add_text(Nanogame.get_license_name(i["license"]))
				_thirdparty.pop()
			else:
				_thirdparty.add_text(Nanogame.get_license_name(i["license"]))
			_thirdparty.newline()

			if not i["source"].is_empty():
				_thirdparty.push_meta(i["source"])
				_thirdparty.add_text(tr("Source"))
				_thirdparty.pop()
			else:
				_thirdparty.add_text(tr("[No Source]"))

			_thirdparty.pop()

			if index_current < index_max:
				_thirdparty.newline()
				_thirdparty.newline()

				index_current += 1
	else:
		_thirdparty.push_paragraph(HORIZONTAL_ALIGNMENT_CENTER)
		_thirdparty.add_text(tr("No third-party resources used."))
		_thirdparty.pop()

	popup_centered()


func _update_practice_menu() -> void:
	# Wait for the button to be ready if called right at the start.
	if _practice_button == null:
		await get_tree().idle_frame

	var practice_menu: PopupMenu = _practice_button.get_popup()
	practice_menu.clear()

	for i in NanogamePlayer.DIFFICULTY_MAX:
		practice_menu.add_item(
				tr("Difficulty %d") % (i + NanogamePlayer.DIFFICULTY_MIN))
		practice_menu.set_item_id(i, i + NanogamePlayer.DIFFICULTY_MIN)


func _on_tab_changed(tab: int) -> void:
	match tab:
		0:
			_about.grab_focus()
		1: # "Practice Mode".
			_practice_button.grab_focus()
		2:
			_thirdparty.grab_focus()


func _on_practice_menu_visibility_changed() -> void:
	var practice_menu: PopupMenu = _practice_button.get_popup()
	if practice_menu.visible:
		# Adjust the position so it's spawn above the button, to avoid it
		# hugging the bottom of the screen.
		practice_menu.position.y -=\
				int(_practice_button.size.y + practice_menu.size.y)


func _on_practice_menu_id_pressed(id: int) -> void:
	practice_mode_started.emit(_nanogame, id)

	hide() # Hide later, to avoid nulling the last reference of the nanogame.
