shader_type canvas_item;
// Цветовое расслоение по краям (эффект линзы).
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 0.02) = 0.004;

void fragment() {
	vec2 dir = (SCREEN_UV - vec2(0.5)) * amount;
	float r = texture(screen_tex, SCREEN_UV + dir).r;
	float g = texture(screen_tex, SCREEN_UV).g;
	float b = texture(screen_tex, SCREEN_UV - dir).b;
	COLOR = vec4(r, g, b, 1.0);
}
