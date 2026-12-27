extends "res://scripts/minigames/base_mg.gd"
## BAILE (refeito em 27/12/2026, pedido do André): salão vivo, dançarino de verdade e passo com desenho caprichado.
## Quatro passos, que entram um de cada vez: SAPATO (toque), VINIL (segure até o fim), GIRO (deslize o dedo) e PALMA (os dois polegares juntos).
## O passo desce no facho de luz e chega no tablado no tempo da música. Errar não tira ninguém da pista: só da moral.

var BPM := 121.75
var OFFSET := 0.255           # primeira batida da faixa (s)
var MUSIC := "flashback2"
var estilo := "flashback"
var TITULO := "BAILE FLASHBACK"
var MODO := "MODO FLASHBACK"
const ESTILOS := {"forro": [133.25, 0.145, "forro", "FORRÓ DO BIRA", "MODO XOTE"], "pagode": [96.75, 0.511, "pagode", "PAGODE DO BIRA", "MODO PAGODEIRO"],
	"campeonato": [121.75, 0.255, "flashback2", "CAMPEONATO DE DANÇA DO BIRA", "MODO FLASHBACK"],
	"vaneirao": [75.5, 0.23, "vaneirao", "VANEIRÃO DAS TIAS", "MODO BAGUAL"],
	"rubao80": [120.0, 0.03, "rubao80", "PASSINHO DO RUBÃO", "MODO ITALO DISCO"],
	"rubao90": [136.3, 0.03, "rubao90", "PASSINHO DO RUBÃO", "MODO EURODANCE"],
	"rubao2000": [121.4, 0.03, "rubao2000", "PASSINHO DO RUBÃO", "MODO FREESTYLE"]}
## desenho do passo em cada baile (coluna de danca/icones.png): esquerda, direita, segurar
const ICO := {"forro": [8, 9, 11], "pagode": [14, 14, 12], "vaneirao": [9, 9, 11], "rubao80": [15, 8, 2], "rubao90": [15, 8, 2], "rubao2000": [15, 8, 2]}
const I_GIRO := 3
const I_PALMA := 4
const LEAD := 1.7               # quantos segundos o passo leva descendo
const WIN_OK := 0.15
const WIN_PERF := 0.07
const GRITOS := ["Ô %s, tá parecendo ventilador de teto!", "Desce até o chão, véio! Se não subir, a gente busca!", "Isso é passinho de 1987, rapaz!",
	"Vai, %s, que a sogra tá filmando!", "Segura o tiozão do pavê!", "Esse aí dança igual geladeira descendo escada!",
	"Ê lá em casa! Solta o quadril, %s!", "Pede música, %s! Pede música!", "Cuidado que a dentadura voa, hein!"]
const AULA := {"segura": "PASSO NOVO: SEGURE ATÉ O FIM!", "giro": "PASSO NOVO: DESLIZE O DEDO E GIRE!", "palma": "PASSO NOVO: OS DOIS POLEGARES JUNTOS!"}
const CORES := [Color("ff3d9a"), Color("2fa8ff"), Color("ffd23d"), Color("8c5cff")]

var pid := "adilson"
var partner := "naldo"
var gingado := 3
var notes := []                 # {t, lane, tipo: toque|segura|giro|palma, dur, hit (0 nada, 1 ok, 2 perfeito, -1 errou), seg}
var hits := 0
var perf := 0
var miss := 0
var combo := 0
var best_combo := 0
var msg := "Toque no lado do sapato quando ele encostar no tablado!"
var msg_col := Color.WHITE
var pontos := 0
var fever := false
var _bgv: Vivo.Fundo
var _clock := 0.0
var _started := false
var _fechou := false
var _prev_music := ""
var _prev_radio := ""
var _pad := [0.0, 0.0]          # tablado afunda no toque
var _presa := [null, null]      # nota longa sendo segurada em cada lado
var _lado := {}                 # dedo -> [lado, onde encostou, já girou]
var _faisca := []               # {p, v, t, c}
var _anel := []                 # {l, t, c}
var _anima := 0.5               # 0 vaia .. 1 a pista é sua
var _pose := 4
var _pose_p := 0
var _vira := 1.0
var _gira := 0.0                # giro do dançarino (1..0)
var _pulo := 0.0
var vazios := 0
var _erra := 0.0
var _bi := -99
var _shout := ""
var _shout_t := 0.0
var _shout_x := 0.3
var _next_shout := 5.0
var _aula := ""
var _aula_t := 0.0
var _viu := {}
var _povo := []

