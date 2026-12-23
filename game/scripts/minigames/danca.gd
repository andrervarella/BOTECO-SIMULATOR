extends Control
## Baile Flashback: ritmo de dois lados. Os passos descem nas duas pistas e chegam na linha
## no tempo da música (disco europeia anos 80, ~121,75 BPM). Toque no lado esquerdo ou direito
## da tela (ou ← →) quando o passo encostar na linha. Errar não tira ninguém da pista: só da moral.

signal finished(result: Dictionary)

var BPM := 121.75
var OFFSET := 0.255           # primeira batida da faixa flashback2 (s)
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
const LEAD := 1.6               # quantos segundos o passo leva descendo
const WIN_OK := 0.15
const WIN_PERF := 0.07

var pid := "adilson"
var partner := "naldo"
var gingado := 3
var notes := []                 # {t, lane, hit (0 nada, 1 ok, 2 perfeito, -1 errou)}
var hits := 0
var perf := 0
var miss := 0
var combo := 0
var best_combo := 0
var msg := "Toque ESQUERDA ou DIREITA quando o passo chegar na linha!"
var msg_col := Color.WHITE
var _font: Font
var _tex: Texture2D
var _tex_p: Texture2D
var _bg: Texture2D
var _crowd := []
var _clock := 0.0
var _started := false
var _done := false
var _prev_music := ""
var _prev_radio := ""
var _lane_flash := [0.0, 0.0]
var _pop := 0.0
var autoplay := false
var pontos := 0
var fever := false
var _shout := ""
var _shout_t := 0.0
var _shout_x := 0.3
var _next_shout := 3.0
const GRITOS := ["Ô %s, tá parecendo ventilador de teto!", "Desce até o chão, véio! Se não subir, a gente busca!", "Isso é passinho de 1987, rapaz!",
	"Vai, %s, que a sogra tá filmando!", "Segura o tiozão do pavê!", "Esse aí dança igual geladeira descendo escada!",
	"Ê lá em casa! Solta o quadril, %s!", "Pede música, %s! Pede música!", "Cuidado que a dentadura voa, hein!"]

