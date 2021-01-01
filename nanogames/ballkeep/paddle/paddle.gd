###############################################################################
# Librerama                                                                   #
# Copyright (C) 2021 Michael Alexsander                                       #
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

extends StaticBody2D


const SPEED = 4

var _direction_speed := 0

var _is_short := false

var _is_bottom_disabled := false

var _was_moved := false


func _unhandled_input(_event: InputEvent) -> void:
	_direction_speed = 0

	# Use 'Input' instead of the received event so multiple actions can be
	# detected at once. Not directly placed in '_physics_process()' as to not
	# capture inputs when it shouldn't.
	if Input.is_action_pressed("nanogame_left"):
		_direction_speed -= 1
	if Input.is_action_pressed("nanogame_right"):
		_direction_speed += 1

	if not _was_moved and _direction_speed != 0:
		_was_moved = true

		($AnimationPlayer as AnimationPlayer).play("hide_arrows")

	_direction_speed *= SPEED


func _physics_process(delta: float) -> void:
	if _direction_speed != 0:
		rotation += _direction_speed * delta


func enable_shorter_mode() -> void:
	if _is_short:
		return

	_is_short = true

	($ArrowLeft as Sprite).rotation /= 1.6
	($ArrowRight as Sprite).rotation /= 1.6

	var polygons: Array = ($Top as CollisionPolygon2D).polygon
	polygons.resize(8)
	polygons.remove(4)
	polygons.remove(3)
	($Top as CollisionPolygon2D).polygon = polygons

	($Top/Sprite as Sprite).frame = 1

	if _is_bottom_disabled:
		return

	polygons = ($Bottom as CollisionPolygon2D).polygon
	polygons.resize(8)
	polygons.remove(4)
	polygons.remove(3)
	($Bottom as CollisionPolygon2D).polygon = polygons

	($Bottom/Sprite as Sprite).frame = 1


func disable_bottom() -> void:
	if _is_bottom_disabled:
		return

	_is_bottom_disabled = true

	($Bottom as CollisionPolygon2D).disabled = true
	($Bottom as CollisionPolygon2D).hide()
