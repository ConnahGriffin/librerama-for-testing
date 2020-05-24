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

extends KinematicBody2D


const SPEED_MAX = 320

var _speed := Vector2()


func _physics_process(delta: float) -> void:
	var collision: KinematicCollision2D = move_and_collide(_speed * delta)
	if collision == null:
		return

	_speed = _speed.bounce(collision.normal)

	($Spark as Particles2D).global_position = collision.position
	($Spark as Particles2D).emitting = true

	($Bounce as AudioStreamPlayer2D).play()


func direct_to(rotation: float) -> void:
	_speed = Vector2(0, SPEED_MAX).rotated(rotation)
