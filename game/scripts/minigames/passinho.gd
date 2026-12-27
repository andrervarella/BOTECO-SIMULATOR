extends "res://scripts/minigames/base_mg.gd"
## PASSINHO DO RUBÃO (27/12/2026): ele mostra a sequência, você repete DE CABEÇA. Cada passo é um gesto de verdade.
## Começa com dois passos fáceis; cada rodada aumenta a sequência e ensina um gesto novo. Três erros e acabou.

const PASSO := [["LIMPA O VIDRO!", "ESFREGUE pros lados"], ["PUXA A CUECA!", "DESLIZE pra cima"], ["PISA NA BARATA!", "TOQUE"], ["SEGURA O ÔNIBUS!", "SEGURE parado"], ["CATOU A MOEDA!", "DESLIZE pra baixo"]]
const VOZ := ["Limpa o vidro!", "Puxa a cueca!", "Pisa na barata!", "Segura o ônibus!", "Catou a moeda!"]
const SABE := [[2, 1], [2, 1, 0], [2, 1, 0, 3], [2, 1, 0, 3, 4], [2, 1, 0, 3, 4]]
const TAM := [2, 3, 4, 5, 6]
const RODADAS := 5
const COR := [Color("2fa8ff"), Color("ff3d9a"), Color("ffd23d"), Color("8c5cff"), Color("2fb457")]

var me := "adilson"
var fase := "oi"               # oi | mostra | vez | certo | errou | fim
var rod := 0
var seq := []
var i := 0
var vidas := 3
var pose := [0, 0]             # rubão, você
var pt := [9.0, 9.0]           # tempo desde o último passo de cada um
var ult := [-1, -1]
var _ini := Vector2.ZERO
var _tini := 0.0
var _feito := true
var _vira := 0
var _dx := 0.0
var _ux := 0.0
var _ocioso := 0.0
var _tk := -1.0
var _tl := 0
var _bgv: Vivo.Fundo
var k := 1.0
var off := Vector2.ZERO

var direto := false            # veio da rua, o Rubão já falou "olha e aprende"
func _init(quem := "", ja := false) -> void: direto = ja; me = quem if quem in ["adilson", "tonhao", "osvaldo"] else (GS.current if GS.current in ["adilson", "tonhao", "osvaldo"] else "adilson")
func _abre() -> void:
	_tex["rub"] = load("res://assets/ui/minigames/danca/rubao.png"); _tex["me"] = load("res://assets/ui/minigames/danca/%s.png" % me); _tex["ic"] = load("res://assets/ui/minigames/passinho/icones.png")
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/rubao_rua_bg.png"), "rubao_rua"); _mede()
	if not autoplay: Sfx.music(preload("res://scripts/semana/rubao.gd").musica_do_dia())
	if not direto: _diz("rubao", "Quer aprender o passinho? Então olha e aprende. Tchau brigadu.", "aprende")
func _mede() -> void:
	k = maxf(size.x / 688.0, size.y / 384.0); off = Vector2((size.x - 688.0 * k) / 2.0, size.y - 384.0 * k)
func ritmo() -> float: return maxf(0.85, 1.25 - 0.07 * rod + 0.0 * _hand())

func _passo(d: float) -> void:
	_mede(); pt[0] += d; pt[1] += d
	match fase:
		"oi":
			if t > 1.0 and _calado(): _nova()
		"mostra":
			if t >= ritmo() * (i + 1) - ritmo() * 0.7 and i < seq.size():
				_danca(0, seq[i]); _diz("rubao", VOZ[seq[i]], "ps_m%d" % seq[i]); i += 1
			if i >= seq.size() and t > ritmo() * seq.size() + 0.35: fase = "vez"; t = 0.0; i = 0; _ocioso = 0.0; _herda(); Sfx.play("combo", -10); _estoura("SUA VEZ!", _pt(Vector2(344, 96)), 32, UiTheme.YELLOW, 0.9)
		"vez":
			_ocioso += d
			if not _feito and _dedos.size() > 0 and _t - _tini > 0.5 and _dx < 16.0 and 3 in SABE[rod]: _feito = true; _fez(3)      # antes de aprender, segurar vale como toque
			if _tk >= 0.0 and _t - _tk > 0.5 and 3 in SABE[rod]: _tk = -2.0; _fez(3)
			if autoplay and _ocioso > 0.3: _fez(seq[i])
			if _ocioso > 9.0: _erra()
		"certo":
			if t > 1.1:
				rod += 1
				if rod >= RODADAS: _fecha()
				else: _nova()
		"errou":
			if t > 1.0 and _calado():
				if vidas <= 0: _fecha()
				else: fase = "mostra"; t = 0.0; i = 0
		"fim":
			if t > 1.6 and (_calado() or autoplay): _acaba({"win": rod >= 3, "score": rod, "vidas": vidas})