func _init(p_pid := "adilson", p_gingado := 3, p_partner := "naldo", p_estilo := "flashback") -> void:
	pid = p_pid; gingado = p_gingado; partner = p_partner; estilo = p_estilo
	if ESTILOS.has(estilo):
		var e: Array = ESTILOS[estilo]
		BPM = float(e[0]); OFFSET = float(e[1]); MUSIC = String(e[2]); TITULO = String(e[3]); MODO = String(e[4])

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_tex = load("res://assets/chars/%s.png" % pid)
	_tex_p = load("res://assets/chars/%s.png" % partner)
	var fundo := "res://assets/ui/minigames/baile_bg.png"
	if estilo in ["forro", "pagode", "vaneirao"]: fundo = "res://assets/ui/minigames/baile_festa_bg.png"
	elif estilo == "campeonato": fundo = "res://assets/ui/minigames/baile_camp_bg.png"
	elif estilo.begins_with("rubao"): fundo = "res://assets/ui/minigames/rubao_rua_bg.png"   # o passinho do Rubão é na calçada
	_bg = load(fundo)
	for c in ["genivaldo", "gumercindo", "firmino", "bira", "beto"]:
		if c != pid and c != partner and ResourceLoader.exists("res://assets/chars/%s.png" % c):
			_crowd.append(load("res://assets/chars/%s.png" % c))
	var beat := 60.0 / BPM
	# 4 batidas de introdução, depois 40 batidas com padrões que vão apertando
	var pats := [[1, 0, 1, 0], [1, 0, 1, 0], [1, 1, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [1, 1, 1, 1], [1, 0.5, 1, 0], [1, 1, 1, 1], [1, 0.5, 1, 0.5], [1, 1, 1, 1]]
	var lane := 0
	var b := 4
	for p in pats:
		for k in 4:
			var v: float = p[k]
			if v >= 1.0:
				lane = randi() % 2 if randf() < 0.6 else 1 - lane
				notes.append({"t": OFFSET + (b + k) * beat, "lane": lane, "hit": 0})
			elif v > 0.0:
				notes.append({"t": OFFSET + (b + k + 0.5) * beat, "lane": 1 - lane, "hit": 0})
		b += 4
	# gingado alarga um pouco a janela de acerto
	_prev_music = Sfx.current_music
	_prev_radio = Sfx.radio_pick
	Sfx.radio_pick = ""
	Sfx.music(MUSIC)
	_started = true

func _end_time() -> float:
	return notes[notes.size() - 1]["t"] + 1.2

func _now() -> float:
	if Sfx.music_on and Sfx.music_a and Sfx.music_a.playing and Sfx.current_music == MUSIC:
		return Sfx.music_a.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	return _clock

func _process(delta: float) -> void:
	if not _started:
		return
	_clock += delta
	_lane_flash[0] = maxf(0, _lane_flash[0] - delta * 4); _lane_flash[1] = maxf(0, _lane_flash[1] - delta * 4)
	_pop = maxf(0, _pop - delta * 3)
	_shout_t = maxf(0.0, _shout_t - delta)
	_next_shout -= delta
	if _next_shout <= 0.0:
		_next_shout = randf_range(3.0, 5.0)
		var g: String = GRITOS[randi() % GRITOS.size()]
		_shout = g % GS.NAMES.get(pid, "véio") if g.contains("%s") else g
		_shout_t = 2.6
		_shout_x = [0.25, 0.75][randi() % 2]
	var now := _now()
	for n in notes:
		if n["hit"] == 0 and now - n["t"] > _win():
			n["hit"] = -1; miss += 1; combo = 0
			if fever: fever = false; msg = "Perdeu o embalo! Acabou o %s." % MODO; msg_col = UiTheme.RED
			msg = ["Pisou no pé!", "Perdeu o compasso!", "Dois pra lá... três pra cá?"][randi() % 3]; msg_col = UiTheme.RED
		if autoplay and n["hit"] == 0 and absf(now - n["t"]) < 0.06 and randf() < 0.85:
			_tap(n["lane"])
	if not _done and now > _end_time():
		_finish()
	queue_redraw()

func _win() -> float:
	# um pouquinho de bebida solta o quadril; chumbado perde o compasso; ressaca atrapalha
	var b := int(GS.f("mg_bebado", 0))
	var extra := 0.02 if b in [1, 2] else (-0.04 if b == 3 else 0.0)
	return maxf(0.08, WIN_OK + 0.01 * clampi(gingado, 0, 6) + extra - 0.03 * float(GS.f("mg_handicap", 0.0)))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_tap(0 if e.position.x < size.x / 2 else 1)
		accept_event()
	elif e is InputEventScreenTouch and e.pressed:
		_tap(0 if e.position.x < size.x / 2 else 1)
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_left"):
		_tap(0); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_right"):
		_tap(1); get_viewport().set_input_as_handled()

func _tap(lane: int) -> void:
	if _done:
		return
	_lane_flash[lane] = 1.0
	var now := _now()
	var best = null
	var bd := 9.0
	for n in notes:
		if n["hit"] != 0 or n["lane"] != lane: continue
		var d := absf(now - n["t"])
		if d < bd: bd = d; best = n
	if best == null or bd > _win():
		return  # toque à toa não pune: é baile, não prova
	hits += 1; combo += 1; best_combo = maxi(best_combo, combo)
	_pop = 1.0
	pontos += (2 if bd <= WIN_PERF else 1) * (2 if fever else 1) * 50
	if combo == 8 and not fever:
		fever = true
		Sfx.play("meme_tada", -6)
		_shout = MODO + "! Pontos em dobro!"; _shout_t = 2.0; _shout_x = 0.5
		return
	if bd <= WIN_PERF:
		best["hit"] = 2; perf += 1
		msg = ["NO PONTO!", "Que gingado!", "Arrasou!", "Isso é baile!"][randi() % 4]; msg_col = UiTheme.YELLOW
	else:
		best["hit"] = 1
		msg = ["Boa!", "Tá no compasso!", "Vai, vai!"][randi() % 3]; msg_col = UiTheme.GREEN

func _finish() -> void:
	_done = true
	var total := notes.size()
	var pct := float(hits) / float(total)
	var win := pct >= 0.6
	msg = ("A PISTA É SUA! %d%% dos passos" if win else "Dançou... mas dançou mal. %d%% dos passos") % int(pct * 100)
	msg_col = UiTheme.YELLOW if win else UiTheme.RED
	Sfx.play("risada" if win else "fracasso", -4)
	await get_tree().create_timer(1.8).timeout
	Sfx.radio_pick = _prev_radio
	Sfx.music(_prev_music if _prev_music != "" else "bar")
	finished.emit({"win": win, "pontos": pontos, "score": hits, "perf": perf, "total": total, "combo": best_combo})

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	var now := _now()
	var beat := 60.0 / BPM
	var bp := fposmod(now - OFFSET, beat) / beat          # 0..1 dentro da batida
	var pulse := 1.0 - bp
	# salão do bar virado baile (imagem 688x384 cobrindo a tela)
	var k := maxf(W / 688.0, H / 384.0)
	var off := (Vector2(W, H) - Vector2(688, 384) * k) / 2.0
	var beat_i := int(floor((now - OFFSET) / beat))
	draw_rect(Rect2(0, 0, W, H), Color("120c1c"))
	if _bg: draw_texture_rect(_bg, Rect2(off, Vector2(688, 384) * k), false)
	# a pista acende no tempo (por cima das placas de luz do chão)
	var cols := [Color("ff3d7f"), Color("3dd6ff"), Color("ffd23d"), Color("8c5cff")]
	var fl0 := off + Vector2(205, 290) * k
	var tw := 47.0 * k; var th := 21.5 * k
	for yy in 2:
		for xx in 5:
			var c: Color = cols[posmod(xx + yy + beat_i, 4)]
			draw_rect(Rect2(fl0 + Vector2(xx * tw, yy * th), Vector2(tw - 2, th - 2)), Color(c, 0.35 * pulse))
	# fachos de luz balançando
	for i in 3:
		var src := off + Vector2([95, 455, 590][i], [30, 70, 30][i]) * k
		var a := 1.2 + 0.35 * sin(now * 1.1 + i * 2.0)
		var dir := Vector2(cos(a), sin(a)) if i != 2 else Vector2(-cos(a), sin(a))
		var pts := PackedVector2Array([src, src + dir.rotated(0.12) * H * 1.2, src + dir.rotated(-0.12) * H * 1.2])
		draw_colored_polygon(pts, Color(cols[i], 0.08 + 0.06 * pulse))
	# plateia nos cantos do salão (balança no tempo)
	var spots := [Vector2(205, 300), Vector2(452, 300)]
	for i in mini(_crowd.size(), spots.size()):
		var tx: Texture2D = _crowd[i]
		var hop := (12.0 if fever else 4.0) * pulse * float(i % 2 == posmod(beat_i, 2))
		var sp: Vector2 = spots[i]
		_sprite(tx, off + sp * k - Vector2(0, hop), 0, posmod(beat_i + i, 4) + 1, 1.85 * k, Color(0.75, 0.7, 0.85))
	# dançarinos no meio da pista
	var dx := 10.0 * sin(now * PI * BPM / 60.0)
	var sc := 2.15 * k
	var fr := posmod(beat_i, 4) + 1
	var fc := off + Vector2(322, 336) * k
	_sprite(_tex, fc + Vector2(-50 * k + dx, -6 * pulse - 10 * _pop), 0, fr, sc, Color.WHITE)
	_sprite(_tex_p, fc + Vector2(50 * k - dx, -6 * (1.0 - pulse)), 0, (fr + 1) % 4 + 1, sc * 0.95, Color.WHITE)
	# pistas
	var lw := minf(110.0, W * 0.2)
	var lx := [W * 0.18 - lw / 2, W * 0.82 - lw / 2]
	var hit_y := H - 84.0
	if fever:
		draw_rect(Rect2(0, 0, W, H), Color(cols[posmod(beat_i, 4)], 0.10 * pulse))
	for l in 2:
		var cxl: float = lx[l] + lw / 2
		draw_rect(Rect2(cxl - 26, 96, 52, hit_y - 96), Color(0, 0, 0, 0.3))
		draw_line(Vector2(cxl, 96), Vector2(cxl, hit_y - 34), Color(UiTheme.CREAM, 0.25), 2)
		MgUi.cap(self, Vector2(cxl, hit_y), 34, Color("c8402e") if l == 0 else Color("2f78a8"), _lane_flash[l], fposmod(now * BPM / 60.0, 1.0), "left" if l == 0 else "right", "ESQUERDA" if l == 0 else "DIREITA")
	for n in notes:
		if n["hit"] > 0: continue
		var dt: float = n["t"] - now
		if dt > LEAD or dt < -0.3: continue
		var y := hit_y - (dt / LEAD) * (hit_y - 100)
		var x: float = lx[n["lane"]] + lw / 2
		var col := UiTheme.RED if n["hit"] < 0 else Color("ff5fa2") if n["lane"] == 0 else Color("5fd8ff")
		_shoe(Vector2(x, y), col, n["lane"] == 1)
	# HUD
	draw_rect(Rect2(0, 0, W, 84), Color(0, 0, 0, 0.45))
	_text(TITULO, Vector2(W / 2, 24), 20, UiTheme.YELLOW)
	_text("Pontos %d   •   Passos %d/%d   •   Sequência %d%s" % [pontos, hits, notes.size(), combo, ("   •   " + MODO + " x2") if fever else ""], Vector2(W / 2, 46), 12, UiTheme.YELLOW if fever else UiTheme.CREAM)
	_text(msg, Vector2(W / 2, 72), 16, msg_col)
	if _shout_t > 0.0:
		var sp2 := Vector2(W * _shout_x, H * 0.34)
		var fs := 14
		var tw2 := _font.get_string_size(_shout, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var br := Rect2(sp2 - Vector2(tw2 / 2 + 10, 20), Vector2(tw2 + 20, 30))
		draw_rect(br, Color(1, 1, 1, 0.92))
		draw_rect(br, Color.BLACK, false, 2.0)
		draw_colored_polygon(PackedVector2Array([sp2 + Vector2(-6, 10), sp2 + Vector2(6, 10), sp2 + Vector2(0, 22)]), Color(1, 1, 1, 0.92))
		draw_string(_font, Vector2(br.position.x + 10, sp2.y), _shout, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("1a1a1a"))

func _shoe(c: Vector2, col: Color, flip: bool) -> void:
	var s := -1.0 if flip else 1.0
	var pts := PackedVector2Array([c + Vector2(-16 * s, 6), c + Vector2(14 * s, 6), c + Vector2(20 * s, 0), c + Vector2(12 * s, -6), c + Vector2(-6 * s, -6), c + Vector2(-10 * s, -14), c + Vector2(-18 * s, -12)])
	draw_colored_polygon(pts, col)
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color.BLACK, 2.0)
	draw_rect(Rect2(c + Vector2(-16 * s if not flip else 8, 6), Vector2(8, 5)), Color.BLACK)

func _sprite(tx: Texture2D, feet: Vector2, row: int, col: int, sc: float, mod: Color) -> void:
	if tx == null: return
	var cell := 64.0
	var r := Rect2(feet - Vector2(cell * sc / 2, cell * sc - 4 * sc), Vector2(cell, cell) * sc)
	draw_texture_rect_region(tx, r, Rect2(col * cell, row * cell, cell, cell), mod)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _exit_tree() -> void:
	if not _done:
		Sfx.radio_pick = _prev_radio
