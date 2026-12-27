extends "res://scripts/minigames/base_mg.gd"
## CHORAR A CARTA (25/12/2026): a carta boa (ou a ruim) está escondida atrás do sete.
## DIREITA: arraste a carta da frente devagarinho pra ver a de trás. ESQUERDA: segure pra TAPAR quando alguém espiar.
## Depois decida: TRUCO ou CORRER. Se o bar viu a sua carta, o Firmino joga sabendo.
## Uma novidade por mão: 1ª só o Firmino; 2ª entra o Nelsinho do outro lado; 3ª os dois.

const F := {"oi": ["Senta aí, meu fio. Chora essa carta devagarim, que a pressa mostra o jogo.", "cc_oi"], "espia": ["Num tô oiando não, sô. É torcicolo.", "cc_espia"],
	"viu": ["Ih, cê tem um trem bão aí, hein? O bar inteiro já sabe.", "cc_viu"], "pressa": ["Calma, sô! Carta num é curativo pra puxar de uma vez.", "cc_pressa"], "ganhou": ["Uai... cê escondeu bem demais da conta. Toma, sô. Dói, mas toma.", "cc_ganhou"],
	"perdeu": ["Ô meu fio, essa cara sua entrega mais que motoboy.", "cc_perdeu"], "correu": ["Correu? Eu tava com um quatro, sô. Um quatro!", "cc_correu"]}
const NEL := ["Ô, Adilson, que cartinha feia, hein, rapá!", "cc_nel"]
const RANKS := ["4", "5", "6", "7", "Q", "J", "K", "A", "2", "3"]
const ABRE_TUDO := 104.0        # quanto a carta da frente anda até mostrar o número inteiro
const PRESSA := 210.0           # pixels por segundo que já chamam atenção

var fase := "oi"               # oi | chora | decide | mostra | fim
var mao := 0
var pontos := 0
var minha := 0                 # índice em RANKS
var naipe := 0
var dele := 0
var puxa := 0.0
var visto := 0.0               # 0 a 1: quanto o bar já sabe
var tapa := false
var espia := {}                # {quem, t, dur}
var _pesp := 2.2
var _dedo := -99
var _dedo_t := -99
var _rects := []
var res := ""                  # texto do resultado da mão
var ganhou_mao := 0
var _falou := {}
var _vel := 0.0
var _at := 0.0
var _limite := 40.0          # passou daqui sem ninguém ter espiado: alguém espia na hora
var _ja := false

func _abre() -> void:
	_pega("chorar", ["mesa", "firmino"]); _tex["nelsinho"] = load("res://assets/ui/minigames/moeda/nelsinho.png")
	_tex["mao"] = load("res://assets/ui/minigames/bancada/%s.png" % ("mao" if GS.current == "adilson" else "mao2"))
	_bgv = Vivo.fundo(self, _tex["mesa"], "mesa_firmino"); _tex["ff"] = load("res://assets/ui/minigames/truco/firmino_fala.png"); _gente = BarFundo.sorteia(["firmino", "nelsinho", GS.current], 5)
	_da(); _diz("firmino", F["oi"][0], F["oi"][1])

func _da() -> void:
	minha = [randi_range(6, 9), randi_range(0, 3), randi_range(0, 9)][(mao + randi() % 2) % 3]; naipe = randi() % 4
	if RANKS[minha] == "7": minha -= 1      # a carta da frente já é um 7
	dele = randi_range(1, 8); _limite = ABRE_TUDO * randf_range(0.25, 0.5); puxa = 0.0; visto = 0.0; espia = {}; _pesp = 2.4; _falou = {}; res = ""; _ja = false

func bom() -> bool: return minha >= 6
func aberta() -> bool: return puxa >= ABRE_TUDO * 0.94

