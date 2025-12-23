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

@tool
extends EditorPlugin

const NANOGAME_DEBUGGER_PATH =\
		"res://tools/nanogame_debugger/nanogame_debugger.tscn"
const TRANSLATIONS_PATH = "res://translations"

const ExportHandler = preload("export_handler/export_handler.gd")
const TranslationParser = preload("translation_parser.gd")

var _tools_container: PanelContainer
var _export_handler: EditorExportPlugin
var _translation_parser: EditorTranslationParserPlugin


func _enter_tree() -> void:
	_tools_container = PanelContainer.new()
	add_control_to_container(EditorPlugin.CONTAINER_TOOLBAR, _tools_container)
	_tools_container.add_theme_stylebox_override(
			&"panel", _tools_container.get_theme_stylebox(
					&"LaunchPadNormal", &"EditorStyles"))

	var buttons := HBoxContainer.new()
	_tools_container.add_child(buttons)

	var nanogame_debugger := Button.new()
	nanogame_debugger.icon =\
			_tools_container.get_theme_icon(&"Debug", &"EditorIcons")
	nanogame_debugger.tooltip_text = "Run the Nanogame Debugger."
	nanogame_debugger.theme_type_variation = &"RunBarButton"
	nanogame_debugger.focus_mode = Control.FOCUS_ACCESSIBILITY
	nanogame_debugger.pressed.connect(
			EditorInterface.play_custom_scene.bind(NANOGAME_DEBUGGER_PATH))
	buttons.add_child(nanogame_debugger)

	var traslation_percentage := Button.new()
	traslation_percentage.icon =\
			_tools_container.get_theme_icon(&"Translation", &"EditorIcons")
	traslation_percentage.tooltip_text =\
			"Update percentages for translation completion."
	traslation_percentage.theme_type_variation = &"RunBarButton"
	traslation_percentage.focus_mode = Control.FOCUS_ACCESSIBILITY
	traslation_percentage.pressed.connect(_update_translation_completion)
	buttons.add_child(traslation_percentage)

	_export_handler = ExportHandler.new()
	add_export_plugin(_export_handler)

	DirAccess.make_dir_recursive_absolute(ExportHandler.ARTIFACTS_PATH)

	_translation_parser = TranslationParser.new()
	add_translation_parser_plugin(_translation_parser)


func _update_translation_completion() -> void:
	var dir: DirAccess = DirAccess.create_temp("librerama_translation")
	var po_path: String = dir.get_current_dir().path_join("translation.po")
	# Create a temporary copy of the POT file ending with the "po" extension,
	# as Godot can only load those.
	dir.copy(TRANSLATIONS_PATH.path_join("translation.pot"), po_path)

	# Make it a `float` to keep the remainder when dividing, and ignore the
	# first empty message used for metadata.
	var total_messages: float =\
			(load(po_path) as Translation).get_message_count() - 1
	var percentages: Dictionary[String, int] = {}
	for i: String in DirAccess.get_files_at(TRANSLATIONS_PATH):
		var path: String = TRANSLATIONS_PATH.path_join(i)
		if path.get_extension() != "po":
			continue;

		var translation := load(path) as Translation
		var translated_messages := 0
		for j: String in translation.get_translated_message_list():
			if not j.is_empty():
				translated_messages += 1

		percentages[translation.locale] =\
				int(translated_messages / total_messages * 100)

	var file := FileAccess.open(TRANSLATIONS_PATH.path_join(
			"translation_completion.json"), FileAccess.WRITE)
	file.store_line(str(percentages))
	file.close()

	get_editor_interface().get_editor_toaster().push_toast(
			"Translation completion percentages updated.")


func _exit_tree() -> void:
	remove_control_from_container(
			EditorPlugin.CONTAINER_TOOLBAR, _tools_container)
	_tools_container.queue_free()

	remove_export_plugin(_export_handler)
	_export_handler = null

	remove_translation_parser_plugin(_translation_parser)
	_translation_parser = null
