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

class_name TextDialog
extends SimpleDialog


signal meta_clicked(meta: String)

@export_multiline var text := "": set = set_text
@export var update_on_translation_change := true

@onready var _rich_text_label := RichTextLabel.new()


func _ready() -> void:
	super._ready()

	_rich_text_label.bbcode_enabled = true
	_rich_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_control(_rich_text_label)

	_rich_text_label.meta_clicked.connect(_on_rich_text_label_meta_clicked)

	if update_on_translation_change:
		await get_tree().process_frame
		_rich_text_label.text = tr(text)


func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or\
			not update_on_translation_change:
		return

	if _rich_text_label == null:
		await ready

	_rich_text_label.text = tr(text)


func set_text(new_text: String) -> void:
	if _rich_text_label == null:
		await ready

	text = new_text
	_rich_text_label.text = new_text


func _on_rich_text_label_meta_clicked(meta: String) -> void:
	meta_clicked.emit(meta)
