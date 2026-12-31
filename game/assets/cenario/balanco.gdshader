shader_type canvas_item;
// PANO QUE BALANÇA (31/12/2026): em cima fica preso, embaixo anda pixel inteiro, com rajada de vento que vem e vai.
uniform float preso = 0.0;    // linhas de cima que não mexem
uniform float amp = 2.0;      // quantos pixels a ponta anda
uniform float vel = 1.6;
uniform float fase = 0.0;
uniform float tira = 0.0;     // cortina de fita: cada tira de N pixels tem o seu ritmo
void fragment() {
	vec2 tam = 1.0 / TEXTURE_PIXEL_SIZE; vec2 p = floor(UV * tam);
	float k = clamp((p.y - preso) / max(tam.y - preso, 1.0), 0.0, 1.0);
	float f = fase + (tira > 0.0 ? floor(p.x / tira) * 0.55 : 0.0);
	float raj = 0.55 + 0.45 * sin(TIME * 0.37 + fase);
	float d = floor(sin(TIME * vel + f - k * 1.4) * amp * k * raj + 0.5);
	vec2 q = vec2(p.x - d, p.y);
	vec4 c = texture(TEXTURE, (q + 0.5) / tam);
	COLOR = (q.x < 0.0 || q.x >= tam.x) ? vec4(0.0) : c * COLOR;
}