func _init(p_pid := "adilson", p_gingado := 3, p_partner := "naldo", p_estilo := "flashback") -> void:
	pid = p_pid; gingado = p_gingado; partner = p_partner; estilo = p_estilo
	if ESTILOS.has(estilo):
		var e: Array = ESTILOS[estilo]
		BPM = float(e[0]); OFFSET = float(e[1]); MUSIC = String(e[2]); TITULO = String(e[3]); MODO = String(e[4])

func _abre() -> void:
	var fundo := "baile_bg"; var zona := "baile"
	if estilo in ["forro", "pagode", "vaneirao"]: fundo = "baile_festa_bg"; zona = "baile_festa"
	elif estilo == "campeonato": fundo = "baile_camp_bg"
	elif estilo.begins_with("rubao"): fundo = "rubao_rua_bg"; zona = "rubao_rua"      # o passinho do Rubão é na calçada
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/%s.png" % fundo), zona)
	_tex["ic"] = load("res://assets/ui/minigames/danca/icones.png")
	for q in [pid, partner]:
		var c := "res://assets/ui/minigames/danca/%s.png" % q
		_tex[q] = load(c) if ResourceLoader.exists(c) else null
	for i in 5:
		if not {0: "beto", 1: "tonhao", 2: "gumercindo", 3: "nelsinho", 4: "firmino"}[i] in [pid, partner]: _povo.append(i)
	_povo.shuffle(); _monta()
	_prev_music = Sfx.current_music; _prev_radio = Sfx.radio_pick; Sfx.radio_pick = ""
	Sfx.music(MUSIC); _started = true
	if Sfx.music_on and Sfx.music_a and Sfx.music_a.stream: Sfx.music_a.play(0.0)      # se a faixa já tocava no bar, o baile começa do começo

## 4 batidas de introdução e 40 de baile. Cada passo novo aparece sozinho antes de misturar.
func _monta() -> void:
	var beat := 60.0 / BPM; var b := 4; var lane := randi() % 2
	var P := [["t", "", "t", ""], ["t", "", "t", "t"], ["t", "t", "t", ""], ["S", "", "", "t"], ["S", "", "t", "t"], ["G", "", "G", ""], ["t", "t", "G", "t"], ["P", "", "P", ""], ["S", "", "P", "t"], ["tt", "t", "G", "P"]]
	for q: Array in P:
		for k in 4:
			var v: String = q[k]
			if v == "": continue
			lane = randi() % 2 if randf() < 0.5 else 1 - lane
			var t0 := OFFSET + (b + k) * beat
			match v:
				"t": _nota(t0, lane, "toque")
				"tt": _nota(t0, lane, "toque"); _nota(t0 + beat * 0.5, 1 - lane, "toque")
				"S": _nota(t0, lane, "segura", beat * 1.75)
				"G": _nota(t0, lane, "giro")
				"P": _nota(t0, 0, "palma"); _nota(t0, 1, "palma")
		b += 4
func _nota(tt: float, lane: int, tipo: String, dur := 0.0) -> void: notes.append({"t": tt, "lane": lane, "tipo": tipo, "dur": dur, "hit": 0, "seg": 0.0})

func _end_time() -> float: return float(notes[-1]["t"]) + float(notes[-1]["dur"]) + 1.2
func _now() -> float:
	if Sfx.music_on and Sfx.music_a and Sfx.music_a.playing and Sfx.current_music == MUSIC:
		return Sfx.music_a.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	return _clock
func _win() -> float:
	# um pouquinho de bebida solta o quadril; chumbado perde o compasso; ressaca atrapalha
	var b := int(GS.f("mg_bebado", 0)); var extra := 0.02 if b in [1, 2] else (-0.04 if b == 3 else 0.0)
	return maxf(0.08, WIN_OK + 0.01 * clampi(gingado, 0, 6) + extra - 0.03 * _hand())

