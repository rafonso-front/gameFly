shader_type canvas_item;
render_mode unshaded;
varying vec2 point;
varying flat vec4 shot;

void vertex() {
	shot = INSTANCE_CUSTOM;
	point = VERTEX;
}

void fragment() {
	vec3 ink = COLOR.rgb;
	float kind = shot.x;
	float age = shot.y;
	float head = shot.z;
	// Unidades relativas à largura. A origem é sempre a ponta que colide.
	vec2 p = vec2(point.x, (point.y + 0.5) * shot.w - 0.5);
	float d = length(p);
	float u = clamp(p.y / (shot.w - 0.5), 0.0, 1.0);
	float fade = (1.0-u)*(1.0-u)*smoothstep(-0.06,0.12,p.y);
	float edge = 1.0-smoothstep(0.38,0.50,abs(p.x));
	float halo = exp(-12.0*d*d)*0.46;
	float mask = 1.0-smoothstep(head-0.017,head+0.017,d);
	float core = 1.0-smoothstep(head*0.22,head*0.80,d);
	float width = abs(p.x);
	if (kind < 0.5) {
		// O contorno vermelho é o limite de contato. A cauda é translúcida.
		float rim = 1.0-smoothstep(head+0.04,head+0.09,d);
		float wake = exp(-width*13.0)*fade;
		vec3 light = mix(ink,vec3(1.0,0.82,0.24),core);
		light = mix(light,vec3(0.23,0.016,0.065),rim*(1.0-mask));
		light += vec3(0.65,0.78,0.65)*(1.0-smoothstep(0.01,0.065,d));
		COLOR = vec4(light,max(rim, (halo + wake*0.60)*edge));
	} else {
		float trail = exp(-width*17.0)*fade;
		float hot = exp(-width*38.0)*fade;
		if (kind < 1.5) {
			// Fóton, agulha com dois filetes de luz.
			trail += 0.55*fade*exp(-abs(width-0.115*(1.0-u))*58.0);
			hot *= 1.55;
		} else if (kind < 2.5) {
			float shell = abs(length(p*vec2(1.0,0.79))-0.21);
			trail += (0.75+0.22*sin(age*34.0))*exp(-shell*46.0);
			trail += 0.75*exp(-abs(p.x-0.16*sin(age*30.0+p.y*7.0))*30.0)*fade;
		} else if (kind < 3.5) {
			float fins = abs(width-0.09-p.y*0.18);
			trail += (1.0-smoothstep(0.0,0.046,fins))*step(0.0,p.y)*(1.0-smoothstep(0.22,0.30,p.y));
			hot += (0.8+0.2*sin(29.0*p.y-age*61.0))*exp(-width*13.0)*fade;
		} else if (kind < 4.5) {
			float helix = 0.15*sin(8.0*p.y-age*29.0);
			trail += exp(-abs(width-abs(helix))*52.0)*fade;
		} else if (kind < 5.5) {
			float facet = width+abs(p.y-0.06)*0.57;
			trail += 1.0-smoothstep(0.14,0.18,facet);
			hot += 1.0-smoothstep(0.07,0.12,facet);
		} else if (kind > 6.5) {
			trail += exp(-abs(width-0.16*p.y)*38.0)*fade;
		}
		float streak = exp(-abs(p.y)*55.0-width*6.5);
		vec3 light = ink + (core+hot+streak)*vec3(0.86,0.96,1.0);
		float alpha = clamp(mask+trail+halo+streak,0.0,1.0)*edge;
		COLOR = vec4(light,alpha);
	}
}
