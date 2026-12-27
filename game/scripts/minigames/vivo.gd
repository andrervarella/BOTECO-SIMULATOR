class_name Vivo
## CENÁRIO VIVO (27/12/2026, pedido do André): nenhum minigame ou cena fica com cara de foto.
## fundo(): troca o desenho parado por um que respira (roupa no varal, gente, luz). As outras funções põem bicho, fumaça, gente e poeira por cima.
## Coordenadas sempre em pixels da imagem (688x384); k = escala na tela, off = canto da imagem na tela.

const SH := "res://assets/ui/minigames/vida.gdshader"
const AM := Color(1.0, 0.72, 0.32)      # luz de lâmpada
const FR := Color(0.62, 0.95, 1.0)      # luz fria
const RS := Color(1.0, 0.30, 0.62)      # rosa
## z = [x, y, raio x, raio y, anda x, anda y, velocidade, tipo]   l = [x, y, raio, força, cor, velocidade]
const Z := {
	"calcada": {"z": [[130, 130, 92, 22, 3.4, 0, 1.6, 1], [201, 142, 16, 18, 1.6, 0, 1.3, 0]], "l": [[660, 170, 70, 0.12, AM, 1.4]]},
	"espetinho_rua": {"z": [[145, 112, 92, 74, 1.8, 0.6, 1.1, 0], [530, 130, 90, 30, 2.4, 0.8, 1.5, 1]], "l": [[450, 150, 40, 0.22, AM, 1.6], [495, 145, 40, 0.22, AM, -2.4], [540, 122, 40, 0.22, AM, 2.0], [580, 118, 40, 0.20, AM, 1.3], [572, 236, 70, 0.26, Color(1, 0.45, 0.15), -3.0]]},
	"vassourada": {"z": [], "l": [[86, 36, 70, 0.20, AM, 1.6], [264, 36, 70, 0.20, AM, 2.3], [452, 36, 70, 0.20, AM, -5.0], [651, 36, 60, 0.20, AM, 1.9], [381, 88, 62, 0.14, FR, -9.0], [566, 178, 110, 0.12, AM, 0.8]]},
	"obra_vazia": {"z": [[462, 200, 12, 18, 3.0, 0, 2.2, 1], [152, 122, 38, 32, 1.6, 0.6, 1.4, 0], [662, 142, 30, 34, 1.6, 0.6, 1.2, 0]], "l": [[345, 165, 110, 0.10, AM, 0.6], [679, 147, 10, 0.5, AM, -3.0]]},
	"salao": {"z": [], "l": [[197, 35, 70, 0.10, FR, -9.0], [486, 35, 70, 0.07, FR, 1.3]]},
	"mesa_firmino": {"z": [[342, 46, 60, 34, 3.0, 0, 1.3, 1]], "l": [[342, 60, 130, 0.12, AM, 1.3]]},
	"paisagem": {"z": [[94, 177, 28, 48, 2.6, 0, 1.6, 1]], "l": [[657, 157, 50, 0.16, AM, -2.0], [119, 96, 44, 0.16, AM, 1.7], [314, 121, 44, 0.14, AM, 1.2], [415, 107, 80, 0.10, FR, -11.0], [86, 245, 16, 0.5, AM, -6.0], [122, 245, 16, 0.5, AM, -7.0]]},
	"rua": {"z": [[173, 18, 56, 20, 5.0, 0, 0.35, 2], [425, 60, 60, 16, 4.0, 0, 0.3, 2], [208, 130, 26, 24, 1.6, 0, 1.5, 0]], "l": []},
	"beco": {"z": [[442, 98, 52, 34, 4.0, 0, 2.0, 1], [281, 120, 60, 66, 1.6, 0, 1.1, 1]], "l": []},
	"fuga1": {"z": [], "l": [[156, 76, 80, 0.10, FR, 1.1], [299, 104, 80, 0.16, FR, -10.0], [455, 85, 80, 0.10, FR, 1.6]]},
	"brasa": {"z": [[120, 24, 150, 34, 1.6, 1.6, 1.7, 1], [344, 24, 150, 34, 1.6, 1.6, 1.9, 1], [570, 24, 150, 34, 1.6, 1.6, 1.6, 1]], "l": [[449, 31, 70, 0.22, AM, -2.4], [240, 236, 110, 0.18, Color(1, 0.35, 0.1), -3.1], [400, 236, 110, 0.18, Color(1, 0.35, 0.1), -2.6]]},
	"sinuca": {"z": [], "l": [[344, 200, 300, 0.07, AM, 1.0]]},
	"truco": {"z": [], "l": [[344, 180, 330, 0.08, AM, 0.9]]},
	"baile": {"z": [[177, 203, 40, 86, 0, 2.2, 6.4, 2], [455, 200, 32, 70, 0, 2.2, 6.4, 2], [62, 105, 46, 60, 0, 2.0, 6.4, 2]], "l": [[342, 54, 60, 0.30, Color.WHITE, -5.0], [97, 33, 26, 0.6, RS, 3.2], [592, 33, 26, 0.6, Color(0.6, 0.3, 1), 2.7], [202, 82, 22, 0.6, FR, 3.9], [455, 82, 22, 0.6, RS, 2.2], [632, 190, 60, 0.12, FR, 1.4]]},
	"baile_festa": {"z": [[177, 203, 40, 86, 0, 2.2, 6.4, 2], [455, 200, 32, 70, 0, 2.2, 6.4, 2], [240, 110, 90, 30, 2.4, 0.6, 1.8, 1], [430, 110, 90, 30, 2.4, 0.6, 2.1, 1]], "l": [[342, 54, 60, 0.30, Color.WHITE, -5.0], [97, 33, 26, 0.6, RS, 3.2], [592, 33, 26, 0.6, Color(0.6, 0.3, 1), 2.7], [202, 82, 22, 0.6, FR, 3.9], [455, 82, 22, 0.6, RS, 2.2], [632, 190, 60, 0.12, FR, 1.4]]},
	"rubao_rua": {"z": [[251, 322, 36, 20, 0, 1.4, 2.0, 0], [442, 146, 30, 12, 2.4, 0, 2.1, 1], [193, 140, 28, 28, 1.6, 0, 1.3, 0], [591, 141, 28, 34, 1.6, 0, 1.5, 0], [185, 34, 60, 16, 5, 0, 0.3, 2]], "l": []},
	"igreja_quermesse": {"z": [[70, 72, 90, 26, 2.4, 0.8, 1.7, 1], [618, 78, 90, 26, 2.4, 0.8, 1.9, 1], [262, 48, 80, 30, 2.0, 0.6, 1.5, 1], [430, 56, 80, 34, 2.0, 0.6, 1.6, 1], [165, 102, 18, 42, 3.6, 0, 1.3, 1], [479, 86, 20, 52, 3.6, 0, 1.1, 1], [640, 247, 20, 16, 1.5, 2.0, 5.0, 0]],
		"l": [[223, 85, 50, 0.14, AM, 1.2], [260, 114, 40, 0.14, AM, 1.6], [428, 115, 40, 0.14, AM, 1.4], [317, 175, 14, 0.5, AM, -6.0], [370, 175, 14, 0.5, AM, -7.0], [527, 151, 60, 0.10, FR, 0.7]]},
	"obra_casa": {"z": [[535, 208, 48, 18, 3.0, 0, 2.0, 1], [352, 104, 84, 26, 1.5, 2.2, 1.3, 1]], "l": [[630, 150, 12, 0.4, AM, -3.0]]},
	"pagode_feijoada": {"z": [[84, 252, 74, 112, 1.5, 2.6, 5.0, 3], [162, 185, 52, 98, 1.6, 2.2, 4.6, 3], [262, 185, 56, 130, 3.4, 2.4, 4.8, 3], [370, 165, 50, 96, 1.6, 2.2, 4.4, 3], [517, 150, 74, 110, 1.6, 1.6, 2.4, 0], [628, 263, 58, 104, 1.4, 2.4, 4.9, 3], [617, 146, 44, 44, 1.0, 2.0, 4.2, 3], [345, 341, 66, 32, 0, 1.4, 2.2, 0], [170, 24, 180, 24, 2.0, 0.8, 1.7, 1], [520, 24, 180, 24, 2.0, 0.8, 1.9, 1]], "l": []},
	"primas_fachada": {"z": [[466, 269, 26, 44, 0.8, 1.4, 1.6, 0], [518, 325, 32, 16, 0, 1.3, 1.9, 0], [388, 224, 26, 50, 1.8, 0, 1.9, 1]], "l": [[392, 110, 90, 0.26, RS, -4.0], [388, 235, 70, 0.12, AM, 1.4], [300, 150, 40, 0.16, AM, 2.4], [470, 150, 40, 0.16, AM, 2.9]]},
	"primas_salao": {"z": [[92, 262, 34, 76, 1.6, 1.8, 2.6, 0], [140, 262, 34, 76, 1.6, 1.8, 2.9, 0], [574, 183, 42, 50, 0.8, 1.8, 1.8, 0], [280, 190, 50, 66, 2.4, 0, 1.4, 1]], "l": [[343, 53, 60, 0.32, Color.WHITE, -5.0], [394, 228, 56, 0.24, RS, 3.0], [191, 80, 44, 0.2, RS, 1.8], [483, 103, 44, 0.2, RS, 2.2], [538, 68, 44, 0.2, RS, 1.5], [300, 290, 120, 0.12, FR, 1.1]]},
	"vendinha": {"z": [[168, 58, 34, 30, 1.8, 0, 1.4, 1], [523, 90, 26, 36, 2.4, 0, 1.2, 1], [293, 78, 24, 24, 1.8, 0, 1.5, 1]], "l": [[221, 83, 50, 0.16, AM, 1.3], [259, 114, 34, 0.16, AM, 1.7], [426, 119, 34, 0.16, AM, -2.0], [606, 220, 70, 0.08, FR, -9.0]]},
	"velorio": {"z": [[108, 239, 28, 54, 1.4, 2.2, 1.8, 0], [372, 211, 50, 76, 1.2, 1.2, 1.1, 0], [472, 215, 50, 78, 1.2, 1.2, 1.3, 0], [572, 215, 56, 78, 1.2, 1.2, 1.2, 0], [272, 172, 84, 36, 1.0, 1.2, 1.0, 0], [250, 302, 32, 16, 0, 1.4, 1.9, 0]],
		"l": [[194, 205, 16, 0.5, AM, -6.0], [327, 205, 16, 0.5, AM, -7.0], [161, 300, 16, 0.5, AM, -5.0], [296, 297, 16, 0.5, AM, -6.5], [222, 85, 50, 0.12, AM, 1.2], [427, 116, 40, 0.12, AM, -2.0]]},
	"vaneirao_tias": {"z": [[44, 203, 44, 130, 1.4, 3.0, 4.6, 3], [122, 200, 40, 130, 1.4, 3.0, 4.9, 3], [183, 195, 36, 120, 1.4, 3.0, 4.4, 3], [233, 190, 30, 110, 1.4, 2.6, 5.1, 3], [330, 225, 100, 150, 4.6, 2.4, 2.4, 0], [594, 137, 60, 112, 1.6, 2.4, 4.7, 3], [477, 142, 56, 44, 1.0, 2.2, 4.3, 3], [170, 24, 180, 22, 2.0, 0.8, 1.7, 1], [520, 40, 180, 24, 2.0, 0.8, 1.9, 1]], "l": [[94, 28, 30, 0.4, Color(0.3, 1, 0.4), 3.0], [200, 26, 30, 0.4, Color(1, 0.3, 0.3), 3.6], [430, 45, 30, 0.4, Color(0.3, 0.6, 1), 2.6], [540, 30, 30, 0.4, AM, 3.3]]},
	"time_unidos": {"z": [[151, 192, 48, 134, 2.4, 1.8, 2.6, 0], [245, 170, 42, 104, 0.8, 1.6, 1.5, 0], [340, 165, 48, 104, 1.6, 1.6, 1.8, 0], [420, 170, 40, 104, 0.8, 1.6, 1.4, 0], [506, 175, 48, 112, 0.8, 1.6, 1.2, 0], [184, 264, 46, 74, 1, 1.4, 1.7, 0], [284, 265, 46, 74, 1, 1.4, 1.5, 0], [390, 265, 46, 74, 1, 1.4, 1.6, 0], [512, 265, 46, 74, 2, 1.4, 1.3, 0], [317, 342, 64, 26, 0, 1.4, 2.0, 0], [46, 148, 48, 44, 1, 2.2, 3.0, 3], [623, 150, 54, 44, 1, 2.2, 3.3, 3]], "l": []},
	"apagao_bairro": {"z": [[161, 40, 170, 40, 6, 0, 0.35, 2], [494, 203, 116, 18, 2.2, 0, 1.8, 1], [560, 60, 130, 36, 6, 0, 0.3, 2]], "l": [[453, 48, 80, 0.12, Color(0.7, 0.8, 1), 0.7], [513, 259, 18, 0.5, AM, -6.0], [616, 264, 18, 0.5, AM, -5.0]]},
	"ovo_cobranca": {"z": [[102, 234, 38, 112, 2.4, 1.6, 2.2, 0], [344, 245, 158, 84, 0, 1.3, 19.0, 0], [294, 167, 74, 28, 0.8, 1.6, 17.0, 2], [133, 87, 24, 22, 1, 1.6, 2.4, 0], [305, 75, 34, 24, 1, 1.6, 2.7, 0], [638, 46, 28, 32, 1.6, 1.6, 2.5, 0], [555, 201, 96, 60, 1.2, 2.2, 3.6, 3]], "l": []},
	"campo_varzea": {"z": [[46, 151, 38, 48, 1.4, 2.4, 3.2, 3], [545, 150, 50, 48, 1.4, 2.4, 3.6, 3], [79, 265, 24, 20, 1.6, 1.2, 3.0, 0]], "l": []},
	"vassoura_sumiu": {"z": [[277, 279, 56, 40, 1.8, 1.8, 2.8, 0]], "l": [[331, 145, 80, 0.08, AM, 0.8]]},
	"louco_beto": {"z": [[357, 163, 60, 124, 1.0, 1.8, 1.9, 0], [343, 300, 84, 90, 0.6, 1.6, 2.4, 2], [78, 205, 20, 24, 1.6, 1.2, 3.0, 0], [385, 42, 56, 44, 1.6, 0, 1.3, 0], [668, 147, 22, 44, 1.0, 1.6, 2.4, 0]], "l": [[80, 40, 120, 0.10, AM, 0.7]]},
	"louco_firmino": {"z": [[467, 113, 116, 116, 2.6, 2.4, 9.0, 0], [478, 47, 48, 34, 1.4, 3.0, 4.0, 2], [57, 174, 62, 104, 1.4, 1.8, 7.0, 0], [123, 130, 40, 54, 1.4, 1.8, 8.0, 0], [212, 155, 62, 94, 1.4, 1.8, 6.0, 0], [595, 141, 40, 64, 1.4, 1.8, 7.5, 0], [650, 185, 56, 112, 1.4, 1.8, 6.6, 0]], "l": []},
	"louco_genivaldo": {"z": [[350, 141, 94, 124, 1.6, 2.2, 5.0, 0], [427, 180, 62, 44, 2.0, 1.4, 5.0, 2], [522, 108, 46, 74, 1.4, 2.6, 5.0, 3], [577, 119, 42, 54, 1.4, 2.8, 5.6, 3], [649, 141, 52, 84, 1.4, 2.4, 4.6, 3], [17, 110, 26, 62, 0.8, 1.6, 1.6, 0]], "l": []},
	"louco_gumercindo": {"z": [[380, 139, 104, 124, 1.0, 2.2, 2.0, 0], [47, 150, 46, 74, 1.8, 0.6, 13.0, 0], [141, 145, 56, 94, 1.8, 0.6, 14.0, 0], [210, 135, 42, 84, 1.8, 0.6, 12.0, 0], [474, 117, 42, 54, 1.8, 0.6, 13.5, 0], [557, 150, 52, 94, 1.8, 0.6, 12.5, 0], [629, 160, 52, 94, 1.8, 0.6, 14.5, 0]], "l": []},
	"louco_naldo": {"z": [[578, 161, 104, 154, 1.8, 2.2, 3.4, 0], [79, 194, 64, 84, 1.4, 3.0, 5.0, 3], [134, 139, 54, 64, 1.4, 3.0, 5.5, 3], [212, 180, 58, 94, 1.4, 3.0, 4.7, 3], [423, 128, 52, 64, 2.2, 1.0, 8.0, 0], [345, 125, 62, 54, 1.4, 2.8, 5.2, 3], [112, 83, 92, 42, 1.0, 2.4, 4.4, 3], [401, 283, 38, 62, 0.6, 2.6, 3.0, 0]], "l": [[233, 14, 80, 0.14, AM, 1.6]]},
}

