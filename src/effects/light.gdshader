shader_type canvas_item;
render_mode unshaded, blend_add;
varying vec2 coord;
varying flat vec4 fx;

void vertex() {
	coord = VERTEX * 2.0;
	fx = INSTANCE_CUSTOM;
}

void fragment(){
	vec2 p = coord;
	float r = length(p);
	float amount;
	float white;
	if (fx.x < 0.5) {
		// Centelha ou clarão do canhão.
		amount = exp(-5.4*r*r) + 0.6*exp(-14.0*abs(p.x)-2.5*p.y*p.y);
		white = exp(-12.0*r*r);
	} else if (fx.x < 1.5) {
		float ring = abs(r-0.81);
		amount = exp(-ring*38.0) + 0.28*exp(-ring*8.0);
		white = 0.10;
	} else {
		float t = (p.y+1.0)*0.5;
		float w = abs(p.x+0.045*sin(t*16.0+fx.z)*t)/(1.06-0.85*t);
		float cells = 0.85+0.15*sin(36.0*t-fx.z);
		amount = (1.0-t)*cells*(exp(-4.4*w)+0.7*exp(-14.0*w*w));
		white = exp(-10.0*w)*(1.0-t);
	}
	COLOR = vec4(COLOR.rgb+vec3(white),clamp(amount*fx.y,0.0,1.0));
}