func _nova() -> void:
	seq = []
	for j in TAM[rod]:
		var L: Array = SABE[rod].duplicate()
		if j > 1 and seq[j - 1] == seq[j - 2]: L.erase(seq[j - 1])
		seq.append(L[randi() % L.size()])
	if rod > 0 and rod < 4 and SABE[rod].size() > SABE[rod - 1].size() and not SABE[rod][-1] in seq: seq[randi() % seq.size()] = SABE[rod][-1]      # o gesto novo sempre aparece
	fase = "mostra"; t = 0.0; i = 0
	if rod == 4: t = -3.2; _diz("rubao", "Agora é a sequência proibida, piá. Tchau brigadu.", "ps_dupla")

func _danca(q: int, m: int) -> void: ult[q] = m; pt[q] = 0.0; pose[q] = (pose[q] + 1) % 8
func _fez(m: int) -> void:
	if fase != "vez": return
	_ocioso = 0.0; _danca(1, m); Input.vibrate_handheld(25)
	if m == seq[i]:
		i += 1; Sfx.play("combo", -9); _estoura(PASSO[m][0], _pt(Vector2(450, 120)), 22, COR[m], 0.6)
		if i >= seq.size(): fase = "certo"; t = 0.0; Sfx.play("torcida_gol", -12); _estoura(["BOA!", "OLHA ELE!", "QUE ISSO!", "TÁ POSSUÍDO!", "MESTRE!"][rod], _pt(Vector2(344, 96)), 36, Color("2fb457"), 1.0)
	else: _erra()
func _erra() -> void:
	vidas -= 1; fase = "errou"; t = 0.0; Sfx.play("meme_scratch", -4); Input.vibrate_handheld(110); _est.clear()
	_estoura("ERA %s" % PASSO[seq[i]][0], _pt(Vector2(344, 110)), 24, Color("ff5a3c"), 1.6)
	_diz("rubao", "Errou o passo, piá. Tá fraco. Tchau brigadu.", "errou")
func _fecha() -> void:
	fase = "fim"; t = 0.0; Sfx.play("vitoria" if rod >= 3 else "meme_trombone", -6)
	_diz("rubao", "Aí sim, agora é nóis. Tchau brigadu." if rod >= 3 else "Tchau brigadu.", "aisim" if rod >= 3 else "tchau")

# ------------------------------------------------------------ GESTOS
var _antes := false            # dedo já estava na tela quando chegou a vez: só vale se deslizar
func _herda() -> void:
	_feito = true; _tk = -1.0
	if _dedos.size() == 1: _aperta(0, _dedos.values()[0]); _antes = true; _tini = _t + 99.0
func _aperta(_id: int, p: Vector2) -> void:
	_antes = false
	if fase != "vez" or _dedos.size() > 1: return
	_ini = p; _tini = _t; _feito = false; _vira = 0; _dx = 0.0; _ux = 0.0
func _arrasta(id: int, p: Vector2) -> void:
	if _feito: return
	var m: Vector2 = p - (_dedos[id] as Vector2); _dx = maxf(_dx, p.distance_to(_ini))
	if absf(m.x) > 2.0 and absf(m.x) > absf(m.y):
		if _ux != 0.0 and signf(m.x) != signf(_ux) and absf(p.x - _ini.x) + _dx > 34.0: _vira += 1
		_ux = m.x
	var v := p - _ini
	if _vira >= 2 and _dx > 26.0: _feito = true; _fez(0)
	elif _vira == 0 and absf(v.y) > 44.0 and absf(v.y) > absf(v.x) * 1.4: _feito = true; _fez(1 if v.y < 0.0 else 4)