class Fundo extends TextureRect:
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; mouse_filter = Control.MOUSE_FILTER_IGNORE
		expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stretch_mode = TextureRect.STRETCH_SCALE
	func troca(tex: Texture2D, nome: String, tinta := Color.WHITE) -> void:
		texture = tex; material = Vivo.tinta(tex, nome, tinta)
	func poe(off: Vector2, k: float) -> void:
		if texture == null: return
		var s := Vector2(texture.get_width(), texture.get_height()) * k
		if position != off: position = off
		if size != s: size = s

static func tinta(tex: Texture2D, nome: String, cor := Color.WHITE) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(SH)
	var d: Dictionary = Z.get(nome, {}); var z := PackedVector4Array(); var v := PackedVector4Array(); var l := PackedVector4Array(); var c := PackedVector4Array()
	for q: Array in d.get("z", []): z.append(Vector4(q[0], q[1], q[2], q[3])); v.append(Vector4(q[4], q[5], q[6], q[7]))
	for q: Array in d.get("l", []): var w: Color = q[4]; l.append(Vector4(q[0], q[1], q[2], q[3])); c.append(Vector4(w.r, w.g, w.b, q[5]))
	m.set_shader_parameter("nz", z.size()); m.set_shader_parameter("nl", l.size())
	while z.size() < 16: z.append(Vector4(-9, -9, 1, 1)); v.append(Vector4.ZERO)
	while l.size() < 12: l.append(Vector4(-9, -9, 1, 0)); c.append(Vector4.ZERO)
	m.set_shader_parameter("zona", z); m.set_shader_parameter("mov", v); m.set_shader_parameter("luz", l); m.set_shader_parameter("cor", c)
	m.set_shader_parameter("tam", Vector2(tex.get_width(), tex.get_height())); m.set_shader_parameter("tinta", cor)
	return m

