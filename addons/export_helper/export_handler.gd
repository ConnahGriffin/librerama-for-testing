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


func _export_begin(features: PoolStringArray, _is_debug: bool, path: String,
		_flags: int) -> void:
	if features.has("web"):
		_os = "web"

	_path = path.get_base_dir()

	var directory := Directory.new()
	if not directory.dir_exists(_path):
		directory.make_dir_recursive(_path)


func _export_end() -> void:
	if _os != "web":
		return

	Directory.new().rename(
			_path.plus_file("librerama.html"), _path.plus_file("index.html"))

	var file := File.new()
	file.open("res://addons/export_helper/js_license_template", File.READ)
	var license = file.get_as_text()
	file.close()

	file.open(_path.plus_file("librerama.js"), File.READ_WRITE)
	file.store_string(license + file.get_as_text())
	file.close()
