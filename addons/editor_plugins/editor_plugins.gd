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

const ExportHandler = preload("export_handler/export_handler.gd")
const TranslationParser = preload("translation_parser.gd")

var _nanogame_debugger: Button
var _export_handler: EditorExportPlugin
var _translation_parser: EditorTranslationParserPlugin


func _enter_tree() -> void:
	_nanogame_debugger = Button.new()
	_nanogame_debugger.text = "Nanogame Debugger"
	_nanogame_debugger.pressed.connect(
			EditorInterface.play_custom_scene.bind(NANOGAME_DEBUGGER_PATH))
	add_control_to_container(
			EditorPlugin.CONTAINER_TOOLBAR, _nanogame_debugger)

	_export_handler = ExportHandler.new()
	add_export_plugin(_export_handler)

	DirAccess.make_dir_recursive_absolute(ExportHandler.ARTIFACTS_PATH)

	_translation_parser = TranslationParser.new()
	add_translation_parser_plugin(_translation_parser)


func _exit_tree() -> void:
	remove_control_from_container(
			EditorPlugin.CONTAINER_TOOLBAR, _nanogame_debugger)
	_nanogame_debugger.queue_free()

	remove_export_plugin(_export_handler)
	_export_handler = null

	remove_translation_parser_plugin(_translation_parser)
	_translation_parser = null