## Cenário atrás do minigame. Quem chama não pinta mais o fundo: só faz `_bgv.poe(off, k)` no começo do _draw.
static func fundo(host: Control, tex: Texture2D, nome: String, cor := Color.WHITE) -> Fundo:
	var f := Fundo.new(); f.show_behind_parent = true; f.troca(tex, nome, cor); host.add_child(f); host.move_child(f, 0)
	return f
## Igual ao MgUi.cover: devolve [k, off] e já encaixa o cenário.
static func cobre(f: Fundo, W: float, H: float) -> Array:
	var tw := float(f.texture.get_width()); var th := float(f.texture.get_height()); var k := maxf(W / tw, H / th); var off := Vector2((W - tw * k) / 2.0, (H - th * k) / 2.0)
	f.poe(off, k); return [k, off]

# ------------------------------------------------------------ BICHO, FUMAÇA, GENTE
static var _tx := {}
static func tx(p: String) -> Texture2D:
	if not _tx.has(p): _tx[p] = load(p) if ResourceLoader.exists(p) else null
	return _tx[p]

## Bando de pássaros passando longe.
static func passaros(ci: CanvasItem, k: float, off: Vector2, t: float, y := 46.0, cor := Color(0.12, 0.08, 0.12, 0.8), larg := 688.0) -> void:
	for i in 5:
		var x := fposmod(t * 17.0 - i * 13.0 - (i % 2) * 6.0, larg + 260.0) - 60.0; var p := off + Vector2(x, y + (i % 3) * 7.0 + sin(t * 0.8 + i) * 4.0) * k
		var a := sin(t * 9.0 + i * 1.3) * 2.6 * k; var s := 4.2 * k
		ci.draw_polyline(PackedVector2Array([p + Vector2(-s, -a), p, p + Vector2(s, -a)]), cor, 1.5 * k)