func _passo(d: float) -> void:
	if not _started or _fechou: _efeitos(d); return
	_clock += d; _efeitos(d); var now := _now(); var beat := 60.0 / BPM; var bi := int(floor((now - OFFSET) / beat))
	if bi != _bi:      # troca de pose no tempo
		_bi = bi; _pose_p = posmod(bi, 4)
		if _erra <= 0.0 and _gira <= 0.0: _pose = (4 + posmod(bi, 4)) if _anima < 0.8 or bi % 2 == 0 else posmod(bi, 4); _vira = -1.0 if posmod(bi / 2, 2) == 0 else 1.0
	_next_shout -= d
	if _next_shout <= 0.0:
		_next_shout = randf_range(4.0, 6.5); var g: String = GRITOS[randi() % GRITOS.size()]
		_shout = g % GS.NAMES.get(pid, "véio") if g.contains("%s") else g; _shout_t = 2.6; _shout_x = [0.33, 0.67][randi() % 2]
	for n: Dictionary in notes:
		var dt: float = float(n["t"]) - now
		if n["hit"] == 0 and dt < LEAD and AULA.has(n["tipo"]) and not _viu.has(n["tipo"]): _viu[n["tipo"]] = true; _aula = AULA[n["tipo"]]; _aula_t = 2.4
		if n["hit"] == 0 and -dt > _win() * (1.4 if n["tipo"] == "giro" else 1.0): _perdeu(n)
		if autoplay and n["hit"] == 0 and absf(dt) < 0.06 and randf() < 0.85: _acertou(n, absf(dt)); if n["tipo"] == "segura": _presa[n["lane"]] = n
	for l in 2:
		var p = _presa[l]
		if p == null: continue
		p["seg"] = now - float(p["t"])
		if randf() < 0.4: _solta_faisca(_alvo(l), 1, Color("ffd23d"))
		if float(p["seg"]) >= float(p["dur"]): _presa[l] = null; p["hit"] = 2; pontos += 100 * (2 if fever else 1); _solta_faisca(_alvo(l), 12, Color("ffd23d")); _anel.append({"l": l, "t": 0.0, "c": Color("ffd23d")}); _diz_msg("SEGUROU ATÉ O FIM!", UiTheme.YELLOW); Sfx.play("combo", -8)
	if now > _end_time(): _finish()

func _efeitos(d: float) -> void:
	for l in 2: _pad[l] = maxf(0.0, _pad[l] - d * 5.0)
	_gira = maxf(0.0, _gira - d * 1.9); _pulo = maxf(0.0, _pulo - d * 2.4); _erra = maxf(0.0, _erra - d * 1.8); _shout_t = maxf(0.0, _shout_t - d); _aula_t = maxf(0.0, _aula_t - d)
	for f: Dictionary in _faisca: f["t"] = float(f["t"]) + d; f["v"] = (f["v"] as Vector2) + Vector2(0, 420) * d; f["p"] = (f["p"] as Vector2) + (f["v"] as Vector2) * d
	_faisca = _faisca.filter(func(f: Dictionary) -> bool: return float(f["t"]) < 0.7)
	for a: Dictionary in _anel: a["t"] = float(a["t"]) + d
	_anel = _anel.filter(func(a: Dictionary) -> bool: return float(a["t"]) < 0.4)
func _solta_faisca(p: Vector2, n: int, c: Color) -> void:
	for i in n: _faisca.append({"p": p, "v": Vector2.from_angle(randf() * TAU) * randf_range(60, 250) + Vector2(0, -90), "t": 0.0, "c": c.lerp(Color.WHITE, randf() * 0.5)})
func _diz_msg(m: String, c: Color) -> void: msg = m; msg_col = c

func _perdeu(n: Dictionary) -> void:
	n["hit"] = -1; miss += 1; combo = 0; _anima = maxf(0.0, _anima - 0.10); _erra = 1.0
	_diz_msg(["Pisou no pé!", "Perdeu o compasso!", "Dois pra lá... três pra cá?"][randi() % 3], UiTheme.RED)
	if fever: fever = false; _diz_msg("Perdeu o embalo! Acabou o %s." % MODO, UiTheme.RED)

