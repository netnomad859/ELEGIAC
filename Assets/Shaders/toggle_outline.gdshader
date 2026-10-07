shader_type spatial;
render_mode unshaded, cull_front;

uniform bool active = false;
uniform float size = 0.1;
uniform vec3 color: source_color;

void vertex() {
	if(active){
	VERTEX *= 1.0 + size;
	}
}

void fragment() {
	ALBEDO = color;
}