## Fumacinha subindo de um ponto.
static func fumaca(ci: CanvasItem, p: Vector2, k: float, t: float, cor := Color(0.85, 0.82, 0.8), n := 5, alt := 42.0) -> void:
	for i in n:
		var f := fposmod(t * 0.32 + float(i) / n, 1.0)
		ci.draw_circle(p + Vector2(sin(f * 6.0 + i * 1.9) * 5.0 * f, -alt * f) * k, (1.5 + 5.5 * f) * k, Color(cor, 0.20 * (1.0 - f)))

## Poeira boiando na luz.
static func poeira(ci: CanvasItem, R: Rect2, k: float, off: Vector2, t: float, n := 14, cor := Color(1.0, 0.92, 0.7)) -> void:
	for i in n:
		var h := float(hash(i * 7919) % 1000) / 1000.0; var g := float(hash(i * 104729) % 1000) / 1000.0
		var p := R.position + Vector2(fposmod(h * R.size.x + t * (3.0 + 5.0 * g) + sin(t * 0.7 + i) * 6.0, R.size.x), fposmod(g * R.size.y - t * (2.0 + 4.0 * h), R.size.y))
		ci.draw_rect(Rect2(off + p * k, Vector2(1.4, 1.4) * k), Color(cor, 0.10 + 0.30 * absf(sin(t * 1.3 + i * 2.0))))

