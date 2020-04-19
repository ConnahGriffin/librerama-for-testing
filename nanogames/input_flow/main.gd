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

extends Node2D


signal ended(has_won)

const PARTICLE_QUANTITY_DIVISOR = 100

var inputs := []

var _difficulty := 0


func _ready() -> void:
	set_process_unhandled_input(false)

	# Delay the play area update, otherwise the values will be incorrect.
	# warning-ignore:return_value_discarded
	get_viewport().connect("size_changed", $ResizeDelay as Timer, "start")
	_on_ResizeDelay_timeout()


func _unhandled_input(event: InputEvent) -> void:
	if inputs.empty() or not event.is_action_type() or\
			(not event.is_action_pressed("nanogame_up") and
					not event.is_action_pressed("nanogame_down") and
					not event.is_action_pressed("nanogame_left") and
					not event.is_action_pressed("nanogame_right") and
					not event.is_action_pressed("nanogame_action")):
		return

	var input: TextureRect = inputs.pop_front()
	if not input.try_input(event):
		($ParticlesTop as Particles2D).emitting = false
		($ParticlesBottom as Particles2D).emitting = false

		($Music as AudioStreamPlayer).stop()

		($AnimationPlayer as AnimationPlayer).play("fail")

		emit_signal("ended", false)
	else:
		if inputs.empty():
			($ParticlesTop as Particles2D).lifetime *= 2
			($ParticlesTop as Particles2D).speed_scale *= 2

			($ParticlesBottom as Particles2D).lifetime *= 2
			($ParticlesBottom as Particles2D).speed_scale *= 2

			emit_signal("ended", true)

			yield(input, "animation_match_finished")

			($Music as AudioStreamPlayer).stop()

			($AnimationPlayer as AnimationPlayer).play("win")

			return

		if _difficulty < 3:
			for i in inputs:
				i.flash_number()

		($AnimationPlayer as AnimationPlayer).play("match_input")


func nanogame_prepare(difficulty: int, _debug_code: int) -> void:
	_difficulty = difficulty

	inputs = ($Inputs as GridContainer).get_children()

	if difficulty == 1:
		inputs.resize(4)
	else:
		($Inputs as GridContainer).columns = 3

		inputs[4].replace_by_instance()
		inputs[5].replace_by_instance()

		inputs = ($Inputs as GridContainer).get_children()

	inputs.shuffle()


func nanogame_start() -> void:
	var index := -1
	var animation_player := $AnimationPlayer as AnimationPlayer
	for i in inputs:
		if _difficulty < 3:
			index += 1

		i.show_input(index)

		# Make sure that the animation is stopped, as there could still be some
		# frames left.
		animation_player.stop()

		animation_player.play("show_input")

		yield(i, "animation_show_finished")

	if _difficulty < 3:
		for i in inputs:
			i.hide_number()

	set_process_unhandled_input(true)

	animation_player.play("start")


func _on_ResizeDelay_timeout() -> void:
	var display_width_half := int(get_viewport_rect().size.x / 2)
	# warning-ignore:integer_division
	($ParticlesTop as Particles2D).amount =\
			display_width_half / PARTICLE_QUANTITY_DIVISOR
	($ParticlesTop as Particles2D).process_material.emission_box_extents.x =\
			display_width_half
	# warning-ignore:integer_division
	($ParticlesBottom as Particles2D).amount =\
			display_width_half / PARTICLE_QUANTITY_DIVISOR
