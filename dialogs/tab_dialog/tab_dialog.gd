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

class_name TabDialog
extends PopupDialog


var _was_game_dimmed := false


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_POST_POPUP:
			_was_game_dimmed = GameManager.dim
			GameManager.dim = true
		NOTIFICATION_POPUP_HIDE:
			if not _was_game_dimmed:
				GameManager.dim = false


func add_tab(tab_name: String, control: Control) -> void:
	var tab_container := $VBoxContainer/TabContainer as TabContainer
	tab_container.add_child(control)
	tab_container.set_tab_title(tab_container.get_child_count() - 1, tab_name)


func reset() -> void:
	($VBoxContainer/TabContainer as TabContainer).current_tab = 0