func _acertou(n: Dictionary, erro: float) -> void:
	var pf: bool = erro <= WIN_PERF or n["tipo"] == "giro" and erro <= WIN_PERF * 1.5
	n["hit"] = 2 if pf else 1; hits += 1; combo += 1; best_combo = maxi(best_combo, combo); _anima = minf(1.0, _anima + 0.05)
	pontos += (2 if pf else 1) * (2 if fever else 1) * 50; var l: int = n["lane"]; var c: Color = Color("ffd23d") if pf else CORES[l]
	_pad[l] = 1.0; _solta_faisca(_alvo(l), 14 if pf else 7, c); _anel.append({"l": l, "t": 0.0, "c": c}); Input.vibrate_handheld(15)
	match n["tipo"]:
		"giro": _gira = 1.0; Sfx.play("desliza", -8)
		"palma": _pulo = 1.0; Sfx.play("tumtss", -10)
		"segura": _pose = randi() % 4; _gira = 1.0
		_: _pose = randi() % 4 if pf else 4 + randi() % 4
	if pf: perf += 1; _diz_msg(["NO PONTO!", "QUE GINGADO!", "ARRASOU!", "ISSO É BAILE!"][randi() % 4], UiTheme.YELLOW)
	else: _diz_msg(["Boa!", "Tá no compasso!", "Vai, vai!"][randi() % 3], UiTheme.GREEN)
	if combo == 8 and not fever: fever = true; Sfx.play("meme_tada", -6); _estoura(MODO + "!", Vector2(size.x / 2, size.y * (0.36 if _aula_t <= 0.0 else 0.62)), 34, Color("ff3f86"), 1.6)

func _perto(lane: int, tipos: Array, folga: float) -> Array:
	var now := _now(); var best = null; var bd := 9.0
	for n: Dictionary in notes:
		if n["hit"] != 0 or n["lane"] != lane or not n["tipo"] in tipos: continue
		var d := absf(now - float(n["t"]))
		if d < bd: bd = d; best = n
	return [best, bd] if best != null and bd <= _win() * folga else [null, bd]

func _tap(lane: int) -> void:
	_pad[lane] = maxf(_pad[lane], 0.6)
	var a := _perto(lane, ["toque", "palma", "segura"], 1.0)
	if a[0] == null: vazios += 1; combo = 0; return      # uns toques à toa são de graça; martelar a tela não ganha baile
	_acertou(a[0], a[1])
	if a[0]["tipo"] == "segura": a[0]["hit"] = 1; _presa[lane] = a[0]
func _desliza(lane: int) -> bool:
	var a := _perto(lane, ["giro"], 1.4)
	if a[0] == null: return false
	_acertou(a[0], a[1]); return true
func _larga(lane: int) -> void:
	var p = _presa[lane]
	if p == null: return
	_presa[lane] = null
	if float(p["seg"]) < float(p["dur"]) - 0.22: combo = 0; fever = false; hits -= 1; _diz_msg("SOLTOU CEDO!", UiTheme.RED); _erra = 0.7
	else: pontos += 60; _diz_msg("SEGUROU!", UiTheme.GREEN)

func _aperta(id: int, p: Vector2) -> void: var l := 0 if p.x < size.x / 2 else 1; _lado[id] = [l, p, false]; _tap(l)
func _arrasta(id: int, p: Vector2) -> void:
	if not _lado.has(id): return
	var a: Array = _lado[id]
	if not a[2] and (a[1] as Vector2).distance_to(p) > 34.0: a[2] = _desliza(a[0]); if not a[2]: a[1] = p.lerp(a[1], 0.5)
func _solta(id: int, _p: Vector2) -> void:
	if _lado.has(id): _larga(_lado[id][0]); _lado.erase(id)
func _tecla(k: int, on: bool) -> void:
	for l in 2:
		if k in [[KEY_LEFT, KEY_A], [KEY_RIGHT, KEY_D]][l]:
			if on:
				if not _desliza(l): _tap(l)
			else: _larga(l)

func _finish() -> void:
	_fechou = true; _shout_t = 0.0; _aula_t = 0.0; var total := notes.size(); var pct := clampf((hits - maxf(0.0, vazios - 10) * 0.34) / float(total), 0.0, 1.0); var win := pct >= 0.6
	_diz_msg(("A PISTA É SUA! %d%% dos passos" if win else "Dançou... mas dançou mal. %d%% dos passos") % int(pct * 100), UiTheme.YELLOW if win else UiTheme.RED)
	_anima = 1.0 if win else 0.0; _estoura("A PISTA É SUA!" if win else "PISOU NO PÉ!", Vector2(size.x / 2, size.y * 0.38), 40, Color("2fb457") if win else Color("ff5a3c"), 2.2)
	Sfx.play("vitoria" if win else "meme_trombone", -5)
	for i in 5: _solta_faisca(Vector2(size.x * (0.2 + 0.15 * i), size.y * 0.3), 14 if win else 0, CORES[i % 4])
	await get_tree().create_timer(2.2).timeout
	done = true; Sfx.radio_pick = _prev_radio; Sfx.music(_prev_music if _prev_music != "" else "bar")
	finished.emit({"win": win, "pontos": pontos, "score": hits, "perf": perf, "total": total, "combo": best_combo})
