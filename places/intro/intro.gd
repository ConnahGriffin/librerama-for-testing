#=============================================================================#
# Librerama                                                                   #
# Copyright (c) 2020-present Michael Alexsander.                              #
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
#=============================================================================#

extends Control


enum Messages {
	TRANSLATION_INCOMPLETE,
	WORK_IN_PROGRESS,
	NO_USER_DATA,
}

const LOBBY_PATH = "res://places/lobby/lobby.tscn"

@onready var _messages := $Messages as TabContainer


func _ready() -> void:
	GameManager.fade_out()

	var is_translation_incomplete := false
	# Only show this if it's the player's first time playing, which by not
	# having any nanogames can be considered the case.
	if ArcadeManager.get_owned_official_nanogames().is_empty():
		var locale: String = TranslationServer.get_locale()
		if locale != "en_US":
			if GameManager.get_translation_completion(locale) < 100:
				is_translation_incomplete = true

	_messages.current_tab = Messages.TRANSLATION_INCOMPLETE\
			if is_translation_incomplete else Messages.WORK_IN_PROGRESS

	GameManager.control_type_changed.connect(
			_on_game_manager_control_type_changed)
	_on_game_manager_control_type_changed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_update_current_message()


func _update_current_message() -> void:
	if not is_node_ready():
		return

	match _messages.current_tab:
		Messages.TRANSLATION_INCOMPLETE:
			var locale: String = TranslationServer.get_locale()
			($Messages/TranslationIncomplete/Message as RichTextLabel).text =\
					tr(&"There is a translation available for your language " +
							&"({0}), but it is incomplete, at {1}%. Do you " +
							&"want to choose it anyways, or fallback to " +
							&"English?").format([tr(
									TranslationServer.get_locale_name(locale)),
									GameManager.get_translation_completion(
											locale)])
		Messages.NO_USER_DATA:
			var text: String = tr(&"[center][b]Can't Access User Data " +
					&"Directory![/b][/center]\n\nThe user data directory is " +
					&"non-persistent, this means that [b]saving data will " +
					&"not be possible[/b].")

			if OS.has_feature("web"):
				text += "\n\n" + tr(&"Make sure that you have third-party " +
						&"cookies enabled and that you're not in privacy " +
						&"mode.")

			($Messages/NoUserData/Message as RichTextLabel).text = text


func _on_messages_tab_selected(tab: int) -> void:
	if not is_node_ready():
		return

	_update_current_message()

	match tab:
		Messages.TRANSLATION_INCOMPLETE:
			($Messages/TranslationIncomplete as VBoxContainer).show()
			($Messages/TranslationIncomplete/Continue as Button).grab_focus()
		Messages.WORK_IN_PROGRESS:
			($Messages/WorkInProgress as VBoxContainer).show()
			($Messages/WorkInProgress/OK as Button).grab_focus()
		Messages.NO_USER_DATA:
			($Messages/NoUserData as VBoxContainer).show()
			($Messages/NoUserData/OK as Button).grab_focus()


func _on_use_english_pressed() -> void:
	TranslationServer.set_locale("en_US")
	GameManager.save_settings()

	_messages.current_tab = Messages.WORK_IN_PROGRESS


func _on_work_in_progress_ok_pressed() -> void:
	if OS.is_userfs_persistent():
		GameManager.switch_main_scene(LOBBY_PATH)
	else:
		_messages.current_tab = Messages.NO_USER_DATA


func _on_no_user_data_ok_pressed() -> void:
	GameManager.switch_main_scene(LOBBY_PATH)


func _on_game_manager_control_type_changed() -> void:
	if GameManager.is_using_joypad():
		var focus_joypad: StyleBox =\
				theme.get_stylebox(&"focus_joypad", &"Focus")
		theme.set_stylebox(&"focus", &"Button", focus_joypad)
		theme.set_stylebox(&"focus", &"RichTextLabel", focus_joypad)
	else:
		var style_empty := StyleBoxEmpty.new()

		if not OS.has_feature(&"mobile"):
			theme.set_stylebox(&"focus", &"Button",
					theme.get_stylebox(&"focus", &"Focus"))
		else:
			theme.set_stylebox(&"focus", &"Button", style_empty)

		theme.set_stylebox(&"focus", &"RichTextLabel", style_empty)
