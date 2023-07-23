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

class_name TabDialog
extends Window


signal closed

signal tab_changed(tab: int)


func _ready() -> void:
	set_process_input(false)

	get_tree().root.size_changed.connect(_on_root_size_changed)


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED:
		return

	if visible:
		set_process_input(true)

#		GameManager.dim = true

		return

	set_process_input(false)

	closed.emit()

#	GameManager.dim = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu_back"):
		hide()

		return

	var tab_direction := 0
	if event.is_action_pressed("menu_tab_left"):
		tab_direction -= 1
	elif event.is_action_pressed("menu_tab_right"):
		tab_direction += 1

	if tab_direction == 0:
		return

	var tab_container := %TabContainer as TabContainer
	tab_container.current_tab = wrapi(tab_container.current_tab +
			tab_direction, 0, tab_container.get_tab_count())


func add_tab(tab_name: String, control: Control) -> void:
	var tab_container := %TabContainer as TabContainer
	tab_container.add_child(control)
	tab_container.set_tab_title(tab_container.get_child_count() - 1, tab_name)


func reset() -> void:
	(%TabContainer as TabContainer).current_tab = 0


func _on_tab_container_tab_changed(tab: int) -> void:
	if visible and ($VBoxContainer/Close as Button).is_inside_tree():
		($VBoxContainer/Close as Button).grab_focus()

	tab_changed.emit(tab)


func _on_root_size_changed() -> void:
	if visible:
		# Keep the dialog centered on the screen.
		position =\
				(get_tree().root.get_visible_rect().size - Vector2(size)) / 2
