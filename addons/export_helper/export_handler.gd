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

extends EditorExportPlugin


var _os := ""
var _path := ""


func _get_name() -> String:
	return "page.codeberg.yeldham.ExportHelper"


func _export_begin(features: PackedStringArray, _is_debug: bool, path: String,
		_flags: int) -> void:
	if features.has("web"):
		_os = "web"

	_path = path.get_base_dir()

	var dir: DirAccess = DirAccess.open("res://")
	if not dir.dir_exists_absolute(_path):
		dir.make_dir_recursive_absolute(_path)


func _export_end() -> void:
	if _os != "web":
		return

	var dir: DirAccess = DirAccess.open("res://")
	dir.rename(
			_path.path_join("librerama.html"), _path.path_join("index.html"))

	var file: FileAccess = FileAccess.open(
			"res://addons/export_helper/js_license_template", FileAccess.READ)
	var license = file.get_as_text()
	file.close()

	file.open(_path.path_join("librerama.js"), FileAccess.READ_WRITE)
	file.store_string(license + file.get_as_text())
	file.close()