func _passo(d: float) -> void:
	_vel = maxf(0.0, _vel - d * 500.0)
	match fase:
		"oi":
			if (t > 0.6 and _calado()) or puxa > 4.0: fase = "chora"; t = 0.0
		"chora":
			_espiadas(d)
			if autoplay: _auto(d)
			if aberta() and espia.is_empty(): fase = "decide"; t = 0.0; tapa = false; Sfx.play("carta", -4)
		"decide":
			if autoplay and t > 0.3: _decide(bom() or randf() < 0.3)
		"mostra":
			if t > 2.0 and _calado():
				mao += 1
				if mao >= 3: fase = "fim"; t = 0.0; Sfx.play("vitoria" if pontos > 0 else "fracasso", -6); _estoura("PLACAR: %+d" % pontos, Vector2(size.x / 2, 90), 36, Color("2fb457") if pontos > 0 else Color("ff9a1f"), 1.6)
				else: _da(); fase = "chora"; t = 0.0; Sfx.play("embaralhar", -8); _estoura(["", "O NELSINHO CHEGOU PERTO!", "AGORA SÃO OS DOIS!"][mao], Vector2(size.x / 2, 80), 24, Color("ff9a1f"), 1.6)
		"fim":
			if t > 1.6: _acaba({"win": pontos > 0, "score": maxi(pontos, 0), "pontos": pontos})

func _espiadas(d: float) -> void:
	if espia.is_empty():
		_pesp -= d
		if _pesp <= 0.0 or (not _ja and puxa > _limite):
			_ja = true
			var q: String = "firmino" if mao == 0 else ("nelsinho" if mao == 1 else ["firmino", "nelsinho"][randi() % 2])
			espia = {"quem": q, "t": 0.0, "dur": randf_range(1.5, 2.2)}; Sfx.play("meme_grilo", -12)
		return
	espia["t"] = float(espia["t"]) + d; var k: float = float(espia["t"])
	if k > 0.65 and k < 0.65 + float(espia["dur"]):      # 0,65 s de aviso antes do olho chegar na carta
		if not tapa and puxa > 12.0:
			visto = minf(1.0, visto + d * (0.55 + 0.1 * _hand()) * (0.4 + puxa / ABRE_TUDO))
			if not _falou.has("viu") and visto > 0.4:
				_falou["viu"] = true; var f: Array = F["viu"] if espia["quem"] == "firmino" and bom() else (NEL if espia["quem"] == "nelsinho" else F["espia"])
				if espia["quem"] == "nelsinho" and (bom() or GS.current != "adilson"): _estoura("VIXE... EU VI!", Vector2(size.x * 0.76, size.y * 0.36), 24, Color("ff9a1f"), 1.2)
				else: _diz(String(espia["quem"]), f[0], f[1])
		elif tapa and not _falou.has("esp") and espia["quem"] == "firmino": _falou["esp"] = true; _diz("firmino", F["espia"][0], F["espia"][1], false)
	elif k > 1.1 + float(espia["dur"]): espia = {}; _pesp = randf_range(1.3, 2.6)

func _auto(d: float) -> void:
	tapa = not espia.is_empty() and randf() < 0.95; _at += d
	if not tapa: puxa = minf(ABRE_TUDO, puxa + d * 70.0)

func _decide(truco: bool) -> void:
	fase = "mostra"; t = 0.0; Sfx.play("soco_mesa" if truco else "carta", -3)
	var sabe := visto >= 0.5
	if not truco: dele = 0; pontos -= 1; ganhou_mao = -1; res = "CORREU: -1"; _diz("firmino", F["correu"][0], F["correu"][1])
	elif sabe:
		if bom(): dele = mini(dele, minha - 1); pontos += 1; ganhou_mao = 1; res = "ELE JÁ SABIA E CORREU: +1"; _diz("firmino", F["viu"][0], F["viu"][1])
		else: dele = maxi(dele, minha + 1); pontos -= 3; ganhou_mao = -1; res = "ELE VIU A SUA CARTA: -3"; _diz("firmino", F["perdeu"][0], F["perdeu"][1])
	else:
		if bom(): dele = mini(dele, minha - 1); pontos += 3; ganhou_mao = 1; res = "ELE PAGOU PRA VER: +3"; _diz("firmino", F["ganhou"][0], F["ganhou"][1])
		elif randf() < 0.6: pontos += 1; ganhou_mao = 1; res = "BLEFE! ELE CORREU: +1"; _diz("firmino", F["ganhou"][0], F["ganhou"][1])
		else: dele = maxi(dele, minha + 1); pontos -= 3; ganhou_mao = -1; res = "PAGOU O SEU BLEFE: -3"; _diz("firmino", F["perdeu"][0], F["perdeu"][1])
	if truco: _estoura("TRUCO!", Vector2(size.x * 0.18, size.y * 0.44), 38, Color("ff5a3c"), 1.2)
	Sfx.play("premio" if ganhou_mao > 0 else "meme_trombone", -9)

