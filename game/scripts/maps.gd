extends RefCounted
class_name Maps
## Monta os três mapas do recorte: rua, bar e oficina. Arte do PixelLab, escala 1,5.

const K := 1.5   # escala dos cenários (pixel art 32px -> 48px)

## Resultado: {"node": Node2D, "ysort": Node2D, "spawns": {}, "spots": [], "exits": [], "bounds": Rect2}
static func build(id: String) -> Dictionary:
	match id:
		"rua": return _rua()
		"bar": return _room("bar")
		"oficina": return _room("oficina")
		"casa": return _room("casa")
	return {}

static func _tex(path: String) -> Texture2D:
	var p := "res://assets/" + path
	return load(p) if ResourceLoader.exists(p) else null

static func _tile(parent: Node, tex: String, rect: Rect2, sc := K) -> void:
	var tr := TextureRect.new()
	tr.texture = _tex("maps/%s.png" % tex)
	tr.stretch_mode = TextureRect.STRETCH_TILE
	tr.position = rect.position
	tr.size = rect.size / sc
	tr.scale = Vector2(sc, sc)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)

## Sprite com pé (base) na posição informada: entra no Y-sort.
static func prop(parent: Node, name: String, foot: Vector2, sc := K, flip := false) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex("props/%s.png" % name)
	s.centered = false
	s.scale = Vector2(sc, sc)
	s.flip_h = flip
	s.name = name
	if s.texture:
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	s.position = foot
	parent.add_child(s)
	return s

static func wall(parent: Node, r: Rect2) -> StaticBody2D:
	var b := StaticBody2D.new()
	var c := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = r.size
	c.shape = sh
	c.position = r.position + r.size / 2
	b.add_child(c)
	parent.add_child(b)
	return b

static func sign_label(parent: Node, text: String, center: Vector2, width: float, fs := 15, col := Color("7a1e1e")) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.size = Vector2(width, fs + 8)
	l.position = center - l.size / 2
	l.z_index = 1
	parent.add_child(l)

