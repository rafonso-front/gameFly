shader_type canvas_item;
uniform vec4 tint:source_color;
uniform float phase;
void fragment() {
	vec2 uv = UV * vec2(.86,.89) + vec2(.04,.04);
	uv.y += .035*sin(TIME*.07+phase);
	if(mod(phase,2.)>0.5) uv.x=1.-uv.x;
	vec3 sky=texture(TEXTURE,uv).rgb;
	vec3 color=mix(sky, tint.rgb*(sky.g*1.65+sky.r*.6),.54);
	COLOR=vec4(color*.84+vec3(.008,.015,.048),1.);
}
