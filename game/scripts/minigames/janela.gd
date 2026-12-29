extends "res://scripts/minigames/base_mg.gd"
## OLHO NA JANELA (27/12/2026): a Dona Cotinha empresta o binóculo. SEGURE e siga quem está FALANDO pra ouvir o pedaço da fofoca;
## quando alguém olhar pra janela, SOLTE que a cortina fecha. O que não deu pra ouvir direito, a Cotinha entende errado, tipo telefone sem fio.
## Uma novidade por rodada: parados; andando e desconfiados; andando rápido e desconfiados duas vezes.

## [quem conversa, com quem, [o que falaram, o que a Cotinha ENTENDEU] x3]: telefone sem fio (André, 27/12).
## Regra dele: o errado soa parecido e é fofoca de bairro que PODERIA ser verdade, só que mais absurda. Nada de devaneio (NASA, múmia).
## Quem fala nunca é o assunto da fofoca. Qualquer mistura de certo e errado forma uma frase.
const CONVERSAS := [
	["dirceu", "jurema", [["O Tonhão vendeu", "O Tonhão perdeu"], ["três pneus carecas", "três dentes e a cueca"], ["pra pagar o dentista.", "pra mulher do dentista."]]],
	["gumercindo", "zemaria", [["O Firmino perdeu", "O Firmino esqueceu"], ["a chave e a carteira", "a calça e a carteira"], ["na fila da farmácia.", "na casa da Acácia."]]],
	["lourival", "rubao", [["O Naldo gravou", "O Naldo largou"], ["uma música nova", "a mulher e a nora"], ["na garagem do primo.", "pra viajar com o primo."]]],
	["beto", "tico", [["O Nelsinho alugou", "O Nelsinho enrolou"], ["uma bicicleta", "a Dona Elisabete"], ["até sexta-feira.", "atrás da feira."]]],
	["padre", "jurema", [["O Genivaldo parou", "O Genivaldo gostou"], ["de beber cerveja", "de beijar a Teresa"], ["por ordem do doutor.", "na horta do doutor."]]],
	["bira", "dirceu", [["O Expedito filmou", "O Expedito afanou"], ["a obra do canil", "a sobra do pernil"], ["pra passar no jornal.", "pra assar no Natal."]]],
	["jurandir", "firmino", [["O Rubão consertou", "O Rubão trancou"], ["a porta do banheiro", "a porta do barbeiro"], ["com arame e chiclete.", "com a Mara e a Ivete."]]],
	["rosi", "lourival", [["A Nalva comprou", "A Nalva beijou"], ["um fogão de segunda", "um garçom na segunda"], ["na loja do centro.", "na moto do Bento."]]],
	["genivaldo", "dico", [["O Cícero temperou", "O Cícero derrubou"], ["a carne do almoço", "a carne de pescoço"], ["com sal e limão.", "e serviu do chão."]]],
]

const V := {"oi": "Segura esse binóculo, meu filho. É pra ver passarinho. O passarinho tá ali, de boné, falando mal dos outros.", "viu": "Fecha, fecha, fecha! Rega a planta!",
	"pego": "Eu tava só vendo se ia chover! Dentro da sua casa!", "ok": "Ai, que coisa boa! Digo... que coisa horrível!", "inv": "Foi isso mesmo que ele falou, meu filho! Meu ouvido é uma beleza, limpei no Natal.",
	"fim_ok": "Fofoca completa, com começo, meio e vergonha! Vou ligar pra minha irmã.", "fim_ruim": "Se não foi isso que eles falaram, deviam ter falado. Ficou muito melhor."}
const DUR := 4.0               # segundos de cada pedaço
const RAIO := 58.0
const PE := 318.0