## Ventilador de teto (visto de baixo, achatado).
static func ventilador(ci: CanvasItem, k: float, off: Vector2, c: Vector2, t: float, r := 34.0, vel := 7.0) -> void:
	for i in 4:
		var a := t * vel + TAU * i / 4.0; var u := Vector2(cos(a), sin(a) * 0.26); var v := Vector2(cos(a + 0.22), sin(a + 0.22) * 0.26)
		ci.draw_colored_polygon(PackedVector2Array([off + c * k, off + (c + u * r) * k, off + (c + v * r) * k]), Color(0.55, 0.45, 0.34, 0.9))
	ci.draw_circle(off + c * k, 3.2 * k, Color("2a1c14"))

## Mosca chata.
static func mosca(ci: CanvasItem, k: float, off: Vector2, c: Vector2, t: float, r := 26.0) -> void:
	var p := off + (c + Vector2(sin(t * 2.3) * r + sin(t * 7.1) * 6.0, cos(t * 1.7) * r * 0.6 + cos(t * 9.0) * 4.0)) * k
	ci.draw_circle(p, 1.5 * k, Color(0.05, 0.04, 0.04)); ci.draw_line(p + Vector2(-2.6, -1.6 * absf(sin(t * 60.0))) * k, p + Vector2(2.6, -1.6 * absf(sin(t * 60.0))) * k, Color(1, 1, 1, 0.5), k)