func _solta(_id: int, p: Vector2) -> void:
	if _feito: return
	_feito = true; var v := p - _ini
	if _sem_foco or _antes and _dx < 16.0: return
	if _dx < 16.0: _fez(2)
	elif _vira == 0 and absf(v.y) > 20.0 and absf(v.y) > absf(v.x): _fez(1 if v.y < 0.0 else 4)      # deslize curto também vale
	else: _estoura("vai e volta!", _pt(Vector2(450, 150)), 18, Color("d8c8a8"), 0.7)
func _tecla(c: int, on: bool) -> void:
	if fase != "vez": return
	if c in [KEY_SPACE, KEY_E]:
		if on: _tk = _t
		else:
			if _tk >= 0.0: _fez(2)
			_tk = -1.0
	elif on and c in [KEY_UP, KEY_W]: _fez(1)
	elif on and c in [KEY_DOWN, KEY_S]: _fez(4)
	elif on and c in [KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D]:
		if _tl != 0 and _tl != c: _tl = 0; _fez(0)
		else: _tl = c

# ------------------------------------------------------------ DESENHO
func _pt(p: Vector2) -> Vector2: return off + p * k

func _draw() -> void:
	var W := size.x; var H := size.y; _bgv.poe(off, k); Vivo.passaros(self, k, off, _t, 40.0); Vivo.notas(self, _pt(Vector2(630, 250)), k, _t)
	var an := "festa" if fase == "certo" or fase == "fim" and rod >= 3 else ("susto" if fase == "errou" else "")
	var L := ["cicero", "nalva", "dirceu", "zemaria", "rosi", "jurandir"]
	for j in L.size(): Vivo.gente(self, L[j], Vector2([150, 196, 244, 436, 486, 534][j], 258), 1.0, k, off, _t, j, 64.0, Color(0.94, 0.92, 0.95), an)
	_dancarino(0, Vector2(258, 356)); _dancarino(1, Vector2(436, 356))
	_fala_em("rubao", _pt(Vector2(258, 238)), 230.0, 0, Color("8c5cff"))
	# o passo da vez, bem grande, no meio
	if fase == "mostra" and i > 0 and t > 0.0: _cartao(seq[i - 1], Vector2(W * 0.5, maxf(112.0, _pt(Vector2(344, 104)).y)), clampf(pt[0] / 0.12, 0.0, 1.0), rod < 3 or not seq[i - 1] in SABE[maxi(0, rod - 1)])
	_por_cima()
	var msg: String = {"oi": "Olhe o Rubão, GUARDE a ordem e REPITA", "mostra": "OLHE E GUARDE: %d passos" % seq.size(), "vez": "SUA VEZ! Passo %d de %d" % [mini(i + 1, seq.size()), seq.size()], "certo": "Isso!", "errou": "De novo, olha direito", "fim": "Rodadas: %d de %d" % [rod, RODADAS]}[fase]
	_topo(msg, UiTheme.YELLOW if fase == "vez" else UiTheme.CREAM)
	for j in 3: _tampa(Vector2(20 + j * 24, 48), j < vidas)
	if fase in ["vez", "mostra", "certo"]:
		for j in seq.size():
			var c := Vector2(W / 2.0 + (j - (seq.size() - 1) / 2.0) * 26.0, 48); var on := j < i
			draw_circle(c, 9.0, Color("2a130a")); draw_circle(c, 7.0, COR[seq[j]] if on else Color(1, 1, 1, 0.3))
	if fase == "vez" and rod < 2:      # cola com os gestos só no começo
		var S: Array = SABE[rod]
		for j in S.size():
			var x := W / 2.0 + (j - (S.size() - 1) / 2.0) * 190.0; MgUi.faixa(self, H - 30, 0, 0); _text("%s = %s" % [PASSO[S[j]][0].trim_suffix("!"), Pc.t(PASSO[S[j]][1])], Vector2(x, H - 10), 13, COR[S[j]].lightened(0.35))

