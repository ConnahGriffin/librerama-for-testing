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

class_name SimpleDialog
extends Window


signal closed
signal ok_pressed

@export var confirmation_mode := false: set = set_confirmation_mode
@export var ok_enabled := true: set = set_ok_enabled
@export var hide_on_ok_pressed := true


func _ready() -> void:
	set_process_input(false)

	get_tree().root.size_changed.connect(_on_root_size_changed)


func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED:
		return

	if visible:
		set_process_input(true)

		give_close_focus()

#		GameManager.dim = true

		return

	set_process_input(false)

	closed.emit()

#	GameManager.dim = false


func _input(event: InputEvent) -> void:
	if has_focus() and event.is_action_pressed("menu_back"):
		hide()


func give_close_focus() -> void:
	if confirmation_mode:
		($VBoxContainer/HBoxContainer/Cancel as Button).grab_focus()
	else:
		(%CloseOK as Button).grab_focus()


func add_control(control: Control) -> void:
	($VBoxContainer as VBoxContainer).add_child(control)
	# Place it before the bottom buttons.
	($VBoxContainer as VBoxContainer).move_child(control,
			($VBoxContainer/HBoxContainer as HBoxContainer).get_index())


func set_confirmation_mode(is_enabled: bool) -> void:
	confirmation_mode = is_enabled

	($VBoxContainer/HBoxContainer/Cancel as Button).visible = is_enabled
	($VBoxContainer/HBoxContainer/Space as Control).visible = is_enabled

	(%CloseOK as Button).text = tr("Close") if not is_enabled else tr("OK")
	(%CloseOK as Button).disabled =\
			not ok_enabled if confirmation_mode else false


func set_ok_enabled(is_enabled: bool) -> void:
	ok_enabled = is_enabled

	if confirmation_mode:
		(%CloseOK as Button).disabled = not is_enabled


func _on_close_ok_pressed() -> void:
	if confirmation_mode:
		ok_pressed.emit()

		if not hide_on_ok_pressed:
			return

	hide()


func _on_root_size_changed() -> void:
	if visible:
		# Keep the dialog centered on the screen.
		position =\
				(get_tree().root.get_visible_rect().size - Vector2(size)) / 2
