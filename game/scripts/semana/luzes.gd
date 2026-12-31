extends Node2D
class_name Luzes
## LUZ VIVA (23/12/2026): poste, letreiro, janela, TV, jukebox e varal, cada um no seu ritmo.
## Só brilho somado em cima da arte (barato no celular). Luz calculada, só as duas do balcão (_ponto).

var L: Array = []   # [sprite, tipo, fase, força]
var t := 0.0
static var _tex: GradientTexture2D

static func poe(M) -> void:
	if M.auto: return
	var root: Node2D = M.map_data["node"]
	var velho = root.get_node_or_null("luzes")
	if velho: velho.name = "x"; velho.queue_free()
	var h: float = GS.minutes / 60.0
	var noite: float = 1.0 if h >= 18.5 else (0.45 if h >= 17.0 else 0.0)
	var n := Luzes.new(); n.name = "luzes"; n.z_index = 20
	root.add_child(n)
	if M.map_id == "rua": n._rua(noite)
	elif M.map_id == "bar": n._bar(noite)

static func brilho() -> GradientTexture2D:
	if _tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0]); g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.32), Color(1, 1, 1, 0)])
		_tex = GradientTexture2D.new(); _tex.gradient = g; _tex.fill = GradientTexture2D.FILL_RADIAL
		_tex.fill_from = Vector2(0.5, 0.5); _tex.fill_to = Vector2(1.0, 0.5); _tex.width = 64; _tex.height = 64
	return _tex

static var _mat: CanvasItemMaterial
func _luz(p: Vector2, tam: Vector2, cor: Color, forca: float, tipo := "fixa") -> void:
	if forca <= 0.0: return
	var s := Sprite2D.new(); s.texture = brilho()
	if _mat == null: _mat = CanvasItemMaterial.new(); _mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = _mat; s.position = p; s.scale = tam / 64.0
	s.modulate = Color(cor, forca)
	add_child(s)
	L.append([s, tipo, randf() * 10.0, forca])

func _rua(n: float) -> void:
	if n <= 0.0: set_process(false); return
	var i := 0
	for x in [795, 1620, 2250]:
		var tipo: String = "falha" if i == 1 else "fixa"   # o poste do meio tá com mau contato desde a última eleição
		_luz(Vector2(x + 14, 206), Vector2(90, 80), Color("ffd98a"), 0.85 * n, tipo)
		_luz(Vector2(x + 10, 402), Vector2(260, 90), Color("ffb347"), 0.6 * n, tipo)
		i += 1
	_luz(Vector2(570, 164), Vector2(230, 70), Color("ff8a4a"), 0.8 * n, "letreiro")
	_luz(Vector2(642, 360), Vector2(120, 130), Color("ff9f33"), 0.85 * n)          # porta do bar aberta
	_luz(Vector2(536, 300), Vector2(210, 110), Color("ffb347"), 0.55 * n)         # vitrine de garrafa
	_luz(Vector2(1010, 116), Vector2(200, 60), Color("ff6a4a"), 0.3 * n, "falha")
	_luz(Vector2(1420, 330), Vector2(190, 110), Color("ffe08a"), 0.6 * n)
	_luz(Vector2(2064, 300), Vector2(80, 80), Color("ffd28a"), 0.6 * n)            # a Dona Cotinha nunca apaga a luz
	_luz(Vector2(1930, 570), Vector2(150, 100), Color("ffcf7a"), 0.4 * n)
	if int(GS.f("casa_nivel", 0)) >= 3: _luz(Vector2(200, 320), Vector2(130, 90), Color("ffd28a"), 0.45 * n)

## Luz de verdade (31/12/2026): SÓ no balcão, duas e sem sombra projetada. Clareia e tinge quem chega perto. Não espalhar pelo jogo.
func _ponto(p: Vector2, tam: Vector2, cor: Color, forca: float, tipo: String) -> void:
	var l := PointLight2D.new(); l.texture = brilho(); l.position = p; l.scale = tam / 64.0; l.color = cor; l.energy = forca; l.shadow_enabled = false
	add_child(l); L.append([l, tipo, randf() * 10.0, forca])

func _balcao(n: float) -> void:
	var K := 1.5
	_ponto(Vector2(84, 66) * K, Vector2(330, 210), Color("ffc05a"), 0.22 + 0.5 * n, "fixa")
	var nv := Sprite2D.new(); nv.name = "neon"; nv.texture = load("res://assets/cenario/neon.png"); nv.scale = Vector2(K, K); nv.position = Vector2(214, 44) * K
	nv.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; nv.z_index = -20; nv.z_as_relative = true; add_child(nv); L.append([nv, "neon", 3.0, 1.0])
	_luz(Vector2(214, 44) * K, Vector2(120, 52), Color("ff4896"), 0.3 + 0.35 * n, "neon"); (L[-1] as Array)[2] = 3.0
	_ponto(Vector2(212, 84) * K, Vector2(210, 170), Color("ff5aa0"), 0.2 + 0.5 * n, "neon"); (L[-1] as Array)[2] = 3.0

func _bar(n: float) -> void:
	var K := 1.5
	_balcao(n)
	var mel: Array = GS.f("mut_melhorias", [])
	if n > 0.0:
		for x in [64, 192]: _luz(Vector2(x, 21) * K, Vector2(150, 130), Color("ffc163"), 0.5 * n)
		_luz(Vector2(88, 170) * K, Vector2(230, 130), Color("ffd98a"), 0.3 * n)       # lâmpada da sinuca
		_luz(Vector2(214, 72) * K, Vector2(110, 80), Color("ffb347"), 0.4 * n)         # estufa
	_luz(Vector2(168 if mel.has("tv") else 160, 26) * K, Vector2(110, 90), Color("8fd0ff"), 0.22 + 0.4 * n, "tv")
	if mel.has("jukebox"): _luz(Vector2(170, 62) * K, Vector2(110, 120), Color("ff7ad0"), 0.2 + 0.3 * n, "jukebox")
	if mel.has("varal"):
		for i in 9: _luz(Vector2(26 + i * 20, 12 + 3 * sin(i * 1.3)) * K, Vector2(26, 26), [Color("ff6a5a"), Color("ffe06a"), Color("7ae08a"), Color("7ac0ff")][i % 4], 0.45 + 0.4 * n, "pisca")

func _process(d: float) -> void:
	t += d
	for l in L:
		var f: float = 1.0
		var p: float = t + float(l[2])
		match String(l[1]):
			"fixa": f = 0.96 + 0.04 * sin(p * 2.0)
			"falha": f = 0.15 if fmod(p, 7.0) < 0.12 or (fmod(p, 7.0) > 0.3 and fmod(p, 7.0) < 0.38) or fmod(p, 11.0) > 10.6 else 1.0
			"letreiro": f = 0.85 + 0.15 * sin(p * 3.0)
			"tv": f = 0.65 + 0.35 * absf(sin(floorf(p * 5.0) * 1.7))
			"jukebox":
				f = 0.7 + 0.3 * sin(p * 4.0)
				l[0].modulate = Color.from_hsv(fmod(p * 0.12, 1.0), 0.55, 1.0, l[0].modulate.a)
			"neon": f = 0.25 if fmod(p, 9.0) < 0.07 or (fmod(p, 9.0) > 0.16 and fmod(p, 9.0) < 0.21) else 0.95 + 0.05 * sin(p * 5.0)
			"pisca": f = 1.0 if fmod(p, 1.6) < 1.1 else 0.25
		if l[0] is PointLight2D: l[0].energy = float(l[3]) * f
		else: l[0].modulate.a = float(l[3]) * f
