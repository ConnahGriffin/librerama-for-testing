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

extends Control


const DAY_MINUTES = 1_440
const DAY_COLOR = preload("_resources/day_color.tres")

const DAY_HOUR_START = 6
const NIGHT_HOUR_START = 18

const SPEAK_LETTER_TIME_VALUE = 0.02

const ASSISTANT_FADE_LENGTH = 1.0

var _assistant_name := ""
var _assistant_path := ""

var _is_dialog_happening := false
var _can_talk := true

var _was_purchase_made := false

var _dialog_text_current := ""

var _dialog_tree: Dictionary
var _yield: GDScriptFunctionState

onready var _music := $Music as AudioStreamPlayer


func _ready() -> void:
	set_process_input(false)

	_update_day_state()

	var nanogames_owned: int =\
			ArcadeManager.get_owned_official_nanogames().size()

	if nanogames_owned == 0:
		var arcade := $Menu/Play/Arcade as Button
		# translation-extract:"Locked"
		arcade.text = "Locked"
		arcade.disabled = true
		arcade.theme_type_variation = "ButtonLocked"
	else:
		($Menu/Play/Arcade as Button).theme_type_variation = "ButtonHighlight"\
				if ArcadeManager.has_highlighted_owned_nanogames() or\
				ArcadeManager.is_statistics_highlighted() else "ButtonPositive"

	# TODO: Uncomment once the feature is implemented.
#	if nanogames_owned < ArcadeManager.PRIZES_UNLOCK_NANOGAME_QUANTITY:
	if true:
		var backpack := $Menu/Play/Backpack as Button
		# translation-extract:"Coming Soon"
		backpack.text = "Coming Soon"
		backpack.disabled = true
		backpack.theme_type_variation = "ButtonLocked"

	if GameManager.get_previous_scene_name() == "Intro":
		($Door as AudioStreamPlayer).play()

	# warning-ignore:return_value_discarded
	GameManager.connect("control_type_changed", self,
			"_on_GameManager_control_type_changed")
	_on_GameManager_control_type_changed()

	# warning-ignore:return_value_discarded
	GameManager.connect("dim_changed", $MenuNoise as AudioStreamPlayer, "play")

	# warning-ignore:return_value_discarded
	GameManager.connect("faded_out", self, "_on_GameManager_faded_out")

	# warning-ignore:return_value_discarded
	ArcadeManager.connect(
			"tickets_removed", self, "set", ["_was_purchase_made", true])


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		($Speech/Bubble/Text as RichTextLabel).bbcode_text =\
				tr(_dialog_text_current)


# Only active when yielding is forced in the last bit of dialog.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventKey or\
			event is InputEventJoypadButton:
		set_process_input(false)

		_resume_yield()


func _update_day_state() -> void:
	var time: Dictionary = OS.get_time()
	($DayColor as ColorRect).color = DAY_COLOR.interpolate(
			1.0 / DAY_MINUTES * (time.hour * 60 + time.minute))

	# TODO: Handle multiple staff once they are available.
	var assistant_name: String = "placeholder"
	if assistant_name == _assistant_name:
		return

	_assistant_path = "res://places/lobby/assistants/" + assistant_name + "/"

	var file := File.new()
	# warning-ignore:return_value_discarded
	file.open(_assistant_path + "dialog.json", File.READ)
	_dialog_tree = parse_json(file.get_as_text())

	_can_talk = true
	($Speech/Talk as Button).show()

	# TODO: Uncomment once assets are made.
#	var assistant := $Assistant as Sprite

	# Update assistant immediately if there's no name set, as that means
	# none was loaded before.
	if _assistant_name.empty():
		_assistant_name = assistant_name

		# TODO: Uncomment once assets are made.
#		assistant.texture = load(_assistant_path + "_assets/idle.png")

		_music.stream = load(_assistant_path + "_assets/music.ogg")
		_music.play()

		($AssistantNoise as AudioStreamPlayer).stream.audio_stream =\
				load(_assistant_path + "_assets/noise.wav")

		return

	# TODO: Uncomment once there's more staff.