## Um morador parado que não para quieto: respira, vira pra conversar, gesticula. corte: mostra só da cintura pra cima (atrás de banco, muro, mesa).
static func gente(ci: CanvasItem, pid: String, pe: Vector2, esc: float, k: float, off: Vector2, t: float, i := 0, corte := 64.0, mod := Color.WHITE, anima := "") -> void:
	var tex := tx("res://assets/chars/%s.png" % pid)
	if tex == null: return
	var nc := int(tex.get_width() / 64.0); var fase := int(fmod(t * 0.35 + i * 1.7, 4.0)); var row: int = [0, 1, 0, 3][fase]; var col := 0
	var bob := -1.0 if fmod(t + i * 0.37, 1.4) < 0.7 else 0.0
	if row != 0 and fmod(t * 2.0 + i, 3.0) < 0.6: col = int(t * 8.0) % mini(5, nc)
	match anima:
		"festa": row = 0; col = 1 + int(t * 9.0 + i) % (mini(5, nc) - 1); bob = -absf(sin(t * 8.0 + i)) * 7.0
		"susto": row = 0; col = 0; bob = sin(t * 40.0 + i) * 1.2
	var s := esc * k; var p := off + pe * k
	if corte >= 64.0: elipse(ci, p, 13.0 * s, 3.4 * s)
	ci.draw_texture_rect_region(tex, Rect2(p.x - 32.0 * s, p.y + (bob - corte) * s, 64.0 * s, (corte - maxf(0.0, bob)) * s), Rect2(col * 64, row * 64, 64, corte - maxf(0.0, bob)), mod)

