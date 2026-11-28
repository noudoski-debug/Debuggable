shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform float bloom_threshold = 0.8;
uniform float bloom_intensity = 0.0;
uniform float bloom_radius = 3.0;
uniform float vignette = 0.0;
uniform float vignette_softness = 0.5;
uniform float chromatic = 0.0;
uniform float grain = 0.0;
uniform float scanlines = 0.0;
uniform float brightness = 0.0;
uniform float contrast = 1.0;
uniform float saturation = 1.0;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 dir = (uv - vec2(0.5)) * chromatic;
	vec3 c;
	c.r = texture(screen_tex, uv + dir).r;
	c.g = texture(screen_tex, uv).g;
	c.b = texture(screen_tex, uv - dir).b;

	if (bloom_intensity > 0.0) {
		vec3 b = textureLod(screen_tex, uv, bloom_radius).rgb;
		b = max(b - vec3(bloom_threshold), vec3(0.0));
		c += b * bloom_intensity;
	}

	c += brightness;
	c = (c - 0.5) * contrast + 0.5;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation) * tint;

	float d = distance(uv, vec2(0.5));
	c *= 1.0 - smoothstep(0.8 - vignette_softness, 0.8, d * vignette * 1.5);

	if (grain > 0.0) {
		c += (hash(uv * 1000.0 + fract(TIME)) - 0.5) * grain;
	}
	if (scanlines > 0.0) {
		float line = 0.5 + 0.5 * sin(uv.y * 900.0 * 3.14159);
		c *= 1.0 - scanlines * (1.0 - line);
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
