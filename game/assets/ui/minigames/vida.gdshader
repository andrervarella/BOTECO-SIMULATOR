shader_type canvas_item;
// CENÁRIO VIVO (27/12/2026): mexe em pedaços do desenho sem precisar de arte nova.
// zona = centro x,y e raio x,y (em pixels da imagem). mov = quanto anda x, quanto anda y, velocidade, tipo.
// tipo 0: em pé no chão (a cabeça mexe, o pé fica). 1: pendurado (em cima preso, embaixo balança). 2: inteiro. 3: dança (pulinho no tempo).
uniform vec4 zona[16];
uniform vec4 mov[16];
uniform int nz = 0;
uniform vec4 luz[12];      // x, y, raio, força
uniform vec4 cor[12];      // rgb e velocidade (negativa = tremida de vela)
uniform int nl = 0;
uniform vec2 tam = vec2(688.0, 384.0);
uniform vec4 tinta : source_color = vec4(1.0);
void fragment() {
	vec2 p = UV * tam; vec2 d = vec2(0.0);
	for (int i = 0; i < nz; i++) {
		vec2 q = (p - zona[i].xy) / zona[i].zw; float r = dot(q, q);
		if (r >= 1.0) continue;
		float w = 1.0 - smoothstep(0.35, 1.0, r); float f = TIME * mov[i].z + float(i) * 1.7; float y = sin(f * 1.31 + 0.6);
		if (mov[i].w < 0.5) w *= clamp(0.55 - q.y * 0.55, 0.0, 1.0);
		else if (mov[i].w < 1.5) w *= clamp(0.45 + q.y * 0.55, 0.0, 1.0);
		else if (mov[i].w > 2.5) { w *= clamp(0.75 - q.y * 0.55, 0.0, 1.0); y = -abs(sin(f)); }
		d += vec2(mov[i].x * sin(f + q.y * 0.8), mov[i].y * y) * w;
	}
	vec4 c = texture(TEXTURE, (floor(p - d) + 0.5) / tam) * tinta;
	for (int j = 0; j < nl; j++) {
		float g = 1.0 - smoothstep(0.0, 1.0, distance(p, luz[j].xy) / luz[j].z);
		float v = cor[j].a; float a = 0.5 + 0.5 * sin(TIME * abs(v) + float(j) * 2.1);
		if (v < 0.0) a = 0.35 + 0.35 * sin(TIME * -v + float(j)) + 0.3 * sin(TIME * -v * 2.7 + float(j) * 3.0);
		c.rgb += cor[j].rgb * g * luz[j].w * a;
	}
	COLOR = c;
}
