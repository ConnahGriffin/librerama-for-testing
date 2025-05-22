///////////////////////////////////////////////////////////////////////////////
// Librerama                                                                 //
// Copyright (c) 2020-present Michael Alexsander.                            //
//---------------------------------------------------------------------------//
// This file is part of Librerama.                                           //
//                                                                           //
// Librerama is free software: you can redistribute it and/or modify         //
// it under the terms of the GNU General Public License as published by      //
// the Free Software Foundation, either version 3 of the License, or         //
// (at your option) any later version.                                       //
//                                                                           //
// Librerama is distributed in the hope that it will be useful,              //
// but WITHOUT ANY WARRANTY; without even the implied warranty of            //
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the             //
// GNU General Public License for more details.                              //
//                                                                           //
// You should have received a copy of the GNU General Public License         //
// along with Librerama.  If not, see <http://www.gnu.org/licenses/>.        //
///////////////////////////////////////////////////////////////////////////////

// Adapted from this shader (CC0):
// https://godotshaders.com/shader/simple-blur-with-canvasgroup-support/

shader_type canvas_item;

const float SAMPLES = pow(2, 4);
const float ANGLE_INCREMENT = TAU / SAMPLES;

uniform float strength : hint_range(0.0, 10.0) = 0.0;

varying vec4 modulate;

mat2 get_rotation_matrix(float angle) {
	return mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
}

void vertex() {
	modulate = COLOR;
}

void fragment() {
	if (strength < 0.001) {
		discard;
	}

	float layer_increment = strength / SAMPLES;
	vec4 color = textureLod(TEXTURE, UV, 0.0);
	for (float i = layer_increment; i <= strength; i += layer_increment) {
		vec4 layer_color = vec4(0.0, 0.0, 0.0, 0.0);
		for (float j = 0.0; j < TAU; j += ANGLE_INCREMENT) {
			layer_color += textureLod(TEXTURE,
					UV + TEXTURE_PIXEL_SIZE * i * get_rotation_matrix(j), 0.0);
		}

		color = mix(color, layer_color / SAMPLES, 1.0 - sqrt(i / strength));
	}

	COLOR = color * modulate;
}