func _exit_tree() -> void:
	if not done: Sfx.radio_pick = _prev_radio
func onde_onomato() -> Vector2: return Vector2(-1, -1)

# ------------------------------------------------------------ DESENHO
func _px(l: int) -> float: return maxf(74.0, size.x * 0.115) if l == 0 else size.x - maxf(74.0, size.x * 0.115)
func _alvo(l: int) -> Vector2: return Vector2(_px(l), size.y - 66.0)
func _icone(i: int, c: Vector2, lado: float, rot := 0.0, mod := Color.WHITE, flip := false) -> void:
	draw_set_transform(c, rot, Vector2(-1 if flip else 1, 1)); draw_texture_rect_region(_tex["ic"], Rect2(-lado / 2, -lado / 2, lado, lado), Rect2(i * 64, 0, 64, 64), mod); draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var W := size.x; var H := size.y; var now := _now(); var beat := 60.0 / BPM; var bp := fposmod(now - OFFSET, beat) / beat; var pulse := 1.0 - bp; var bi := int(floor((now - OFFSET) / beat))
	var kk: Array = Vivo.cobre(_bgv, W, H); var k: float = kk[0]; var off: Vector2 = kk[1]; var rua := estilo.begins_with("rubao")
	if not rua:
		_pista(k, off, bi, pulse); _globo(k, off, now)
		Vivo.gente(self, "bira", Vector2(318, 224), 1.05, k, off, _t, 3, 42.0, Color(0.95, 0.9, 1.0), "festa" if _anima > 0.6 else "")      # o DJ
	else: Vivo.passante(self, "uelinton", 262.0, 1.1, k, off, _t, 6.0, 40.0); Vivo.passaros(self, k, off, _t, 40.0)
	# a roda em volta: anima, vaia ou põe a mão na cabeça conforme o baile
	var hum := "festa" if _anima > 0.72 or fever else ("triste" if _anima < 0.25 else "torce"); var S := [Vector2(176, 304), Vector2(466, 304), Vector2(226, 276), Vector2(420, 276)]
	for i in [2, 3, 0, 1]:
		var pulo := absf(sin(PI * (now - OFFSET) / beat + i)) * (5.0 if hum == "torce" else 0.0)
		if i < _povo.size(): Vivo.torcedor(self, _povo[i], S[i] - Vector2(0, pulo), 0.68 if i < 2 else 0.54, k, off, _t, hum, _t + i, i % 2 == 1, Color(0.86, 0.82, 0.94))
	# o casal
	var c := off + Vector2(320, 338) * k
	_danca(partner, c + Vector2(46 * k, 0), _pose_p, -_vira, 1.16 * k, absf(sin(PI * (now - OFFSET) / beat)) * 5.0 * k, 0.0, 0.0)
	_danca(pid, c + Vector2(-46 * k, 4 * k), _pose, _vira, 1.28 * k, absf(sin(PI * (now - OFFSET) / beat)) * 5.0 * k + sin(PI * _pulo) * 46.0 * k, _gira, _erra)
	if fever: draw_rect(Rect2(0, 0, W, H), Color(CORES[posmod(bi, 4)], 0.10 * pulse))
	for l in 2: _faixa_luz(l, now, pulse)
	_notas_caindo(now)
	for a: Dictionary in _anel: var u := float(a["t"]) / 0.4; draw_arc(_alvo(a["l"]), 40.0 + 44.0 * u, 0, TAU, 40, Color(a["c"], 1.0 - u), 6.0 * (1.0 - u) + 1.0, true)
	for f: Dictionary in _faisca: var u2 := 1.0 - float(f["t"]) / 0.7; var s := 5.0 * u2; draw_rect(Rect2((f["p"] as Vector2) - Vector2(s, s) / 2, Vector2(s, s)), Color(f["c"], u2))
	_por_cima(); _painel(W, H)

