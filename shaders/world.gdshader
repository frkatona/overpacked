shader_type spatial;
// Nothing here is seen as it is. Red is how much sun, green how much lamp, blue which kind of thing: yard.gdshader makes the picture of it.
render_mode diffuse_lambert, specular_disabled, fog_disabled, cull_disabled;
uniform float kind;
global uniform vec4 door_plane_a; global uniform vec4 door_plane_b;   // seen through a trunk, nothing on this side of the other one shows
void fragment() {
	if ((CAMERA_VISIBLE_LAYERS & 12288u) != 0u) { vec4 q = (CAMERA_VISIBLE_LAYERS & 4096u) != 0u ? door_plane_a : door_plane_b; if (dot((INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz, q.xyz) < q.w) discard; }
	ALBEDO = vec3(1., 1., 0.); ROUGHNESS = 1.; EMISSION = vec3(0., 0., kind / 255.); }
