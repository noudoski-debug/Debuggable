shader_type canvas_item;
// Простая цветокоррекция: яркость, контраст, насыщенность, тонировка.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float brightness : hint_range(-0.5, 0.5) = 0.0;
uniform float contrast : hint_range(0.5, 2.0) = 1.1;
uniform float saturation : hint_range(0.0, 2.0) = 1.15;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	c += brightness;
	c = (c - 0.5) * contrast + 0.5;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation) * tint;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
