shader_type canvas_item;
// Ретро-эффект: строки развёртки и лёгкая виньетка.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float line_count = 240.0;
uniform float line_strength : hint_range(0.0, 1.0) = 0.25;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float line = 0.5 + 0.5 * sin(SCREEN_UV.y * line_count * 3.14159);
	c *= 1.0 - line_strength * (1.0 - line);
	COLOR = vec4(c, 1.0);
}
