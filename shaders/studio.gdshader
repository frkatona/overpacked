shader_type spatial;
// The models in the studio. Red is the light on them, green which way they face (to find creases), blue the kind.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
uniform float kind;
void fragment() {
	vec3 n = normalize(NORMAL); if (!FRONT_FACING) n = -n;
	float key = max(0., dot(n, normalize(vec3(-.5, .55, .7)))), rim = max(0., dot(n, normalize(vec3(.88, .25, -.25))));
	ALBEDO = vec3(rim > .62 ? 1. : .1 + key * .95, dot(n, vec3(.36, .48, .8)) * .5 + .5, kind / 255.);
}
