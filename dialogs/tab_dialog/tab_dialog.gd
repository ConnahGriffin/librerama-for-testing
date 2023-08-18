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
class_name TabDialog
extends Dialog


signal tab_changed(tab: int)

var current_tab := 0: set = set_current_tab

@onready var _tab_bar := $TabBar as TabBar


func _ready() -> void:
	super._ready()

	child_exiting_tree.connect(_on_child_exiting_tree)


func _input(event: InputEvent) -> void:
	super._input(event)

	var tab_direction := 0
	if event.is_action_pressed("menu_tab_left"):
		tab_direction -= 1
	elif event.is_action_pressed("menu_tab_right"):
		tab_direction += 1

	if tab_direction != 0:
		_tab_bar.current_tab = wrapi(
				_tab_bar.current_tab + tab_direction, 0, _tab_bar.tab_count)


func _get_property_list() -> Array[Dictionary]:
	var properties: Array[Dictionary] = [
		{
			"name": "current_tab",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "0," + str(max(_tab_bar.tab_count - 1, 0)
					if _tab_bar != null else 0)
		}
	]

	return properties


func set_current_tab(index: int) -> void:
	if current_tab == index:
		return

	current_tab = index

	if _is_sorting_children:
		return

	sort_children()

	if not Engine.is_editor_hint():
		give_close_focus()

		tab_changed.emit(index)


func set_tab_title(index: int, tab_title: String) -> void:
	if _tab_bar.tab_count == 0 or index < 0 or index >= _tab_bar.tab_count:
		push_error('Invalid tab index "' + str(index) +
				'" to be renamed in `TabDialog`.')

		return

	_tab_bar.set_tab_title(index, tab_title)

	# Wait for the children to be settled first, as this method will be called
	# mostly when the dialog just finshed being ready.
	await get_tree().process_frame
	var child := _tab_bar.get_tab_metadata(index) as Control

	if child.name == tab_title:
		if child.has_meta("_tab_title"):
			child.remove_meta("_tab_title")
	else:
		child.set_meta("_tab_title", tab_title)


func _sort_children(children: Array[Node], vertical_area: int) -> void:
	if _tab_bar == null:
		return

	_tab_bar.size.x = size.x
	_tab_bar.set_block_signals(true)
	_tab_bar.clear_tabs()

	children.erase(_tab_bar)
	# Add tabs first, so the height of the `TabBar` can be calculated.
	for i in children:
		if i is Control and not i.top_level:
			i.hide()

			_tab_bar.add_tab(i.name if not i.has_meta("_tab_title")
					else i.get_meta("_tab_title"))
			_tab_bar.set_tab_metadata(_tab_bar.tab_count - 1, i)

	if current_tab > 0 and current_tab >= _tab_bar.tab_count:
		current_tab = max(_tab_bar.tab_count - 1, 0)
	elif _tab_bar.tab_count > 0:
		_tab_bar.current_tab = current_tab

	if not children.is_empty():
		var stylebox: StyleBox = get_theme_stylebox("embedded_border")
		var control_position := Vector2(stylebox.get_margin(SIDE_LEFT), 0)
		control_position.y += _tab_bar.get_minimum_size().y +\
				get_theme_constant("tabbar_separation", "TabDialog")

		var control_size := Vector2(size.x, vertical_area - control_position.y)
		control_size.x -= stylebox.get_margin(SIDE_LEFT) +\
				stylebox.get_margin(SIDE_RIGHT)

		for i in children:
			if not i is Control or i.top_level:
				continue

			i.position = control_position
			i.size = control_size

			if i.get_index() == current_tab + 1:
				i.show()

	_tab_bar.set_block_signals(false)


func _on_child_exiting_tree(node: Node) -> void:
	if node.has_meta("_tab_title"):
		node.remove_meta("_tab_title")


func _on_tab_bar_background_draw() -> void:
	($TabBar/TabBarBackground as Control).draw_style_box(get_theme_stylebox(
			"tabbar_background", "TabContainer"), _tab_bar.get_rect())