#	_assistant_name = assistant_name
#
#	_resume_yield()
#	($Speech as VBoxContainer).hide()
#
#	var tween := $Tween as Tween
#	# warning-ignore:return_value_discarded
#	tween.remove_all()
#
#	# warning-ignore:return_value_discarded
#	tween.interpolate_method(
#			assistant, "self_modulate:a", 1, 0, ASSISTANT_FADE_LENGTH)
#	# warning-ignore:return_value_discarded
#	tween.interpolate_callback(assistant, ASSISTANT_FADE_LENGTH,
#			"set_texture", load(_assistant_path + "_assets/idle.png"))
#	# warning-ignore:return_value_discarded
#	tween.interpolate_method(assistant, "self_modulate:a", 0, 1,
#			ASSISTANT_FADE_LENGTH, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT,
#			ASSISTANT_FADE_LENGTH)
#
#	# warning-ignore:return_value_discarded
#	tween.interpolate_method(
#			self, "_set_volume_music", 1, 0, ASSISTANT_FADE_LENGTH)
#	# warning-ignore:return_value_discarded
#	tween.interpolate_callback(_music, ASSISTANT_FADE_LENGTH, "set_stream",
#			load(_assistant_path + "_assets/music.ogg"))
#	# warning-ignore:return_value_discarded
#	tween.interpolate_method(self, "_set_volume_music", 0, 1,
#			ASSISTANT_FADE_LENGTH, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT,
#			ASSISTANT_FADE_LENGTH)
#
#	# warning-ignore:return_value_discarded
#	tween.interpolate_callback(
#			self, ASSISTANT_FADE_LENGTH, "_start_dialog", "replacedAssistant")
#	# warning-ignore:return_value_discarded
#	tween.interpolate_callback(
#			$Speech as VBoxContainer, ASSISTANT_FADE_LENGTH, "show")
#
#	# warning-ignore:return_value_discarded
#	tween.start()


func _start_dialog(topic: String, is_forcing_yield:=false) -> void:
	_is_dialog_happening = true

	($Speech/Buy as Button).hide()
	($Speech/Talk as Button).hide()

	var dialog: Array =\
			_dialog_tree[topic][randi() % _dialog_tree[topic].size()]
	var dialog_size: int = dialog.size()

	# TODO: Uncomment once assets are made.
#	var assistant := $Assistant as Sprite
	var skip := $Speech/Skip as Button
	var next := $Speech/Next as Button

	for i in dialog_size:
		var element = dialog[i]
		var text := ""

		# Check if the dialog element is a string, otherwise it has to be a
		# dictionary.
		if element is String:
			text = element

			# TODO: Uncomment once assets are made.
#			if i == 0:
#				assistant.texture =\
#						load(_assistant_path + "_assets/idle.png")
		else:
			text = element["text"]

			# TODO: Uncomment once assets are made.
#			assistant.texture = load(
#					_assistant_path + "_assets/" + element["sprite"] + ".png")

		if i < dialog_size - 1:
			skip.show()
			skip.grab_focus()
			yield(_speak_dialog_text(text), "completed")
			skip.hide()

			next.show()
			next.grab_focus()
			yield(next, "pressed")
		elif is_forcing_yield:
			set_process_input(true)

			yield(_speak_dialog_text(text), "completed")

			set_process_input(false)
		else:
			_speak_dialog_text(text, false)

		skip.hide()
		next.hide()

	_is_dialog_happening = false


func _speak_dialog_text(text: String, is_yielding:=true) -> void:
	_dialog_text_current = text

	var text_node := $Speech/Bubble/Text as RichTextLabel
	text_node.bbcode_text = tr(text)

	var tween := $Tween as Tween
	# warning-ignore:return_value_discarded
	tween.remove_all()
	# warning-ignore:return_value_discarded
	tween.interpolate_property(text_node, "percent_visible", 0, 1,
			text.length() *  SPEAK_LETTER_TIME_VALUE)
	# warning-ignore:return_value_discarded
	tween.start()

	($AssistantNoise as AudioStreamPlayer).play()

	if not is_yielding:
		return

	# warning-ignore:function_may_yield
	_yield = _yield_state()
	# Wait for assistant to finish speaking, or for the player to skip it.
	# Either will resume the yield.
	yield(_yield, "completed")

	# warning-ignore:return_value_discarded
	tween.remove_all()

	text_node.percent_visible = 1


# Returns a `GDScriptFunctionState`, necessary to control the yield's state.
func _yield_state() -> void:
	yield()


func _resume_yield() -> void:
	if _yield != null and _yield.is_valid():
		_yield.resume()


func _update_volume_music(volume: float) -> void:
	_music.volume_db = linear2db(volume)


func _on_Text_meta_clicked(meta: String) -> void:
	# warning-ignore:return_value_discarded
	OS.shell_open(meta)