func _aperta(id: int, p: Vector2) -> void:
	if fase == "decide":
		if t < 0.35: return
		for i in _rects.size():
			if (_rects[i] as Rect2).grow(5).has_point(p): _decide(i == 0); return
		return
	if not fase in ["oi", "chora"]: return
	if p.x < size.x * 0.34: _dedo_t = id; tapa = true; Sfx.play("carta", -14)
	elif _dedo == -99: _dedo = id
func _arrasta(id: int, p: Vector2) -> void:
	if id != _dedo or tapa or not fase in ["oi", "chora"]: return
	var dx: float = (_dedos[id] as Vector2).x - p.x + ((p.y - (_dedos[id] as Vector2).y) * 0.6)      # pra esquerda e pra baixo descobre
	puxa = clampf(puxa + dx * 0.55, 0.0, ABRE_TUDO); _vel = lerpf(_vel, absf(dx) / maxf(get_process_delta_time(), 0.008), 0.35)
	if _vel > PRESSA * 3.0 and dx > 0.0:      # puxou de uma vez: o bar inteiro ouviu
		_vel = 0.0; visto = minf(1.0, visto + 0.3); Sfx.play("meme_scratch", -6); Input.vibrate_handheld(50); _estoura("DEVAGAR!", Vector2(size.x * 0.62, size.y * 0.36), 26, Color("ff5a3c"), 0.9)
		if not _falou.has("pressa"): _falou["pressa"] = true; _diz("firmino", F["pressa"][0], F["pressa"][1])
func _solta(id: int, _p: Vector2) -> void:
	if id == _dedo: _dedo = -99
	if id == _dedo_t: _dedo_t = -99; tapa = false
func _tecla(k: int, on: bool) -> void:
	if k in [KEY_A, KEY_SPACE]: tapa = on
	elif k == KEY_D and on and not tapa: puxa = minf(ABRE_TUDO, puxa + 5.0)