var fase := "oi"               # oi | espia | nota | fim
var rod := 0
var ped := 0
var tp := 0.0
var prog := 0.0
var ouviu := []                # rodada -> [bool, bool, bool]
var total := 0
var pegos := 0
var fala_i := 0                # quem fala agora: 0 ou 1
var olha := -1.0               # >=0: alguém desconfiou (0-1 avisa, 1-2 encara)
var _olhadas := 0
var _castigo := 0.0
var lente := Vector2(394, 230)
var aberta := false
var cort := 1.0
var px := [298.0, 430.0]
var _lista := []
var _bgv: Vivo.Fundo
var k := 1.0
var off := Vector2.ZERO
var _ho := 0.0

func _abre() -> void:
	_pega("janela", ["moldura"]); _tex["cot"] = load("res://assets/ui/minigames/janela/cotinha.png")
	_lista = range(CONVERSAS.size()); _lista.shuffle()
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/calcada_bg.png"), "calcada")
	_mede(); _c("oi")

func _c(q: String, fura := true) -> void: _diz("cotinha", V[q], "jn_" + q, fura)
func _mede() -> void:
	k = maxf(size.x / 688.0, size.y / 384.0); off = Vector2((size.x - 688.0 * k) / 2.0, (size.y - 384.0 * k) / 2.0)
func conversa() -> Array: return CONVERSAS[_lista[rod]]
func precisa() -> float: return 1.45 + 0.35 * _hand()
func _x(i: int) -> float: return px[i]
func espiando() -> bool: return aberta and _castigo <= 0.0 and fase == "espia"

func _passo(d: float) -> void:
	_mede(); _castigo = maxf(0.0, _castigo - d); _ho += d
	cort = move_toward(cort, 0.0 if (espiando() or fase == "nota" and false) else 1.0, d * 5.0)
	if autoplay: _robo()
	_cotinha(d)
	match fase:
		"oi":
			if t > 0.8 and (_calado() or aberta): _nova()
		"espia": _espia(d)
		"nota":
			if not _comentou and _calado(): _comenta()
			if t > 1.2 and (_comentou and _calado() and t > _dur_f + 1.8 or autoplay and not Pc.foto()):
				rod += 1
				if rod >= 3: _fecha()
				else: _nova()
		"fim":
			if t > 1.5 and (_calado() or autoplay): _acaba({"win": total >= 6, "score": total, "pegos": pegos, "manchete": manchete(), "torta": " ".join(CONVERSAS[_lista[2]][2].map(func(q): return q[1])), "inteiras": ouviu.filter(func(o): return not (false in o)).size()})

func _nova() -> void:
	if aberta and not _calado(): Sfx.cala(); _voz_ate = 0.0; _bal.clear()      # abriu a cortina no meio da explicação: ela cala e o jogo começa limpo
	fase = "espia"; t = 0.0; ped = 0; _olhadas = 0; ouviu.append([false, false, false]); px = [298.0, 430.0]; _pedaco()
func _pedaco() -> void:
	tp = 0.0; prog = 0.0; fala_i = ped % 2 if rod == 0 else (1 - fala_i if randf() < 0.7 else fala_i)

func _espia(d: float) -> void:
	# quem conversa também anda, da 2ª rodada em diante
	var v: float = [0.0, 30.0, 52.0][rod]
	if v > 0.0 and olha < 0.0:
		px[0] = 296.0 + sin(_t * v / 28.0) * 26.0; px[1] = 422.0 + sin(_t * v / 32.0 + 1.3) * (30.0 if rod == 1 else 42.0)
	if olha >= 0.0:
		olha += d
		if olha >= 1.0 and olha < 2.0 and espiando():
			pegos += 1; prog = -9.0; _castigo = 0.9; olha = 2.0; Input.vibrate_handheld(90)
			Sfx.play("meme_scratch", -4); _estoura("TE VI, COTINHA!", _pt(Vector2(344, 120)), 30, Color("ff5a3c"), 1.3); _c("pego")
		if olha >= 2.0: olha = -1.0
		return
	tp += d
	if _olhadas < rod and tp > 1.0 + 0.6 * float(ped) and ped >= _olhadas and randf() < d * 1.6:
		olha = 0.0; _olhadas += 1; Sfx.play("ooh", -8); _estoura("!", _pt(Vector2(px[fala_i], 190)), 44, UiTheme.YELLOW, 0.9)
		if rod == 1: _c("viu", false)
		return
	if espiando() and prog >= 0.0 and Vector2(lente.x - px[fala_i], (lente.y - 262.0) * 0.6).length() < RAIO:
		var antes := prog; prog = minf(1.0, prog + d / precisa())
		if antes < 1.0 and prog >= 1.0: Sfx.play("combo", -8); _estoura("OUVI!", _pt(Vector2(px[fala_i], 170)), 24, Color("2fb457"), 0.7)
	if tp >= DUR or prog >= 1.0 and tp > 1.2:
		var ok := prog >= 1.0; ouviu[rod][ped] = ok; total += 1 if ok else 0; ped += 1
		if ped >= 3:
			fase = "nota"; t = 0.0; Sfx.play("carta", -4); _le()
		else: _pedaco()

