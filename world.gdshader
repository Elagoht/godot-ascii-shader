shader_type canvas_item;
render_mode unshaded;

// Prosedürel 2B dünya: fbm yükseklik haritası -> biyom renkleri.
uniform vec2 seed_offset = vec2(0.0);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 5; i++) {
		v += amp * vnoise(p);
		// dondur + buyut
		p = vec2(p.x * 0.8 - p.y * 0.6, p.x * 0.6 + p.y * 0.8) * 2.03;
		amp *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV * 4.0 + seed_offset;
	vec2 drift = vec2(TIME * 0.015, TIME * 0.006);
	float e = fbm(p + drift);

	vec3 col;
	if (e < 0.38) {
		col = vec3(0.02, 0.08, 0.30); // derin su
	} else if (e < 0.48) {
		col = mix(vec3(0.02, 0.08, 0.30), vec3(0.10, 0.38, 0.75), smoothstep(0.38, 0.48, e)); // su
	} else if (e < 0.53) {
		col = vec3(0.85, 0.74, 0.45); // kum
	} else if (e < 0.63) {
		col = mix(vec3(0.20, 0.62, 0.22), vec3(0.08, 0.42, 0.14), smoothstep(0.53, 0.63, e)); // cimen -> orman
	} else if (e < 0.72) {
		col = mix(vec3(0.08, 0.42, 0.14), vec3(0.45, 0.41, 0.38), smoothstep(0.63, 0.72, e)); // tas
	} else if (e < 0.82) {
		col = mix(vec3(0.45, 0.41, 0.38), vec3(0.70, 0.70, 0.74), smoothstep(0.72, 0.82, e)); // dag
	} else {
		col = vec3(0.93, 0.95, 0.98); // kar
	}

	float d = fbm(p * 3.7 + 71.3);
	col *= 0.88 + 0.24 * d;

	// rastgele parlak noktalar (cicek/isik) — ASCII tarafinda acik renk glif cikarir
	float sp = vnoise(p * 26.0 + 13.7);
	if (sp > 0.985 && e > 0.53 && e < 0.72) {
		col = vec3(1.0, 0.85, 0.25);
	}

	COLOR = vec4(col, 1.0);
}
