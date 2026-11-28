shader_type canvas_item;
// Плёночное зерно.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float intensity : hint_range(0.0, 0.5) = 0.08;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 c = texture(screen_tex, SCREEN_UV);
	float n = hash(SCREEN_UV * 1000.0 + fract(TIME)) - 0.5;
	COLOR = vec4(c.rgb + n * intensity, c.a);
}
