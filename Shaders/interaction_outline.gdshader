shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled, fog_disabled;

// Mashed together from https://godotshaders.com/shader/inverted-hull-outline-with-group-merge/
// + https://godotshaders.com/shader/the-simplest-outline-shader-via-material/

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(0.001, 1.0) = 0.01; 

varying float v_view_z;

void vertex() {
	vec3 d = VERTEX - vec3(0.0, 0.05, 0.0);
	vec3 dir = length(d) > 0.001 ? normalize(d) : vec3(0.0, -1.0, 0.0);
	vec3 view_n = normalize((MODELVIEW_MATRIX * vec4(dir, 0.0)).xyz);
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view_pos.xyz += view_n * outline_width;
	v_view_z = view_pos.z;
	POSITION = PROJECTION_MATRIX * view_pos;
}

void fragment() {
	ALBEDO = outline_color.rgb;
	ALPHA = outline_color.a;
}