# ------------------------------------------------------------ DESENHO
var _bgv: Vivo.Fundo
var _gente: Array = []
func _draw() -> void:
	var W := size.x; var H := size.y; var k := maxf(W / 688.0, H / 384.0)
	var bo := Vector2((W - 688 * k) / 2.0, H - 384 * k); _bgv.poe(bo, k)
	Vivo.rua_da_porta(self, k, bo, _t, [Rect2(245, 135, 100, 88)])
	for i in _gente.size(): Vivo.gente(self, _gente[i], [Vector2(150, 262), Vector2(560, 262), Vector2(216, 244), Vector2(500, 244), Vector2(60, 286)][i], [0.95, 0.95, 0.78, 0.78, 1.1][i], k, bo, _t, i, 44.0, Color(0.82, 0.76, 0.76), "festa" if fase in ["mostra", "fim"] and ganhou_mao > 0 else "")
	Vivo.fumaca(self, bo + Vector2(506, 338) * k, k, _t); Vivo.mosca(self, k, bo, Vector2(230, 300), _t, 40.0)
	# Firmino do outro lado; quando espia, estica o pescoço por cima da mesa
	var ef := 0.0; var en := 0.0
	if not espia.is_empty():
		var kk: float = float(espia["t"]); var v := smoothstep(0.0, 0.6, kk) * (1.0 - smoothstep(0.75 + float(espia["dur"]), 1.1 + float(espia["dur"]), kk))
		if espia["quem"] == "firmino": ef = v
		else: en = v
	var q := 2 if ef > 0.3 else (5 if fase in ["mostra", "fim"] and ganhou_mao < 0 else (3 if fase == "mostra" else (4 if ef > 0.02 else 0)))
	var fy := H * 0.60; var fs := 214.0 * (1.0 + 0.16 * ef); draw_set_transform(Vector2(W * 0.5 + 70 * ef, fy + 14.0 * ef), 0.10 * ef, Vector2.ONE)
	var resp := 2.0 * sin(_t * 2.0)      # respira
	if not _calado() and _bal.has("firmino"): _quadro("ff", 1 + int(_t * 10.0) % 8, 256, Rect2(-fs / 2, -fs - resp, fs, fs + resp))
	else: _quadro("firmino", q if q != 0 else [0, 0, 0, 1, 0, 0, 3, 0, 2, 2][int(_t * 1.6) % 10], 256, Rect2(-fs / 2, -fs - resp, fs, fs + resp))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(_tex["mesa"], Rect2(W * 0.5 - 130 * k, fy - 2, 260 * k, 30), Rect2(344 - 130, 384 - (H - fy + 2) / k, 260, 30 / k))      # a beira da mesa por cima dele
	if en > 0.0:
		var ns := 230.0; draw_set_transform(Vector2(W + 90 - 200 * en, H * 0.86), -0.16 * en, Vector2.ONE)
		draw_texture_rect_region(_tex["nelsinho"], Rect2(-ns / 2, -ns, ns, ns), Rect2((7 if tapa else 5) * 224, 0, 224, 224)); draw_set_transform(Vector2.ZERO)
	# olhar: um facho que chega na carta
	var olho := maxf(ef, en); var cc := Vector2(W * 0.60, H * 0.98)
	if olho > 0.5 and not tapa:
		var o := Vector2(W * 0.5 + 80, fy - 118) if ef > en else Vector2(W - 120, H * 0.86 - 150)
		draw_colored_polygon(PackedVector2Array([o, cc + Vector2(-60, -150), cc + Vector2(80, -120)]), Color(1, 0.25, 0.15, 0.20 + 0.08 * sin(_t * 14.0)))
	_cartas(cc)
	_fala_em("firmino", Vector2(W * 0.5 + 84 + 60 * ef, fy - 92), 216.0, 1, Color("a8322a")); _fala_em("nelsinho", Vector2(W - 150, H * 0.40), 220.0, 0, Color("a8322a")); _por_cima()
	# HUD
	var msg := {"oi": "A carta de verdade tá escondida atrás do 7", "chora": "PUXE o 7 pro lado, DEVAGAR", "decide": "E agora? O bar tá olhando pra sua cara", "mostra": res, "fim": "Acabou!"}[fase] as String
	if fase == "chora" and not espia.is_empty(): msg = "SEGURE A MÃO ESQUERDA: TAPA!" if not tapa else "Isso, disfarça..."
	_topo(msg, UiTheme.RED if (fase == "chora" and olho > 0.3 and not tapa) else (UiTheme.GREEN if tapa or (fase == "mostra" and ganhou_mao > 0) else UiTheme.YELLOW))
	_text("O BAR SABE", Vector2(66, 54), 14, UiTheme.CREAM); _barra(Rect2(118, 44, W * 0.2, 11), visto, UiTheme.RED if visto >= 0.5 else UiTheme.YELLOW); draw_rect(Rect2(118 + W * 0.1, 40, 3, 19), Color.WHITE)
	_text("Mão %d de 3   Pontos: %+d" % [mini(mao + 1, 3), pontos], Vector2(W - 120, 54), 15, UiTheme.YELLOW)
	_rects.clear()
	if fase == "decide":
		for i in 2:
			var r := Rect2(18 + i * 158.0, H - 78, 148, 62); _rects.append(r); UiTheme.desenha_botao(self, r, ["TRUCO!", "CORRER"][i], UiTheme.B_CREME, 21)
	elif fase in ["oi", "chora"]:
		var bate := olho > 0.05 and not tapa
		_polegar(Vector2(62, H - 58), 46 + (4.0 * sin(_t * 14.0) if bate else 0.0), Color("c03028") if bate else Color("2f78a8"), "TAPAR", tapa)

