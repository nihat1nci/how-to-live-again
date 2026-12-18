shader_type canvas_item;
render_mode unshaded;
uniform sampler2D backdrop : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec3 room = textureLod(backdrop, SCREEN_UV, 2.4).rgb;
	float edge = smoothstep(0.2, 0.73, length(UV - vec2(0.5, 0.41)));
	COLOR = vec4(mix(room, vec3(0.012, 0.037, 0.072), 0.30 + 0.49 * edge), 1.0);
}