## Alguém atravessando o fundo de tempos em tempos.
static func passante(ci: CanvasItem, pid: String, y: float, esc: float, k: float, off: Vector2, t: float, espera := 9.0, vel := 34.0, x0 := -40.0, x1 := 728.0, mod := Color.WHITE, corte := 64.0, jan := Rect2()) -> void:
	var tex := tx("res://assets/chars/%s.png" % pid)
	if tex == null: return
	var c := (x1 - x0) / vel + espera; var u := fposmod(t, c * 2.0); var volta := u >= c; u = fmod(u, c) - espera * 0.4
	if u < 0.0 or u * vel > x1 - x0: return
	var x := x1 - u * vel if volta else x0 + u * vel; var n := int(tex.get_width() / 64.0); var s := esc * k; var p := off + Vector2(x, y) * k
	var fx := (1 + int(t * vel * 0.2) % (n - 1)) * 64.0; var a := 0.0; var b := 64.0
	if jan.size.x > 0.0:      # só aparece pelo vão da porta ou da janela
		var jx := off.x + jan.position.x * k; a = clampf((jx - (p.x - 32.0 * s)) / s, 0.0, 64.0); b = clampf((jx + jan.size.x * k - (p.x - 32.0 * s)) / s, 0.0, 64.0)
		if b <= a: return
	elif corte >= 64.0: elipse(ci, p, 13.0 * s, 3.4 * s, 0.25)
	ci.draw_texture_rect_region(tex, Rect2(p.x + (a - 32.0) * s, p.y - corte * s, (b - a) * s, corte * s), Rect2(fx + a, (3 if volta else 1) * 64, b - a, corte), mod)

## Gente passando na rua, vista pelos dois vãos da porta do bar à noite.
static func rua_da_porta(ci: CanvasItem, k: float, off: Vector2, t: float, vaos := [Rect2(245, 138, 96, 88), Rect2(349, 138, 99, 88)]) -> void:
	for v: Rect2 in vaos:
		passante(ci, "uelinton", 226.0, 1.0, k, off, t, 11.0, 30.0, 200.0, 500.0, Color(0.42, 0.44, 0.56), 64.0, v)
		passante(ci, "rosi", 226.0, 1.0, k, off, t + 9.0, 14.0, 22.0, 200.0, 500.0, Color(0.42, 0.44, 0.56), 64.0, v)
		passante(ci, "dirceu", 226.0, 1.0, k, off, t + 23.0, 19.0, 15.0, 200.0, 500.0, Color(0.42, 0.44, 0.56), 64.0, v)