## Ela lê o bilhete em voz alta, do jeito que entendeu (as 8 misturas de cada conversa estão gravadas). O texto está no bilhete, então não repete no balão.
var _dur_f := 2.4
var _comentou := false
var _ja := {}
func _le() -> void:
	_comentou = false; _dur_f = 2.4; var f := frase(rod); var v := Sfx.vox_do_texto("cotinha", f)
	var cam := "res://assets/audio/vox/cotinha/%s.ogg" % v
	if v != "" and ResourceLoader.exists(cam): _dur_f = (load(cam) as AudioStream).get_length()
	if autoplay and not Pc.foto(): _dur_f = 0.1
	elif v != "": Sfx.say("cotinha", v)
	_bal.clear(); _voz_ate = _t + _dur_f + 0.1
func _comenta() -> void:
	_comentou = true; var q := "ok" if false not in ouviu[rod] else "inv"
	if not _ja.has(q): _ja[q] = true; _c(q)      # o comentário só na primeira vez; depois a frase basta

func frase(r: int) -> String:
	if r >= ouviu.size(): return ""
	var L := []
	for i in 3: L.append(CONVERSAS[_lista[r]][2][i][0 if ouviu[r][i] else 1])
	return " ".join(L)

## Manchete do dia: a conversa mais torta que ela entendeu (se ouviu tudo certo, a última).
func manchete() -> String:
	var m := 2; var pior := 0
	for r in ouviu.size():
		if ouviu[r].count(false) > pior: pior = ouviu[r].count(false); m = r
	return frase(m)

func _fecha() -> void:
	fase = "fim"; t = 0.0; _est.clear()
	Sfx.play("vitoria" if total >= 6 else "meme_trombone", -6); _c("fim_ok" if total >= 6 else "fim_ruim")

## O que a Cotinha está fazendo agora. Folha: 8 quadros por linha (parada, falando x2, escutando, susto, assobio, festa).
var _gesto := ""
var _tg := 0.0
var _qc := Vector2i.ZERO
func _cotinha(d: float) -> void:
	var falando: bool = Sfx.voice.playing and not _calado()
	var g := "parada"
	if olha >= 0.0 and olha < 1.0: g = "susto"
	elif olha >= 1.0 or _castigo > 0.0: g = "assobio"
	elif fase == "fim" and total >= 6: g = "festa"
	elif falando: g = "falando"
	elif fase == "espia" and espiando(): g = "escuta"
	if g != _gesto: _gesto = g; _tg = 0.0
	_tg += d
	match g:
		"parada": _qc = Vector2i(int(_tg * 7.0) % 8, 0)
		"falando": var q := int(_tg * 11.0) % 16; _qc = Vector2i(q % 8, 1 + q / 8)
		"escuta": _qc = Vector2i(_vaivem(int(_tg * 9.0), 2, 7), 3)
		"susto": _qc = Vector2i(_vaivem(int(_tg * 12.0), 2, 6), 4)
		"assobio": _qc = Vector2i(int(_tg * 9.0) % 8, 5)
		"festa": _qc = Vector2i(_vaivem(int(_tg * 11.0), 1, 7), 6)
