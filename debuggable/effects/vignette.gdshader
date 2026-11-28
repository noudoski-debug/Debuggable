shader_type canvas_item;
// Затемнение по краям кадра. Повесь на ColorRect поверх сцены (Full Rect).
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 2.0) = 0.8;
uniform float softness : hint_range(0.1, 1.0) = 0.5;

void fragment() {
	vec4 c = texture(screen_tex, SCREEN_UV);
	float d = distance(SCREEN_UV, vec2(0.5));
	float v = 1.0 - smoothstep(0.8 - softness, 0.8, d * strength);
	COLOR = vec4(c.rgb * v, c.a);
}