## Dançarino grande: troca de pose na batida, gira de verdade (o corpo afina e vira) e tropeça quando erra.
func _danca(q: String, pe: Vector2, pose: int, vira: float, s: float, sobe: float, giro: float, erra: float) -> void:
	Vivo.elipse(self, pe, 40.0 * s, 9.0 * s); var tx: Texture2D = _tex.get(q)
	if tx == null: Vivo.gente(self, q, pe, 1.9 * s, 1.0, Vector2.ZERO, _t, 1, 64.0, Color.WHITE, "festa"); return
	var n := int(tx.get_width() / 128.0); var sx := vira * (cos((1.0 - giro) * TAU * 2.0) if giro > 0.0 else 1.0)
	if absf(sx) < 0.12: sx = 0.12
	draw_set_transform(pe - Vector2(0, sobe), 0.22 * sin(_t * 24.0) * erra, Vector2(sx, 1.0 - 0.10 * erra)); draw_texture_rect_region(tx, Rect2(-64 * s, -126 * s, 128 * s, 128 * s), Rect2(posmod(pose, n) * 128, 0, 128, 128)); draw_set_transform(Vector2.ZERO)

## Pista de luz no lugar certo do desenho (4 x 3 placas em perspectiva).
func _pista(k: float, off: Vector2, bi: int, pulse: float) -> void:
	for y in 3:
		for x in 4:
			var P := PackedVector2Array()
			for q in [[x, y], [x + 1, y], [x + 1, y + 1], [x, y + 1]]:
				var v: float = [0.0, 0.29, 0.62, 1.0][q[1]]; P.append(off + Vector2(lerpf(lerpf(230, 199, v), lerpf(410, 444, v), q[0] / 4.0), lerpf(290, 333, v)) * k)
			draw_colored_polygon(P, Color(CORES[posmod(x * 3 + y * 5 + bi, 4)], 0.16 + 0.5 * pulse * (1.0 if posmod(x + y + bi, 2) == 0 else 0.3)))
## Reflexos do globo passeando pelo salão.
func _globo(k: float, off: Vector2, now: float) -> void:
	for i in 26:
		var a := now * 0.5 + i * 0.95; var r := 60.0 + 46.0 * float(i % 6); var p := Vector2(342 + cos(a) * r * 1.5, 150 + sin(a * 1.3 + i) * 110.0)
		draw_rect(Rect2(off + p * k, Vector2(5, 3.4) * k), Color(CORES[i % 4].lerp(Color.WHITE, 0.55), 0.20 + 0.22 * absf(sin(now * 3.0 + i))))

## Facho de luz por onde o passo desce, e o tablado onde ele chega.
func _faixa_luz(l: int, now: float, pulse: float) -> void:
	var a := _alvo(l); var x := a.x; var c: Color = CORES[l]; var seg: bool = _presa[l] != null
	draw_colored_polygon(PackedVector2Array([Vector2(x - 17, 40), Vector2(x + 17, 40), Vector2(x + 46, a.y), Vector2(x - 46, a.y)]), Color(c, 0.13 + 0.07 * pulse + (0.14 if seg else 0.0)))
	draw_line(Vector2(x - 17, 40), Vector2(x - 46, a.y), Color(c.lightened(0.4), 0.45), 2.0, true); draw_line(Vector2(x + 17, 40), Vector2(x + 46, a.y), Color(c.lightened(0.4), 0.45), 2.0, true)
	var d := 5.0 * float(_pad[l]); var e := a + Vector2(0, 14 + d)
	_disco(e + Vector2(0, 9 - d), 52, 20, Color("20100c")); _disco(e, 52, 20, c.darkened(0.45)); _disco(e, 45, 16.5, c.darkened(0.1).lerp(Color.WHITE, 0.35 * float(_pad[l]) + 0.12 * pulse)); _disco(e, 34, 12, Color("2a130a")); _disco(e, 30, 10, c.lerp(Color.WHITE, 0.25 + 0.4 * float(_pad[l])))
	for i in 10:      # lampadinhas em volta do tablado
		var g := TAU * i / 10.0; draw_circle(e + Vector2(cos(g) * 48.5, sin(g) * 18.2), 2.6, Color("fff2b0") if posmod(i + int(now * 6.0), 3) == 0 else Color("8a5a2c"))
	draw_arc(a, 33.0, 0, TAU, 40, Color(1, 1, 1, 0.55 + 0.3 * pulse), 2.5, true)