# ------------------------------------------------------------------ RUA
static func _rua() -> Dictionary:
	var root := Node2D.new(); root.name = "rua"
	var ground := Node2D.new(); root.add_child(ground)
	ground.z_index = -2
	var W := 2500.0   # 1800 = rua original; 1800..2500 = Praça do Coreto (semana no bairro)
	_tile(ground, "calcada", Rect2(0, 0, W, 390))          # lotes/calçada norte
	_tile(ground, "meiofio", Rect2(0, 384, W, 15))
	_tile(ground, "asfalto", Rect2(0, 399, W, 141), 1.0)
	_tile(ground, "meiofio", Rect2(0, 540, W, 15))
	_tile(ground, "calcada", Rect2(0, 555, W, 55))
	_tile(ground, "grama", Rect2(0, 610, W, 170))
	_tile(ground, "terra", Rect2(620, 625, 560, 120))      # pracinha
	_tile(ground, "terra", Rect2(1840, 620, 620, 140))     # Praça do Coreto
	# faixa central tracejada
	for x in range(20, int(W), 70):
		var cr := ColorRect.new(); cr.color = Color("e8d27a"); cr.position = Vector2(x, 467); cr.size = Vector2(36, 4)
		ground.add_child(cr)
	# faixa de pedestre
	for i in 6:
		var cr := ColorRect.new(); cr.color = Color(0.93, 0.93, 0.9, 0.85); cr.position = Vector2(1220 + i * 16, 402); cr.size = Vector2(9, 136)
		ground.add_child(cr)
	var ys := Node2D.new(); ys.y_sort_enabled = true; ys.name = "ysort"; root.add_child(ys)
	# fachadas (pé em y=390)
	# terreno da casa do Adilson (22/12): o desenho muda conforme o nível da casa (semana/casa.gd)
	var CAm = load("res://scripts/semana/casa.gd")
	var ca := Sprite2D.new(); ca.name = "casa_adilson"; ca.centered = false; ca.scale = Vector2(K, K)
	ca.texture = load(CAm.textura()) if ResourceLoader.exists(CAm.textura()) else _tex("props/casa.png")
	ca.offset = Vector2(-ca.texture.get_width() / 2.0, -ca.texture.get_height()); ca.position = Vector2(200, 390)
	ys.add_child(ca)
	CAm.poe_placa(ca)
	load("res://scripts/venda/venda.gd").enfeita(ca)
	prop(ys, "fachada_bar", Vector2(570, 390))
	prop(ys, "fachada_oficina", Vector2(1010, 390))
	prop(ys, "fachada_mercearia", Vector2(1420, 390))
	# Fachadas ficam SEMPRE atrás de quem anda na calçada (a calçada desenhada nelas vai até y=390,
	# mas dá para andar a partir de y=352: sem isso o corpo do personagem "some" atrás da fachada).
	for fn in ["casa_adilson", "fachada_bar", "fachada_oficina", "fachada_mercearia"]:
		var fs: Node2D = ys.get_node_or_null(fn)
		if fs: fs.z_index = -1
	prop(ys, "poste", Vector2(795, 392), 1.3)
	prop(ys, "poste", Vector2(1620, 392), 1.3)
	prop(ys, "ponto_onibus", Vector2(150, 600))
	for x in [70, 520, 1300, 1560, 1730]:
		prop(ys, "arvore", Vector2(x, 690 + (x % 3) * 10), 1.2)
	# Praça do Coreto
	if ResourceLoader.exists("res://assets/props/coreto.png"):
		prop(ys, "coreto", Vector2(2130, 735), 1.25)
		prop(ys, "barraca_pastel", Vector2(1930, 612), 1.15)
		prop(ys, "mesa_plastico", Vector2(2350, 700), 1.15)
	var cs := prop(ys, "casa", Vector2(2020, 390), K, true)
	# Dona Cotinha na janela da casa da praça (fofoqueira oficial do bairro)
	if ResourceLoader.exists("res://assets/props/cotinha_janela.png"):
		var cj := prop(ys, "cotinha_janela", Vector2(2064, 318), K)
		cj.name = "cotinha"
	cs.z_index = -1
	prop(ys, "poste", Vector2(2250, 392), 1.3)
	for x in [1880, 2420]:
		prop(ys, "arvore", Vector2(x, 770), 1.2)
	prop(ys, "banco", Vector2(760, 650))
	prop(ys, "banco", Vector2(1010, 650))
	prop(ys, "arvore", Vector2(885, 700), 1.3)
	# letreiros (texto na engine)
	sign_label(root, "BAR DO OSVALDO", Vector2(570, 162), 130, 13)
	sign_label(root, "OFICINA DEUS DARÁ", Vector2(1010, 115), 120, 11, Color("8a1d1d"))
	sign_label(root, "Fiado só amanhã", Vector2(500, 330), 80, 7, Color("f4e6cb"))
	if ResourceLoader.exists("res://assets/props/barraca_pastel.png"):
		sign_label(root, "PASTEL", Vector2(1915, 534), 40, 7, Color("f4e6cb"))
	sign_label(root, "PRAÇA DO CORETO", Vector2(2130, 548), 140, 10, Color("f4e6cb"))
	# colisões: prédios, bordas, objetos
	wall(root, Rect2(0, 0, W, 352))
	wall(root, Rect2(-40, 0, 40, 800))
	wall(root, Rect2(W, 0, 40, 800))
	wall(root, Rect2(0, 760, W, 40))
	wall(root, Rect2(100, 586, 104, 18))     # ponto de ônibus
	wall(root, Rect2(785, 380, 20, 14)); wall(root, Rect2(1610, 380, 20, 14))
	for x in [70, 520, 1300, 1560, 1730]:
		wall(root, Rect2(x - 12, 676 + (x % 3) * 10, 24, 16))
	wall(root, Rect2(872, 686, 26, 16))
	wall(root, Rect2(2060, 690, 140, 50))     # coreto
	wall(root, Rect2(1880, 590, 100, 26))     # barraca de pastel
	wall(root, Rect2(2310, 680, 80, 26))      # mesa de plástico
	wall(root, Rect2(2240, 380, 20, 14))
	wall(root, Rect2(722, 636, 76, 16)); wall(root, Rect2(972, 636, 76, 16))
	return {
		"node": root, "ysort": ys, "bounds": Rect2(0, 0, W, 780),
		"spawns": {"inicio": Vector2(170, 618), "bar": Vector2(642, 372), "oficina": Vector2(1012, 372), "casa": Vector2(234, 376),
			"praca": Vector2(880, 660), "picape": Vector2(420, 470)},
		"exits": [
			{"rect": Rect2(618, 352, 48, 14), "to": "bar", "spawn": "porta", "label": "Bar do Osvaldo"},
			{"rect": Rect2(970, 352, 84, 14), "to": "oficina", "spawn": "porta", "label": "Oficina"},
			{"rect": Rect2(216, 352, 36, 14), "to": "casa", "spawn": "porta", "label": "Casa do Adilson"},
		],
		"spots": [
			{"id": "mercearia", "pos": Vector2(1420, 372), "label": "Olhar"},
			{"id": "casa", "pos": Vector2(140, 380), "label": "Casa do Adilson"},
			{"id": "ponto", "pos": Vector2(150, 612), "label": "Olhar"},
			{"id": "pastel", "pos": Vector2(1930, 632), "label": "Pastel"},
			{"id": "coreto", "pos": Vector2(2130, 670), "label": "Coreto"},
			{"id": "cotinha", "pos": Vector2(2064, 372), "label": "Dona Cotinha"},
		],
	}