## Entra pelos primeiros quadros e depois vai e volta entre a e b, sem pulo.
func _vaivem(i: int, a: int, b: int) -> int:
	if i <= b: return i
	var m := (i - b) % ((b - a) * 2); return b - m if m <= b - a else a + (m - (b - a))

func _robo() -> void:
	aberta = olha < 0.0; lente = Vector2(px[fala_i], 262)
func _leva(p: Vector2) -> void: lente = ((p - Vector2(0, 34)) - off) / k
func _aperta(_id: int, p: Vector2) -> void:
	aberta = true; _leva(p)
	if fase == "nota" and t > 0.8: t = 99.0; _comentou = true; _voz_ate = 0.0; _bal.clear(); Sfx.cala()
func _arrasta(_id: int, p: Vector2) -> void: _leva(p)
func _solta(_id: int, _p: Vector2) -> void: aberta = not _dedos.is_empty()

# ------------------------------------------------------------ DESENHO
func _pt(p: Vector2) -> Vector2: return off + p * k

func _draw() -> void:
	var W := size.x; var H := size.y
	_bgv.poe(off + Vector2(-52, 8) * k, k)
	Vivo.passaros(self, k, off, _t, 48.0)
	Vivo.passante(self, "uelinton", 300.0, 1.35, k, off, _t, 8.0, 44.0, 40.0, 660.0, Color(0.9, 0.9, 0.94))
	Vivo.fiado(self, 332.0, 170.0, 520.0, 1.0, k, off, _t, 30.0)
	_balf = []
	if fase != "oi" and fase != "fim":
		var c := conversa()
		for i in 2: _pessoa(c[i], px[i], i)
	# binóculo
	if espiando():
		var q := _pt(lente)
		# só o contorno de fora das duas lentes, pra não riscar a cara de quem fala; o resto da rua escurece
		var ab := acos(34.0 / 58.0); var cont := PackedVector2Array()
		for i in 29: cont.append(q + (Vector2(34, 0) + Vector2.from_angle(lerpf(-(PI - ab), PI - ab, i / 28.0)) * 58.0) * k)
		for i in 29: cont.append(q + (Vector2(-34, 0) + Vector2.from_angle(lerpf(ab, TAU - ab, i / 28.0)) * 58.0) * k)
		cont.append(cont[0]); draw_polyline(cont, Color(0.06, 0.05, 0.05, 0.96), 9.0 * k, true)
		for s: float in [-1.0, 1.0]: draw_arc(q + Vector2(34.0 * s, 0) * k, 51.0 * k, PI * 1.15, PI * 1.42, 14, Color(1, 1, 1, 0.55), 2.5 * k, true)
	# cortina e janela
	if cort > 0.01:
		var lw := (lerpf(110.0, 306.0, cort)) * k
		_pano(Rect2(_pt(Vector2(48, 28)), Vector2(lw, 326.0 * k)), 1.0); _pano(Rect2(_pt(Vector2(640, 28)) - Vector2(lw, 0), Vector2(lw, 326.0 * k)), -1.0)
	draw_texture_rect(_tex["moldura"], Rect2(off, Vector2(688, 384) * k), false)
	for i in 3:
		var u := fposmod(_t * 0.4 + i / 3.0, 1.0); _text("z", _pt(Vector2(588 + 22 * u, 318 - 58 * u)), int((10 + 7 * u) * k), Color(1, 1, 1, 1.0 - u))
	if fase == "nota": _bilhete(W, H)
	elif cort < 0.98: _balao_rua()
	# a Cotinha debruçada na janela, do tamanho dela, sempre fazendo alguma coisa (sprite inteiro, 28/12)
	var s := H * 0.78
	draw_texture_rect_region(_tex["cot"], Rect2(-s * 0.03, H - s + 2, s, s), Rect2(_qc.x * 256, _qc.y * 256, 256, 256))
	_fala_em("cotinha", Vector2(s * 0.80, H - s * 0.47), 200.0 if fase == "espia" else 300.0, 1, Color("a03a6a"))
	_por_cima()
	var msg := "SEGURE e bote o binóculo em quem tá FALANDO"
	var cor := UiTheme.CREAM
	if olha >= 0.0: msg = "OLHOU PRA CÁ! SOLTE!"; cor = Color("ff7a5a") if int(_t * 8.0) % 2 == 0 else UiTheme.YELLOW
	elif fase == "nota": msg = "O que a Cotinha entendeu:"; cor = UiTheme.YELLOW
	elif fase == "fim": msg = "Pedaços ouvidos: %d de 9" % total; cor = UiTheme.YELLOW
	elif _castigo > 0.0: msg = "Disfarça..."
	_topo(msg, cor)
	if fase in ["espia", "nota"]:
		for i in 9:
			var r := i / 3; var j := i % 3; var ja: bool = r < rod or r == rod and (j < ped or fase == "nota"); var ok: bool = ja and r < ouviu.size() and ouviu[r][j]
			var c2 := Vector2(18 + i * 15 + r * 8, 46); draw_circle(c2, 6.5, Color("2a130a")); draw_circle(c2, 5.0, Color("2fb457") if ok else (Color("c8442a") if ja else Color(1, 1, 1, 0.35)))

