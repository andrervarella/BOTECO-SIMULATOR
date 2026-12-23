shader_type canvas_item;
// Cena viva da vassourada: a arte pintada se mexe por deformação suave (sem recortar personagem, sem vídeo pesado).
uniform float t = 0.0;        // relógio da correria
uniform float ang = 0.0;      // giro da vassoura (rad)
uniform float pancada = 0.0;  // 1 na hora do acerto, cai até 0
uniform float tropeco = 0.0;  // final: Naldo tropeça no Fiado
uniform float riso = 0.6;     // o quanto os fregueses riem
uniform float zoom = 1.06;
uniform vec2 foco = vec2(640.0, 360.0);
uniform vec2 treme = vec2(0.0);
float g(vec2 p, float x, float y, float rx, float ry) { vec2 d = (p - vec2(x, y)) / vec2(rx, ry); return exp(-dot(d, d)); }
void fragment() {
	vec2 p = (UV * vec2(1280.0, 720.0) - foco) / zoom + foco - treme;
	float r = t * 13.0;
	vec2 m = vec2(0.0);
	m += g(p, 400.0, 350.0, 150.0, 230.0) * vec2(9.0 * sin(r * 0.5), -11.0 * abs(sin(r)));
	m += g(p, 890.0, 290.0, 150.0, 230.0) * vec2(9.0 * sin(r * 0.5 + 1.0) + 34.0 * pancada + 34.0 * tropeco, -9.0 * abs(sin(r + 1.0)) - 20.0 * pancada + 20.0 * tropeco);
	m += g(p, 1150.0, 230.0, 85.0, 85.0) * vec2(13.0 * sin(r * 1.3), 15.0 * cos(r * 1.3));
	m += g(p, 960.0, 130.0, 80.0, 80.0) * vec2(0.0, -14.0 * pancada);
	m += g(p, 790.0, 585.0, 150.0, 75.0) * vec2(6.0 * sin(r * 1.2), 16.0 * tropeco - 4.0 * abs(sin(r * 1.2)));
	m += g(p, 940.0, 505.0, 85.0, 75.0) * vec2(7.0 * sin(r * 0.9), 6.0 * sin(r * 1.8));
	m += g(p, 570.0, 500.0, 60.0, 60.0) * vec2(16.0 * sin(t * 20.0), 0.0);
	float h = -9.0 * riso;
	m += g(p, 65.0, 370.0, 95.0, 120.0) * vec2(0.0, h * abs(sin(t * 10.0)));
	m += g(p, 545.0, 205.0, 60.0, 80.0) * vec2(0.0, h * abs(sin(t * 10.0 + 2.2)));
	m += g(p, 655.0, 215.0, 60.0, 85.0) * vec2(0.0, h * abs(sin(t * 10.0 + 0.7)));
	vec2 q = p - m;
	// vassoura gira em volta da mão
	vec2 mao = vec2(250.0, 200.0);
	float a = -(ang + 0.05 * sin(r)) * g(q, 300.0, 95.0, 125.0, 120.0);
	vec2 d = q - mao;
	q = mao + vec2(d.x * cos(a) - d.y * sin(a), d.x * sin(a) + d.y * cos(a));
	// linha "fervendo" de desenho animado
	float k = floor(t * 8.0);
	q += 1.1 * vec2(sin(q.y * 0.045 + k * 2.1), sin(q.x * 0.05 + k * 1.7));
	COLOR = texture(TEXTURE, clamp(q / vec2(1280.0, 720.0), vec2(0.001), vec2(0.999)));
}
