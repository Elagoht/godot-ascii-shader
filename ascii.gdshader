shader_type canvas_item;
render_mode unshaded;

// Fare konumundan dikey cizgi: solda ham goruntu, sagda ASCII.
// ASCII hucreleri: arkaplan = 16 koyu paletten en yakin, glif = 16 acik paletten en yakin.
uniform sampler2D screen_tex : hint_screen_texture;
uniform sampler2D ascii_tex;
uniform sampler2D bg_pal;
uniform sampler2D fg_pal;
uniform float mouse_u = 0.5;  // 0..1 ekran genisligi orani
uniform float cell_size = 8.0; // piksel cinsinden karakter hucresi
uniform bool debug_grid = false; // POC: hücre kenarlarını kırmızı çiz

void fragment() {
	float w = float(textureSize(screen_tex, 0).x);
	float mx = mouse_u * w;

	vec4 out_col;
	if (abs(FRAGCOORD.x - mx) < 1.5) {
		// bolme cizgisi
		out_col = vec4(1.0, 0.9, 0.3, 1.0);
	} else if (FRAGCOORD.x < mx) {
		// sol taraf: degismemis dunya
		out_col = vec4(texture(screen_tex, SCREEN_UV).rgb, 1.0);
	} else {
		// sag taraf: ASCII
		vec2 vp = vec2(textureSize(screen_tex, 0));
		vec2 cell = floor(FRAGCOORD.xy / cell_size);
		vec3 wcol = texture(screen_tex, (cell + vec2(0.5)) * cell_size / vp).rgb;

		// parlaklik -> rampa indeksi (0=bosluk, 9=en yogun)
		float lum = dot(wcol, vec3(0.299, 0.587, 0.114));
		int ri = int(floor(clamp(lum, 0.0, 1.0) * 9.0 + 0.5));

		// en yakin koyu (bg) ve acik (fg) palet rengi
		int bi = 0;
		int pi = 0;
		float bd = 1e9;
		float fd = 1e9;
		for (int i = 0; i < 16; i++) {
			vec3 b = texelFetch(bg_pal, ivec2(i, 0), 0).rgb;
			vec3 f = texelFetch(fg_pal, ivec2(i, 0), 0).rgb;
			float db = dot(wcol - b, wcol - b);
			float df = dot(wcol - f, wcol - f);
			if (db < bd) { bd = db; bi = i; }
			if (df < fd) { fd = df; pi = i; }
		}
		vec3 bgc = texelFetch(bg_pal, ivec2(bi, 0), 0).rgb;
		vec3 fgc = texelFetch(fg_pal, ivec2(pi, 0), 0).rgb;

		// hucre ici konum; FRAGCOORD ve atlas satir 0 ikisi de ustten baslar
		// glif 5x7: sutunlar atlas icinde +1..+5, satirlar 0..6 (7. satir bosluk)
		vec2 local = FRAGCOORD.xy - cell * cell_size;
		vec2 gcell = floor(local * (8.0 / cell_size));
		int gx = int(gcell.x);
		int gy = int(gcell.y);
		float on = 0.0;
		if (gx >= 1 && gx <= 5 && gy >= 0 && gy <= 6) {
			on = texelFetch(ascii_tex, ivec2(ri * 8 + gx, gy), 0).r;
		}

		if (debug_grid) {
			// POC debug: hücrenin sol kenarina ince kirmizi cizgi
			if (FRAGCOORD.x - cell.x * cell_size < 1.0) {
				out_col = vec4(0.9, 0.1, 0.1, 1.0);
			} else {
				out_col = vec4(bgc, 1.0);
			}
		} else {
			out_col = vec4(mix(bgc, fgc, on), 1.0);
		}
	}
	COLOR = out_col;
}