func _on_Buy_pressed() -> void:
	($Speech as VBoxContainer).hide()
	($Menu as HBoxContainer).hide()

	($BuyMenu as Control).show()

	($MenuNoise as AudioStreamPlayer).play()


func _on_Talk_pressed() -> void:
	_can_talk = false

	# warning-ignore:function_may_yield
	var yield_result: GDScriptFunctionState = _start_dialog("talkGeneric")
	if yield_result != null:
		yield(yield_result, "completed")

	($Speech/Buy as Button).show()
	($Speech/Buy as Button).grab_focus()


func _on_Arcade_pressed() -> void:
	($Menu as HBoxContainer).hide()

	yield(_start_dialog("cutoffMidSpeech" if _is_dialog_happening
			else "goingToPlay", true), "completed")

	GameManager.switch_main_scene(
			"res://places/arcade_machine/arcade_machine.tscn")


func _on_Backpack_pressed() -> void:
	pass
	# TODO: Uncomment when the backpack is implemented.
#	($Menu as HBoxContainer).hide()
#
#	yield(_start_dialog("cutoffMidSpeech" if _is_dialog_happening
#			else "goingToPlay", true), "completed")
#
#	GameManager.switch_main_scene("res://places/backpack/backpack.tscn")


func _on_Quit_pressed() -> void:
	($Menu as HBoxContainer).hide()
	($Door as AudioStreamPlayer).play()

	yield(_start_dialog("cutoffMidSpeech" if _is_dialog_happening
			else "goodbye", true), "completed")

	GameManager.fade_in()

	yield(GameManager, "faded_in")
	get_tree().quit()


func _on_BuyMenu_hide() -> void:
	if _was_purchase_made:
		_was_purchase_made = false

		_start_dialog("purchaseMade")

		($Menu/Play/Arcade as Button).theme_type_variation = "ButtonHighlight"\
				if ArcadeManager.has_highlighted_owned_nanogames() or\
				ArcadeManager.is_statistics_highlighted() else "ButtonPositive"

		($Speech/Buy as Button).show()
		if _can_talk:
			($Speech/Talk as Button).show()

	($Speech as VBoxContainer).show()
	($Menu as HBoxContainer).show()

	($MenuNoise as AudioStreamPlayer).play()

	yield(get_tree(), "idle_frame")
	($Speech/Buy as Button).grab_focus()


func _on_AssistantNoise_finished() -> void:
	# Keep playing the sound if the assistant hasn't finshed speaking.
	if ($Speech/Bubble/Text as RichTextLabel).percent_visible < 1:
		($AssistantNoise as AudioStreamPlayer).play()


func _on_GameManager_faded_out() -> void:
	($Speech as VBoxContainer).show()

	if GameManager.get_previous_scene_name() == "Intro":
		# Start the introductory stuff if no nanogames are owned, as it's the very
		# first play. Otherwise, business as usual.
		if ArcadeManager.get_owned_official_nanogames().empty():
			yield(_start_dialog("firstTimePlaying"), "completed")

			($Menu/Play/Arcade as Button).text = "Arcade"
			($Menu/Play/Arcade as Button).disabled = false
			($Menu/Play/Arcade as Button).grab_focus()

			return
		else:
			# Don't let the welcome dialog get in the player's way every time, so
			# no yielding.
			_start_dialog("welcomeGeneric")
	else:
		_start_dialog("cameBack")

	($Speech/Buy as Button).show()
	($Speech/Talk as Button).show()

	($Menu/Play/Arcade as Button).grab_focus()


func _on_GameManager_control_type_changed() -> void:
	if GameManager.is_using_joypad():
		var focus_joypad: StyleBox = theme.get_stylebox("focus_joypad", "Misc")
		theme.set_stylebox("focus", "Button", focus_joypad)
		theme.set_stylebox("focus", "LineEdit", focus_joypad)
		theme.set_stylebox("focus", "RichTextLabel", focus_joypad)
	else:
		var style_empty := StyleBoxEmpty.new()

		if not OS.has_feature("mobile"):
			theme.set_stylebox(
					"focus", "Button", theme.get_stylebox("focus", "Misc"))
		else:
			theme.set_stylebox("focus", "Button", style_empty)

		# Use the empty style, as the blinking caret is enough to indicate that
		# it's focused.
		theme.set_stylebox("focus", "LineEdit", style_empty)

		theme.set_stylebox("focus", "RichTextLabel", style_empty)
