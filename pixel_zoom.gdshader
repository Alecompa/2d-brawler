shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 origin;
uniform float zoom = 1.0;
uniform float border;

void fragment() {
	// Reconstruct the native art grid in one pass. Only display pixels
	// straddling a texel boundary mix colors. Integer scales stay sharp.
	vec2 p = (UV * vec2(320.0, 180.0) - origin) / zoom + border;
	vec2 boundary = floor(p + 0.5);
	vec2 coverage = clamp((p - boundary) / fwidth(p), vec2(-0.5), vec2(0.5));
	COLOR = texture(TEXTURE, (boundary + coverage) * TEXTURE_PIXEL_SIZE);
}