# ------------------------------------------------------------------ MELHORIAS DO BAR (Mutirão da Lata)
## id -> [centro x, pé y (em px do mapa), largura no mapa, vai no chão]
const MELHORIA_POS := {"varal": [104, 17, 172, false], "tv": [168, 34, 30, false], "letreiro": [106, 32, 62, false], "jukebox": [170, 80, 30, true], "ventilador": [32, 164, 26, true]}
static func poe_melhorias(root: Node) -> void:
	if GS.f("mut_apresentou", false) and root.get_node_or_null("papelao") == null: _melhoria(root, "papelao", [40, 36, 26, false])
	for id in (GS.f("mut_melhorias", []) as Array):
		if root.get_node_or_null("mel_" + String(id)) != null or not MELHORIA_POS.has(id): continue
		_melhoria(root, String(id), MELHORIA_POS[id])
		var some: Array = {"tv": ["tv", "tv_caixa"], "letreiro": ["placa_a", "placa_b", "placa_t"]}.get(String(id), [])   # o novo toma o lugar do velho
		for n in some:
			if root.get_node_or_null(n): root.get_node(n).visible = false
## A lata SALVE O BAR em cima do balcão: vazia, pela metade e transbordando (muda sozinha quando entra dinheiro).
static func poe_lata(root: Node) -> void:
	if GS.step != "semana" and GS.step != "fim_semana": return
	var s := root.get_node_or_null("lata") as Sprite2D
	if s == null:
		s = Sprite2D.new(); s.name = "lata"; s.centered = false; s.z_index = 1
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.position = Vector2(92 * K, 62 * K); root.add_child(s)
		var l := UiTheme.label("SALVE\nO BAR", 14, Color("7a1e1e"), 0)
		l.add_theme_color_override("font_color", Color("7a1e1e")); l.add_theme_constant_override("line_spacing", -6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.name = "rotulo"; s.add_child(l)
		var ref: WeakRef = weakref(s)
		var muda := func(): if ref.get_ref(): _lata_nivel(ref.get_ref())
		GS.changed.connect(muda)
		s.tree_exiting.connect(func(): if GS.changed.is_connected(muda): GS.changed.disconnect(muda))
	_lata_nivel(s)
static func _lata_nivel(s: Sprite2D) -> void:
	var v: float = float(GS.f("lata_bar", 0.0))
	var n: int = 0 if v < 20.0 else (1 if v < 170.0 else 2)
	if s.has_meta("n") and int(s.get_meta("n")) == n: return
	s.set_meta("n", n)
	s.texture = load("res://assets/props/cena/lata_%d.png" % n)
	s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	var l: Label = s.get_node("rotulo")
	l.scale = Vector2(0.42, 0.42)   # letra desenhada grande e encolhida: fica nítida no rótulo
	l.size = Vector2(44, 34); l.position = Vector2(-9.2, -23.5)

## Lugar cativo do jogador (status por tempo de jogo): o móvel muda conforme o nível.
static func lugar_pos() -> Vector2: return Lugar.POS * K
static func poe_lugar(root: Node) -> void:
	Lugar.carrega()
	var n := Lugar.visto
	if n <= 0: return
	var s := root.get_node("ysort").get_node_or_null("lugar") as Sprite2D
	if s == null:
		s = Sprite2D.new(); s.name = "lugar"; s.centered = false; s.offset = Vector2(-32, -60); s.position = lugar_pos()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.get_node("ysort").add_child(s)
		wall(root, Rect2(lugar_pos() + Vector2(-18, -14), Vector2(36, 14)))
	s.texture = Lugar.arte(n)

static func _melhoria(root: Node, id: String, p: Array) -> void:
	var t := _tex("props/bar_%s.png" % id)
	if t == null: return
	var s := Sprite2D.new(); s.texture = t; s.centered = false
	s.name = id if id == "papelao" else "mel_" + id
	var k: float = float(p[2]) * K / t.get_width()
	s.scale = Vector2(k, k); s.offset = Vector2(-t.get_width() / 2.0, -t.get_height())
	s.position = Vector2(p[0] * K, p[1] * K)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if p[3]:
		root.get_node("ysort").add_child(s)
		wall(root, Rect2((p[0] - p[2] / 2.0) * K, (p[1] - 10) * K, p[2] * K, 10 * K))
	else: root.add_child(s); root.move_child(s, root.get_node("ysort").get_index())

# ------------------------------------------------------------------ INTERIORES
static func _room(id: String) -> Dictionary:
	var root := Node2D.new(); root.name = id
	var bg := Sprite2D.new()
	if id == "casa":   # interior muda com o nível da casa: barraco (0-1), obra (2-3), pronta (4-5)
		var nv: int = int(GS.f("casa_nivel", 0))
		bg.texture = _tex("maps/casa_%d.png" % (0 if nv <= 1 else (1 if nv <= 3 else 2)))
	else:
		bg.texture = _tex("maps/%s.png" % id)
	bg.centered = false
	bg.scale = Vector2(K, K)
	root.add_child(bg)
	var ys := Node2D.new(); ys.y_sort_enabled = true; ys.name = "ysort"; root.add_child(ys)
	# paredes a partir da área andável informada pelo PixelLab: (16,48)-(240,240) + porta (112..144)
	var S := func(x0, y0, x1, y1) -> Rect2: return Rect2(x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K)
	wall(root, S.call(0, 0, 256, 44))
	wall(root, S.call(0, 0, 16, 256)); wall(root, S.call(240, 0, 256, 256))
	wall(root, S.call(0, 240, 112, 256)); wall(root, S.call(144, 240, 256, 256))
	wall(root, S.call(100, 262, 156, 272))
	var spots := []
	var spawns := {"porta": Vector2(128 * K, 222 * K)}
	if id == "casa":
		var nv2: int = int(GS.f("casa_nivel", 0))
		if nv2 <= 1:
			wall(root, S.call(20, 40, 146, 92)); wall(root, S.call(206, 38, 240, 70))
			wall(root, S.call(18, 124, 54, 176)); wall(root, S.call(206, 110, 240, 160)); wall(root, S.call(20, 198, 74, 236))
			spots = [
				{"id": "cama", "pos": Vector2(64 * K, 100 * K), "label": "Colchão"},
				{"id": "goteira", "pos": Vector2(222 * K, 80 * K), "label": "Goteira"},
				{"id": "fogao", "pos": Vector2(196 * K, 136 * K), "label": "Fogareiro"},
			]
		elif nv2 <= 3:
			wall(root, S.call(18, 40, 96, 84)); wall(root, S.call(166, 36, 200, 62)); wall(root, S.call(204, 86, 240, 152))
			wall(root, S.call(80, 112, 184, 162)); wall(root, S.call(18, 188, 126, 238))
			spots = [
				{"id": "cama", "pos": Vector2(56 * K, 94 * K), "label": "Cama"},
				{"id": "tv_casa", "pos": Vector2(194 * K, 120 * K), "label": "TV"},
				{"id": "fogao", "pos": Vector2(184 * K, 72 * K), "label": "Fogão"},
			]
		else:
			wall(root, S.call(16, 40, 78, 108)); wall(root, S.call(82, 30, 116, 74)); wall(root, S.call(208, 34, 240, 86))
			wall(root, S.call(16, 116, 58, 190)); wall(root, S.call(16, 206, 58, 236)); wall(root, S.call(158, 116, 226, 186))
			wall(root, S.call(204, 200, 240, 238))
			spots = [
				{"id": "cama", "pos": Vector2(50 * K, 118 * K), "label": "Cama"},
				{"id": "tv_casa", "pos": Vector2(100 * K, 84 * K), "label": "TV"},
				{"id": "fogao", "pos": Vector2(222 * K, 96 * K), "label": "Geladeira"},
			]
	elif id == "bar":
		wall(root, S.call(16, 44, 152, 80))      # balcão (tampo + frente de azulejo)
		wall(root, S.call(188, 50, 240, 94))     # estufa
		wall(root, S.call(16, 82, 50, 126))      # freezer
		wall(root, S.call(54, 150, 122, 192))    # sinuca
		wall(root, S.call(166, 172, 226, 204))   # mesa
		wall(root, S.call(16, 188, 50, 240))     # engradados
		spawns["balcao"] = Vector2(96 * K, 92 * K)
		spots = [
			{"id": "balcao", "pos": Vector2(96 * K, 84 * K), "label": "Balcão"},
			{"id": "freezer", "pos": Vector2(54 * K, 104 * K), "label": "Freezer"},
			{"id": "radio", "pos": Vector2(138 * K, 84 * K), "label": "Rádio"},
			{"id": "sinuca", "pos": Vector2(88 * K, 198 * K), "label": "Sinuca"},
			{"id": "deposito", "pos": Vector2(40 * K, 182 * K), "label": "Engradados"},
			{"id": "caderneta", "pos": Vector2(60 * K, 84 * K), "label": "Caderneta"},
		]
		var rd := prop(root, "radio", Vector2(138 * K, 64 * K), 0.62)
		rd.z_index = 1
		# plaquinha de madeira na parede (antes o texto ficava em cima do quadro)
		var pl := ColorRect.new(); pl.color = Color("3a2418"); pl.size = Vector2(92, 16); pl.position = Vector2(106 * K, 25 * K) - pl.size / 2
		root.add_child(pl)
		var pl2 := ColorRect.new(); pl2.color = Color("6e1f1a"); pl2.size = pl.size - Vector2(4, 4); pl2.position = pl.position + Vector2(2, 2)
		root.add_child(pl2)
		pl.name = "placa_a"; pl2.name = "placa_b"
		sign_label(root, "FIADO SÓ AMANHÃ", Vector2(106 * K, 25 * K), 92, 8, Color("f4e6cb"))
		root.get_child(root.get_child_count() - 1).name = "placa_t"
		var tv := ColorRect.new(); tv.color = Color("1c2a3a"); tv.position = Vector2(150 * K, 18 * K); tv.size = Vector2(30, 20)
		root.add_child(tv)
		var tvs := ColorRect.new(); tvs.color = Color("4a9a5a"); tvs.position = tv.position + Vector2(3, 3); tvs.size = Vector2(24, 14)
		root.add_child(tvs); tvs.name = "tv"; tv.name = "tv_caixa"
		poe_melhorias(root)
		poe_lata(root)
		poe_lugar(root)
		spots.append({"id": "lugar", "pos": lugar_pos() + Vector2(0, -24), "label": "Meu lugar"})
	else:
		wall(root, S.call(94, 40, 152, 74))      # bancada
		wall(root, S.call(212, 52, 240, 100))    # mesa
		wall(root, S.call(196, 76, 214, 98))     # cadeira
		wall(root, S.call(16, 78, 50, 150))      # estante
		wall(root, S.call(16, 176, 82, 240))     # pneus
		wall(root, S.call(150, 158, 186, 188))   # caixa de ferramentas
		spots = [
			{"id": "bancada", "pos": Vector2(122 * K, 82 * K), "label": "Bancada"},
			{"id": "caixa", "pos": Vector2(168 * K, 196 * K), "label": "Caixa vermelha"},
			{"id": "pneus", "pos": Vector2(90 * K, 192 * K), "label": "Pneus"},
			{"id": "mesa", "pos": Vector2(204 * K, 110 * K), "label": "Mesa"},
			{"id": "estante", "pos": Vector2(58 * K, 112 * K), "label": "Estante"},
		]
		sign_label(root, "DEUS DARÁ", Vector2(128 * K, 30 * K), 90, 9, Color("f4e6cb"))
	return {"node": root, "ysort": ys, "bounds": Rect2(0, 0, 256 * K, 256 * K + 30),
		"spawns": spawns, "spots": spots,
		"exits": [{"rect": S.call(112, 248, 144, 262), "to": "rua", "spawn": id, "label": "Rua"}]}