## Cortina de renda: pregas que respiram, bordado repetido e barrado. A rua aparece só de leve por trás.
func _pano(r: Rect2, lado: float) -> void:
	var px2 := 2.0 * k; var n := int(r.size.x / (px2 * 2.0)); var lg := r.size.x / maxf(1.0, n)
	for i in n:
		var u := (i + 0.5) / n; var pr := 0.5 + 0.5 * sin(u * 34.0 + lado * 1.3 + 0.5 * sin(_t * 0.9 + u * 5.0))
		var x := r.position.x + i * lg; draw_rect(Rect2(x, r.position.y, lg + 0.6, r.size.y), Color(lerpf(0.60, 0.95, pr), lerpf(0.57, 0.92, pr), lerpf(0.56, 0.87, pr), 0.95))
	var passo := 22.0 * k; var cor := Color(0.44, 0.40, 0.42, 0.42)
	for j in int(r.size.y / passo):
		for i in int(r.size.x / passo):
			var c := r.position + Vector2((i + (0.5 if j % 2 == 0 else 0.9)) * passo, (j + 0.5) * passo)
			if c.x > r.end.x - 5.0 * k: continue
			for d: Vector2 in [Vector2(0, -2), Vector2(2, 0), Vector2(0, 2), Vector2(-2, 0)]: draw_rect(Rect2(c + d * px2 - Vector2(px2, px2) / 2.0, Vector2(px2, px2)), cor)
	var by := r.end.y - 26.0 * k; draw_rect(Rect2(r.position.x, by, r.size.x, px2), cor); draw_rect(Rect2(r.position.x, by + 6.0 * k, r.size.x, px2), cor)
	for i in int(r.size.x / (12.0 * k)): draw_rect(Rect2(r.position.x + (i * 12.0 + 4.0) * k, by + 12.0 * k, 4.0 * k, 4.0 * k), cor)
	var borda := r.end.x if lado > 0.0 else r.position.x; draw_rect(Rect2(borda - (px2 if lado > 0.0 else 0.0), r.position.y, px2, r.size.y), Color(0.35, 0.31, 0.33, 0.8))

