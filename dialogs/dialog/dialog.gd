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

@tool
class_name Dialog
extends Window


signal closed
signal ok_pressed

@export var confirmation_mode := false: set = set_confirmation_mode
@export var ok_enabled := true: set = set_ok_enabled
@export var hide_on_ok_pressed := true

static var _dialog_stack: Array[Dialog] = []

var _is_sorting_children := false


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process_input(false)
	else:
		get_tree().root.size_changed.connect(_on_root_size_changed)


func _notification(what: int) -> void:
	if not is_inside_tree():
		return

	match what:
		NOTIFICATION_READY, NOTIFICATION_CHILD_ORDER_CHANGED:
			sort_children()
		NOTIFICATION_THEME_CHANGED, NOTIFICATION_WM_SIZE_CHANGED:
			if visible:
				sort_children()
		NOTIFICATION_VISIBILITY_CHANGED:
			if Engine.is_editor_hint():
				if visible:
					sort_children()

				return

			if visible:
				set_process_input(true)

				_dialog_stack.append(self)

				sort_children()

				unfocusable = false
				grab_focus()
				give_close_focus()

				GameManager.dim = true

				return

			set_process_input(false)

			_dialog_stack.erase(self)

			closed.emit()

			if _dialog_stack.is_empty():
				GameManager.dim = false
			else:
				_dialog_stack.back().unfocusable = false
				_dialog_stack.back().grab_focus()
		NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			if Engine.is_editor_hint():
				return

			if _dialog_stack.back() == self:
				# Grab the focus back if this `Dialog` is the last one in the
				# stack, unless it's just a `PopupMenu`.
				var control := gui_get_focus_owner() as Control
				if (not control is MenuButton and
						not control is OptionButton) or\
						not control.button_pressed:
					grab_focus.call_deferred()
			else:
				unfocusable = true


func _input(event: InputEvent) -> void:
	if has_focus() and event.is_action_pressed("menu_back"):
		hide()


func sort_children() -> void:
	if _is_sorting_children:
		return

	_is_sorting_children = true

	var children: Array[Node] = get_children()
	var buttons := $Buttons as HBoxContainer
	children.erase(buttons)

	var stylebox: StyleBox = get_theme_stylebox("embedded_border")
	var control_position := Vector2(
			stylebox.get_margin(SIDE_LEFT), stylebox.get_margin(SIDE_TOP))

	var control_size: Vector2 = size
	var buttons_separation: int =\
			get_theme_constant("buttons_separation", "Dialog")
	control_size.x -=\
			stylebox.get_margin(SIDE_LEFT) + stylebox.get_margin(SIDE_RIGHT)
	control_size.y -= stylebox.get_margin(SIDE_TOP) + stylebox.get_margin(
			SIDE_BOTTOM) + buttons_separation +\
			buttons.get_combined_minimum_size().y

	buttons.move_to_front()
	buttons.position = control_position
	buttons.position.y += control_size.y + buttons_separation
	buttons.size.x = control_size.x

	if has_method("_sort_children"):
		call("_sort_children",
				children, buttons.position.y - buttons_separation)
	else:
		for i in children:
			if i is Control and not i.top_level:
				i.position = control_position
				i.size = control_size

	_is_sorting_children = false


func give_close_focus() -> void:
	if not is_inside_tree():
		return
	if not is_node_ready():
		await ready

	if confirmation_mode:
		($Buttons/Cancel as Button).grab_focus()
	else:
		(%CloseOK as Button).grab_focus()


func set_confirmation_mode(is_enabled: bool) -> void:
	confirmation_mode = is_enabled

	($Buttons/Cancel as Button).visible = is_enabled
	($Buttons/Space as Control).visible = is_enabled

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