func _carta(c: Vector2, rot: float, rk: String, np: int, verso := false) -> void:
	var s := Vector2(124, 178); draw_set_transform(c, rot, Vector2.ONE)
	var st := StyleBoxFlat.new(); st.bg_color = Color("f8f0de") if not verso else Color("a8322a"); st.border_color = Color("3a2012"); st.set_border_width_all(3); st.set_corner_radius_all(11); st.shadow_color = Color(0, 0, 0, 0.4); st.shadow_size = 5; st.shadow_offset = Vector2(2, 4)
	draw_style_box(st, Rect2(-s / 2.0, s))
	if verso:
		for i in 5: for j in 7: draw_rect(Rect2(-46 + i * 20, -72 + j * 21, 11, 11), Color("e8c060"))
		draw_set_transform(Vector2.ZERO); return
	var col := Color("c0302a") if np in [0, 2] else Color("241a16")
	for sg in [-1.0, 1.0]:
		var x: float = sg * 45.0; var fs := 34; var w := _font.get_string_size(rk, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(x - w / 2.0 - (4 if sg > 0 else -4), -52), rk, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col); _naipe(np, Vector2(x, -28), 11, col)
	_naipe(np, Vector2(0, 26), 34, col); draw_set_transform(Vector2.ZERO)

func _naipe(n: int, c: Vector2, k: float, col: Color) -> void:
	match n:
		0: draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k * 0.75, 0), c + Vector2(0, k), c + Vector2(-k * 0.75, 0)]), col)
		2, 1:
			var s := 1.0 if n == 2 else -1.0      # espada é o coração de ponta-cabeça com cabo
			draw_circle(c + Vector2(-k * 0.45, -k * 0.25 * s), k * 0.5, col); draw_circle(c + Vector2(k * 0.45, -k * 0.25 * s), k * 0.5, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.92, -k * 0.08 * s), c + Vector2(k * 0.92, -k * 0.08 * s), c + Vector2(0, k * s)]), col)
			if n == 1: draw_rect(Rect2(c + Vector2(-k * 0.13, k * 0.2), Vector2(k * 0.26, k * 0.8)), col)
		3:
			for v in [Vector2(-0.48, 0.1), Vector2(0.48, 0.1), Vector2(0, -0.5)]: draw_circle(c + v * k, k * 0.42, col)
			draw_rect(Rect2(c + Vector2(-k * 0.13, 0), Vector2(k * 0.26, k)), col)

func _cartas(c: Vector2) -> void:
	var base := c + Vector2(0, -78); var tre := Vector2(0, 1.2 * sin(_t * 9.0)) if fase == "chora" else Vector2.ZERO
	if fase in ["mostra", "fim"]:
		_carta(base + Vector2(40, -10), 0.05, RANKS[minha], naipe); _carta(Vector2(size.x * 0.5 - 118, size.y * 0.66), -0.12, RANKS[dele], (naipe + 1) % 4)
		return
	_carta(base + Vector2(26, -6) + tre, 0.06, RANKS[minha], naipe)
	_carta(base + Vector2(20 - puxa * 0.92, puxa * 0.10) + tre, 0.05 - puxa * 0.0022, "7", (naipe + 2) % 4)
	draw_texture_rect(_tex["mao"], Rect2(base + Vector2(-96 - puxa * 0.5, 30), Vector2(150, 150)), false)
	if tapa: draw_texture_rect(_tex["mao"], Rect2(base + Vector2(-30, -104), Vector2(206, 206)), false)