func _disco(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var o := PackedVector2Array()
	for i in 28: o.append(c + Vector2(cos(TAU * i / 28.0) * rx, sin(TAU * i / 28.0) * ry))
	draw_colored_polygon(o, col)

func _y(dt: float) -> float: return _alvo(0).y - (dt / LEAD) * (_alvo(0).y - 46.0)
func _notas_caindo(now: float) -> void:
	var ics: Array = ICO.get(estilo, [0, 1, 2])
	for n: Dictionary in notes:
		var dt: float = float(n["t"]) - now; var l: int = n["lane"]; var x := _px(l); var presa: bool = _presa[l] == n
		if n["tipo"] == "palma" and l == 0 and n["hit"] == 0 and dt < LEAD and dt > -0.2: draw_line(Vector2(x + 30, _y(dt)), Vector2(_px(1) - 30, _y(dt)), Color("ffd23d", 0.40 * clampf(1.0 - dt / LEAD + 0.2, 0, 1)), 4.0, true)
		if (n["hit"] > 0 and not presa) or dt > LEAD or dt + float(n["dur"]) < -0.35 or (n["hit"] < 0 and dt < -0.35): continue
		var y := _alvo(l).y if presa else _y(dt); var gr := clampf(0.62 + 0.38 * (1.0 - dt / LEAD), 0.55, 1.0); var mod := Color(0.5, 0.4, 0.4, 0.6) if n["hit"] < 0 else Color.WHITE
		if n["tipo"] == "segura":      # rabo de luz até onde tem que segurar
			var y2 := maxf(46.0, _y(dt + float(n["dur"]))); draw_line(Vector2(x, y), Vector2(x, y2), Color(0.1, 0.05, 0.03, 0.7), 22.0); draw_line(Vector2(x, y), Vector2(x, y2), Color("ffd23d" if presa else "ff9a3c", 0.9 * mod.a), 14.0)
			for i in 4: var yy := y2 + fposmod(i * 22.0 + now * 60.0, maxf(1.0, y - y2)); draw_circle(Vector2(x, yy), 3.0, Color(1, 1, 1, 0.7))
			draw_circle(Vector2(x, y2), 11, Color("2a130a")); draw_circle(Vector2(x, y2), 8, Color("ffd23d"))
		var ic: int = {"segura": ics[2], "giro": I_GIRO, "palma": I_PALMA}.get(n["tipo"], ics[l]); var lado := 62.0 * gr; var rot := 0.0
		match n["tipo"]:
			"segura": rot = now * (7.0 if presa else 2.0)
			"giro": rot = -now * 5.0
			"palma": lado *= 1.0 + 0.10 * absf(sin(now * 12.0))
			_: rot = 0.16 * sin(now * PI * BPM / 60.0 + l)
		draw_circle(Vector2(x, y + 3), lado * 0.50, Color(0, 0, 0, 0.35 * mod.a)); _icone(ic, Vector2(x, y), lado, rot, mod, ics[0] == ics[1] and l == 1 and n["tipo"] == "toque")

func _painel(W: float, H: float) -> void:
	_topo(TITULO + (("   •   " + MODO + " x2") if fever else ""), UiTheme.YELLOW)
	_text("%d" % pontos, Vector2(W / 2, 58), 24, UiTheme.YELLOW)
	var r := Rect2(W * 0.5 - 90, 66, 180, 9); _barra(r, _anima, Color("ff5a3c") if _anima < 0.3 else (UiTheme.GREEN if _anima > 0.7 else Color("e8a13a"))); _icone(10 if estilo == "campeonato" else 5, Vector2(r.end.x + 16, 70), 28); _icone(8, Vector2(r.position.x - 16, 70), 24)
	if combo >= 2: _text("SEQUÊNCIA %d" % combo, Vector2(W / 2, 96), 16, Color("ffb0dc") if fever else UiTheme.CREAM)
	if _aula_t > 0.0: var ts := MgUi.cabe(_aula, W * 0.62, 22); _text(_aula, Vector2(W / 2, H * 0.36 + 3.0 * sin(_t * 9.0)), ts, UiTheme.YELLOW)
	_text(msg, Vector2(W / 2, H - 12), 18, msg_col)
	if _shout_t > 0.0 and _aula_t <= 0.0: MgUi.balao(self, Vector2(W * _shout_x, H * 0.47), _shout, 230.0, 14, 0, clampf((2.6 - _shout_t) / 0.15, 0, 1))