## Quem torce, da folha grande (torcida.png): 0 Beto, 1 Tonhão, 2 Gumercindo, 3 Nelsinho, 4 Firmino, 5 Osvaldo. humor: torce | festa | triste | tenso.
static func torcedor(ci: CanvasItem, q: int, pe: Vector2, esc: float, k: float, off: Vector2, t: float, humor := "torce", ht := 9.0, espelha := false, mod := Color.WHITE) -> void:
	var tex := tx("res://assets/ui/minigames/torcida.png"); var a: Array = [0, [0, 1, 2, 1][int(t * 4.0 + q) % 4], 0.0]
	match humor:
		"festa": a = [0, mini(int(ht * 14.0), 4) if ht < 0.36 else 4 + int(ht * 9.0) % 5, absf(sin(ht * 7.0 + q)) * 13.0]
		"triste": a = [1, mini(int(ht * 10.0), 8) if ht < 1.4 else 7 + int(t * 2.0) % 2, 0.0]
		"tenso": a = [1, 3, absf(sin(t * 16.0)) * 1.5]
	if q == 5 and humor == "torce": a = [0, [3, 8, 3, 7][int(t * 3.0) % 4], 0.0]
	var e := esc * k; var p := off + pe * k; elipse(ci, p, 24.0 * e * 1.2, 5.0 * e * 1.2)
	var r := Rect2(p.x - 80.0 * e, p.y - 139.0 * e - float(a[2]) * k, 160.0 * e, 144.0 * e)
	if espelha: r.size.x = -r.size.x
	ci.draw_texture_rect_region(tex, r, Rect2(int(a[1]) * 160, (q * 2 + int(a[0])) * 144, 160, 144), mod)

## O Fiado passeando pelo chão.
static func fiado(ci: CanvasItem, y: float, x0: float, x1: float, esc: float, k: float, off: Vector2, t: float, vel := 26.0) -> void:
	var tex := tx("res://assets/chars/fiado.png"); var L := x1 - x0; var c := L / vel; var u := fposmod(t, c * 2.0 + 6.0); var x := x0; var row := 1; var anda := true
	if u < c: x = x0 + u * vel
	elif u < c + 3.0: x = x1; anda = false
	elif u < c * 2.0 + 3.0: x = x1 - (u - c - 3.0) * vel; row = 3
	else: x = x0; anda = false; row = 3
	var h := 48.0 * esc * k; var p := off + Vector2(x, y) * k; elipse(ci, p, 15.0 * esc * k, 4.0 * esc * k)
	ci.draw_texture_rect_region(tex, Rect2(p.x - h / 2, p.y - h * 0.9, h, h), Rect2((1 + int(t * 7.0) % 4 if anda else 0) * 48, row * 48, 48, 48))

static func elipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, a := 0.32) -> void:
	var o := PackedVector2Array()
	for i in 16: o.append(c + Vector2(cos(TAU * i / 16.0) * rx, sin(TAU * i / 16.0) * ry))
	ci.draw_colored_polygon(o, Color(0, 0, 0, a))

## Notinha de música saindo do rádio.
static func notas(ci: CanvasItem, p: Vector2, k: float, t: float, cor := Color("ffe08a")) -> void:
	var f := ThemeDB.fallback_font
	for i in 3:
		var u := fposmod(t * 0.45 + i / 3.0, 1.0); var q := p + Vector2(-6.0 + i * 7.0 + sin(u * 7.0 + i) * 6.0, -34.0 * u) * k
		ci.draw_circle(q, 2.3 * k, Color(cor, 1.0 - u)); ci.draw_line(q + Vector2(2.0, 0) * k, q + Vector2(2.0, -8.0) * k, Color(cor, 1.0 - u), 1.2 * k); ci.draw_line(q + Vector2(2.0, -8.0) * k, q + Vector2(5.6, -5.6) * k, Color(cor, 1.0 - u), 1.6 * k)