func _pessoa(pid: String, x: float, i: int) -> void:
	var tex := Vivo.tx("res://assets/chars/%s.png" % pid); var esc := 1.75 * k; var fala := fala_i == i and fase == "espia"
	var row := 1 if i == 0 else 3
	if olha >= 0.0 and i == fala_i: row = 0
	var col := (1 + int(_t * 7.0) % 4) if rod > 0 and olha < 0.0 and fase == "espia" else 0
	var bob := absf(sin(_t * 10.0)) * 2.4 if fala and olha < 0.0 else (0.8 + 0.8 * sin(_t * 2.6 + i))
	var p := _pt(Vector2(x, PE)); Vivo.elipse(self, p, 15.0 * esc, 4.0 * esc)
	draw_texture_rect_region(tex, Rect2(p.x - 32.0 * esc, p.y - 63.0 * esc + bob * k, 64.0 * esc, 64.0 * esc - bob * k), Rect2(col * 64, row * 64, 64, 64))
	if fala and olha < 0.0:
		var txt: String = conversa()[2][ped][0]; var n := int(txt.length() * clampf(prog, 0.0, 1.0))
		var s: String = txt.substr(0, n) + ("" if n >= txt.length() else ("..." if int(_t * 3.0) % 2 == 0 else ".."))
		_balf = [i, x, s]; return      # o balão vai por cima da moldura (ver _balao_rua)
	elif olha >= 1.0 and i == fala_i:
		for s2: float in [-1.0, 1.0]:      # olhar de quem percebeu
			var o := p + Vector2(5.0 * s2, -47.0) * esc; draw_circle(o, 4.4 * k, Color(1, 0.95, 0.6, 0.85)); draw_circle(o, 1.8 * k, Color(0.5, 0.05, 0.05))

var _balf := []
func _balao_rua() -> void:
	if _balf.is_empty(): return
	var i: int = _balf[0]; var x: float = _balf[1]; var s: String = _balf[2]
	if cort < 0.5 or prog > 0.0: MgUi.balao(self, _pt(Vector2(x, PE - 112.0)), s, 220.0, 16, 0, 1.0, Color("2f78a8") if i == 0 else Color("c8692a"))
	else: MgUi.balao(self, _pt(Vector2(x, PE - 112.0)), "psiu psiu", 160.0, 16)

func _bilhete(W: float, H: float) -> void:
	var pop := clampf(t / 0.18, 0.0, 1.0); var r := Rect2(W - minf(490.0, W - H * 0.67 - 14.0) - 14.0, H * 0.12, minf(490.0, W - H * 0.67 - 14.0), 146)
	draw_set_transform(r.get_center() * (1.0 - pop), 0, Vector2(pop, pop))
	draw_rect(Rect2(r.position + Vector2(5, 7), r.size), Color(0, 0, 0, 0.4)); draw_rect(r, Color("fff3c4")); draw_rect(r, Color("5a3a1a"), false, 3.0)
	for i in 4: draw_line(r.position + Vector2(14, 40 + i * 32), r.position + Vector2(r.size.x - 14, 40 + i * 32), Color(0.4, 0.6, 0.85, 0.5), 1.5)
	var f := ThemeDB.fallback_font
	for i in 3:
		if t < 0.1 + _dur_f * [0.0, 0.32, 0.62][i] and (not autoplay or Pc.foto()): break
		var ok: bool = ouviu[rod][i]; var s: String = conversa()[2][i][0 if ok else 1]; var y := r.position.y + 35 + i * 32
		draw_string(f, Vector2(r.position.x + 22, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("22334a") if ok else Color("c0281a"))
		# o certo aparece riscado logo depois, pra piada do ouvido torto bater
		if not ok and (autoplay and not Pc.foto() or t > _dur_f + 0.15 + i * 0.3):
			var certo: String = conversa()[2][i][0]; var x0 := r.position.x + 32 + f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x; var fs := MgUi.cabe(certo, r.end.x - x0 - 10.0, 14); var lw := f.get_string_size(certo, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(f, Vector2(x0, y), certo, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.25, 0.3, 0.4, 0.75)); draw_line(Vector2(x0 - 2, y - 5), Vector2(x0 + lw + 2, y - 5), Color(0.75, 0.16, 0.1, 0.8), 1.5)
	draw_set_transform(Vector2.ZERO)