func _tampa(c: Vector2, on: bool) -> void:
	draw_circle(c, 10, Color("2a130a")); draw_circle(c, 8, Color("e0452f") if on else Color(0.3, 0.27, 0.25)); draw_arc(c, 5, PI, PI * 1.6, 8, Color(1, 1, 1, 0.6), 2.0, true)

func _cartao(m: int, c: Vector2, pop: float, dica: bool) -> void:
	var w := 250.0; var h := 78.0 if dica else 62.0; var r := Rect2(-w / 2, -h / 2, w, h); var e := pop * (1.0 + 0.2 * sin(pop * PI))
	draw_set_transform(c, 0.03 * sin(_t * 9.0), Vector2(e, e)); draw_rect(r.grow(5), Color("2a130a")); draw_rect(r, COR[m].darkened(0.35)); draw_rect(r, UiTheme.CREAM, false, 2.0)
	draw_texture_rect_region(_tex["ic"], Rect2(r.position + Vector2(6, h / 2 - 28), Vector2(56, 56)), Rect2(m * 64, 0, 64, 64))
	_text(PASSO[m][0], Vector2(30, 6 if not dica else -2), MgUi.cabe(PASSO[m][0], 170, 21), Color.WHITE)
	if dica: _text(PASSO[m][1], Vector2(30, 24), 14, UiTheme.YELLOW)
	draw_set_transform(Vector2.ZERO)

## O corpo faz o gesto: esfrega, puxa, pisa, segura, abaixa.
func _dancarino(q: int, p: Vector2) -> void:
	var tx: Texture2D = _tex["rub" if q == 0 else "me"]; var n := int(tx.get_width() / 128.0); var u: float = pt[q]; var m: int = ult[q]
	var s := 1.08 * k; var o := Vector2.ZERO; var e := Vector2.ONE; var rot := 0.0; var fr: int = int(_t * 3.0) % 2 if u > 0.8 else pose[q] % n; var viv := u < 0.8
	if viv:
		match m:
			0: o.x = sin(u * 26.0) * 15.0; rot = 0.10 * sin(u * 26.0)
			1: o.y = -34.0 * sin(clampf(u / 0.45, 0, 1) * PI); e = Vector2(0.92, 1.10)
			2: var a := fposmod(u, 0.4) / 0.4; o.y = -12.0 * sin(a * PI); e = Vector2(1.06, 0.94) if a > 0.8 else Vector2.ONE
			3: rot = -0.16; o.x = 6.0 * sin(u * 40.0)
			4: e = Vector2(1.10, 1.0 - 0.34 * sin(clampf(u / 0.7, 0, 1) * PI))
	else: o.y = -absf(sin(_t * 5.0 + q)) * 3.0
	if q == 1 and fase == "errou": rot = 0.2 * sin(_t * 18.0) * maxf(0.0, 1.0 - t)
	var c := _pt(p); Vivo.elipse(self, c, 34.0 * k, 8.0 * k)
	draw_set_transform(c + o * k, rot, e); draw_texture_rect_region(tx, Rect2(-64 * s, -126 * s, 128 * s, 128 * s), Rect2(fr * 128, 0, 128, 128)); draw_set_transform(Vector2.ZERO)
	if viv: # rastro do gesto
		var cor := Color(COR[m], 1.0 - u / 0.8); var h := c + Vector2(0, -70.0 * k)
		match m:
			0: for z in 3: draw_line(h + Vector2(-46, z * 12 - 12) * k, h + Vector2(46, z * 12 - 12) * k, cor, 3.0 * k, true)
			1: draw_line(h + Vector2(50, 40) * k, h + Vector2(50, -40) * k, cor, 5.0 * k, true)
			2: draw_arc(c, (18.0 + 60.0 * u) * k, PI, TAU, 20, cor, 4.0 * k, true)
			3: draw_arc(h + Vector2(0, -52) * k, 16.0 * k, 0, TAU * clampf(u / 0.5, 0, 1), 24, cor, 5.0 * k, true)
			4: draw_line(h + Vector2(50, -40) * k, h + Vector2(50, 50) * k, cor, 5.0 * k, true)
