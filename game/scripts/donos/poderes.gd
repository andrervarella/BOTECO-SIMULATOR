extends RefCounted
class_name Poderes
## PODERES DE APERTAR (31/12/2026): cada trapalhada enche a barra CARA DE PAU. Cheia, ela vira um botão NA HORA do aperto.
##   Adilson  METE O LOUCO    vira o jogo numa conversa perdida
##   Tonhão   GAMBIARRA       segura um serviço que deu errado num minigame
##   Osvaldo  OLHAR DE DONO   o bar inteiro cala a boca e o tempo anda devagar (botão dentro do minigame)
## Não apertou a tempo, a barra continua cheia: nada se perde por estar lendo.

const CHEIA := 100
const P := {
	"adilson": {"n": "METE O LOUCO", "cor": "e0483a", "som": "meme_boom", "grito": "AGORA VAI!", "chama": "A conversa azedou. Vira esse jogo!",
		"ex": "Quando uma conversa der errado, o botão aparece. Aperte na hora e vire o jogo."},
	"tonhao": {"n": "GAMBIARRA", "cor": "2f78a8", "som": "meme_boing", "grito": "FITA ISOLANTE!", "chama": "Deu ruim. Arame, fita e fé!",
		"ex": "Quando um serviço der errado, o botão aparece. Arame, fita e fé seguram o tombo."},
	"osvaldo": {"n": "OLHAR DE DONO", "cor": "8a5a1e", "som": "meme_grilo", "grito": "SILÊNCIO!", "chama": "",
		"ex": "No meio do aperto, toque no OLHO. O bar inteiro cala a boca e tudo anda devagar."}}

static func ativo() -> bool: return GS.step == "semana" and not GS.demo_jogo
static func barra(pid: String) -> int: return int(GS.f("poder_" + pid, 0))
static func cheio(pid: String) -> bool: return P.has(pid) and barra(pid) >= CHEIA

static func enche(M, pid: String, n: int) -> void:
	if not ativo() or not P.has(pid) or n <= 0: return
	var antes := barra(pid)
	if antes >= CHEIA: return
	GS.setf("poder_" + pid, mini(CHEIA, antes + n))
	if M == null or M.auto: return
	if not GS.f("poder_ensinou", false):      # uma novidade por vez: primeiro só a barra
		GS.setf("poder_ensinou", true)
		GS.toast.emit("Trapalhada também conta: encheu a barra CARA DE PAU", "level")
	if cheio(pid):
		Sfx.play("levelup", -4)
		M._banner("CARA DE PAU CHEIA", String(P[pid]["n"]))
		if not GS.f("poder_ex_" + pid, false):
			GS.setf("poder_ex_" + pid, true); GS.toast.emit(String(P[pid]["ex"]), "info")

static func gasta(pid: String) -> void:
	GS.setf("poder_" + pid, 0); GS.setf("poder_usos", int(GS.f("poder_usos", 0)) + 1)

## Mostra o botão por alguns segundos. Devolve true se apertou.
static func oferece(M, pid: String) -> bool:
	if not ativo() or not cheio(pid) or M.demo: return false
	if M.auto:
		if randf() < 0.6: gasta(pid); print("  PODER: ", P[pid]["n"]); return true
		return false
	M.hud.toasts.hide()      # aviso não tapa o botão
	var b := Aperta.new(); b.pid = pid; M.overlay.add_child(b)
	var ok: bool = await b.fim
	b.queue_free(); M.hud.toasts.show()
	if ok:
		gasta(pid); Sfx.play(String(P[pid]["som"]), -2); M.shake(7.0, 0.4); Input.vibrate_handheld(90)
		Estouro.solta(M.overlay, M.overlay.size * Vector2(0.5, 0.42), String(P[pid]["grito"]))
		await M.wait(0.7)
	return ok

# ------------------------------------------------------------------ minigames
static func perdeu(r: Dictionary) -> bool:
	if r.get("apagao", false): return false
	if r.has("win"): return not bool(r["win"])
	return r.has("score") and r.has("tries") and int(r["score"]) * 2 < int(r["tries"])

## A gambiarra segura o tombo: o serviço passa raspando, nunca vira perfeição.
static func remenda(mk: String, r: Dictionary) -> Dictionary:
	r = r.duplicate(); r["win"] = true; r["gambiarra"] = true
	match mk:
		"conserto": r["score"] = maxi(int(r.get("score", 0)), int(r.get("tries", 3)) - 1)
		"sinuca": r["me"] = maxi(int(r.get("me", 0)), int(r.get("opp", 0)) + 1)
		"penalti": r["gols"] = maxi(int(r.get("gols", 0)), 2); r["score"] = r["gols"]
		"desculpa", "chorar": r["score"] = maxi(int(r.get("score", 0)), 1); r["pontos"] = maxi(int(r.get("pontos", 0)), 1)
		"grau": r["marmitas"] = maxi(int(r.get("marmitas", 0)), 2); r["emocao"] = maxf(float(r.get("emocao", 0.0)), 0.45); r["score"] = r["marmitas"]
		"bancada":      # vende mais um aparelho, com fita e fé
			r["vendidos"] = mini(int(r.get("total", 3)), int(r.get("vendidos", 0)) + 1); r["money"] = float(r.get("money", 0.0)) + 5.0; r["score"] = maxi(int(r.get("score", 0)), 1)
		"pneu", "massa": r["score"] = maxi(int(r.get("score", 0)), 2)
		"goleiro": r["defesas"] = maxi(int(r.get("defesas", 0)), 3); r["score"] = r["defesas"]
		"truco":
			var p: Array = (r.get("pts", [0, 0]) as Array).duplicate()
			if p.size() == 2 and int(p[0]) <= int(p[1]): p[0] = int(p[1]) + 1
			r["pts"] = p
	return r

const SEM := ["moeda", "bingo", "buzios", "chefe_beto", "lupa"]      # sorte pura e chefe final: poder não resolve
static func depois(M, mk: String, r: Dictionary) -> Dictionary:
	var pid: String = GS.current
	if not ativo() or not perdeu(r): return r
	if pid == "tonhao" and not mk in SEM and await oferece(M, pid): return remenda(mk, r)
	enche(M, pid, 45)
	return r

# ------------------------------------------------------------------ o botão gigante
class Aperta extends Control:
	signal fim(ok: bool)
	const TEMPO := 3.2
	var pid := "adilson"
	var t := 0.0
	var acabou := false
	var _f: Font
	var _r: Texture2D
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP; z_index = 60
		_f = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
		var c := "res://assets/portraits/emo/%s_susto.png" % pid
		_r = load(c if ResourceLoader.exists(c) else "res://assets/portraits/%s.png" % pid)
		Sfx.play("meme_scratch", -4); grab_focus.call_deferred(); focus_mode = Control.FOCUS_ALL
	func _process(d: float) -> void:
		t += d; queue_redraw()
		if t >= TEMPO and not acabou: acabou = true; fim.emit(false)
	func _sai(ok: bool) -> void:
		if acabou or t < 0.35: return      # toque que fechou o balão não aperta o botão sem querer
		acabou = true; fim.emit(ok)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: accept_event(); _sai(true)
	func _unhandled_input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_interact"): get_viewport().set_input_as_handled(); _sai(true)
	func _draw() -> void:
		var W := size.x; var H := size.y; var p: Dictionary = Poderes.P[pid]; var cor := Color(String(p["cor"]))
		var ab := clampf(t / 0.15, 0, 1)
		draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.03, 0.02, 0.72 * ab))
		for i in 14:      # raios girando atrás do botão
			var a := TAU * i / 14.0 + t * 0.7; var c := Vector2(W * 0.6, H * 0.5)
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * W, c + Vector2.from_angle(a + 0.2) * W]), Color(cor, 0.16 * ab))
		var tr := Vector2(sin(t * 47.0), cos(t * 39.0)) * 2.0
		var rh := H * 0.86; draw_texture_rect(_r, Rect2(Vector2(lerpf(-rh, W * 0.02, ab), H - rh) + tr, Vector2(rh, rh)), false)
		var bc := Vector2(W * 0.62, H * 0.55); var k := 1.0 + 0.05 * sin(t * 12.0)
		var bw := minf(330.0, W * 0.46) * k; var bh := 96.0 * k; var r := Rect2(bc - Vector2(bw, bh) / 2.0, Vector2(bw, bh))
		var st := StyleBoxFlat.new(); st.bg_color = Color("2a130a"); st.set_corner_radius_all(22); draw_style_box(st, Rect2(r.position + Vector2(0, 8), r.size).grow(5))
		var s2 := StyleBoxFlat.new(); s2.bg_color = cor; s2.set_corner_radius_all(18); s2.border_color = cor.lightened(0.45); s2.border_width_top = 5; draw_style_box(s2, r)
		_txt(String(p["n"]) + "!", bc + Vector2(0, 11), 34, Color.WHITE, bw - 24)
		_txt(String(p["chama"]), Vector2(bc.x, r.position.y - 26), 19, UiTheme.YELLOW, W * 0.6)
		var sob := clampf(1.0 - t / TEMPO, 0, 1); var br := Rect2(r.position.x, r.end.y + 20, r.size.x, 9)
		draw_rect(br.grow(3), Color("2a130a")); draw_rect(Rect2(br.position, Vector2(br.size.x * sob, br.size.y)), UiTheme.YELLOW if sob > 0.35 else UiTheme.RED)
	func _txt(s: String, c: Vector2, fs: int, col: Color, larg: float) -> void:
		fs = MgUi.cabe(s, larg, fs); var w := _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(_f, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0, 0, 0, 0.9))
		draw_string(_f, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

# ------------------------------------------------------------------ OLHAR DE DONO: botão pequeno na beirada, dentro do minigame
class Olho extends Control:
	const DUR := 5.0
	const LENTO := 0.4
	var M
	var usando := 0.0
	var gasto := false
	var t := 0.0
	var _ant := 0
	var _f: Font
	var _r: Texture2D
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; z_index = 40; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		process_mode = Node.PROCESS_MODE_ALWAYS
		_f = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
		_r = load("res://assets/portraits/osvaldo.png"); _ant = Time.get_ticks_msec()
	func _c() -> Vector2: return Vector2(size.x - 34, size.y * 0.40)
	func _input(e: InputEvent) -> void:
		if gasto: return
		var p := Vector2.INF
		if e is InputEventScreenTouch and e.pressed: p = e.position
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: p = e.position
		elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_Q: p = _c()
		if p.distance_to(_c()) < 32.0: get_viewport().set_input_as_handled(); usa()
	func usa() -> void:
		if gasto: return
		gasto = true; usando = DUR; Poderes.gasta("osvaldo")
		Impacto.base = LENTO; Engine.time_scale = LENTO
		Sfx.play("meme_grilo", 0); Sfx.volume_musica_baixa(true); Input.vibrate_handheld(80)
	func _process(_d: float) -> void:
		var agora := Time.get_ticks_msec(); var d := minf(0.1, (agora - _ant) / 1000.0); _ant = agora      # relógio de verdade: não anda devagar junto
		t += d
		if usando > 0.0:
			usando -= d
			if usando <= 0.0: _volta()
		queue_redraw()
	func _volta() -> void:
		usando = 0.0; Impacto.base = 1.0; Engine.time_scale = 1.0; Sfx.volume_musica_baixa(false)
	func _exit_tree() -> void:
		if usando > 0.0: _volta()
	func _draw() -> void:
		var W := size.x; var H := size.y
		if usando > 0.0:
			var k := clampf(minf((DUR - usando) / 0.15, (1.0 - (DUR - usando)) / 0.2), 0, 1)      # os olhos passam em 1 s: não pode tapar o pedido
			draw_rect(Rect2(0, 0, W, H), Color(0.12, 0.08, 0.03, 0.16))
			var fh := H * 0.2 * k      # os olhos dele cobrem o alto da tela, como em duelo de faroeste
			var lg := H * 1.18; draw_rect(Rect2(0, 0, W, fh), Color("1a0d08")); draw_texture_rect_region(_r, Rect2((W - lg) / 2.0, 0, lg, fh), Rect2(96, 67.8 - 7.8 * k, 88, 15.0 * k), Color(1, 0.95, 0.85))
			if k > 0.0: draw_rect(Rect2(0, fh, W, 4), Color("2a130a")); _txt("SILÊNCIO!", Vector2(W / 2, fh + 26), 22, UiTheme.YELLOW)
			for lado in 2: draw_rect(Rect2(0 if lado == 0 else W - 7, H * (1.0 - usando / DUR), 7, H * usando / DUR), UiTheme.YELLOW)      # quanto falta, nas beiradas
		if gasto: return
		var c := _c(); var pu := 1.0 + 0.06 * sin(t * 6.0)
		draw_circle(c + Vector2(0, 3), 25 * pu, Color(0, 0, 0, 0.5)); draw_circle(c, 25 * pu, Color("2a130a")); draw_circle(c, 22 * pu, Color("8a5a1e"))
		draw_arc(c, 22 * pu, PI * 1.1, PI * 1.9, 16, Color("ffd86b"), 2.5, true)
		var ol := PackedVector2Array()
		for i in 17: ol.append(c + Vector2(cos(PI + PI * i / 16.0) * 15, sin(PI + PI * i / 16.0) * 8 - 1))
		for i in 17: ol.append(c + Vector2(cos(PI * i / 16.0) * 15, sin(PI * i / 16.0) * 8 - 1))
		draw_colored_polygon(ol, Color("fff3d8")); draw_circle(c + Vector2(3.0 * sin(t * 1.7), -1), 6, Color("3a2012")); draw_circle(c + Vector2(3.0 * sin(t * 1.7) + 2, -3), 1.8, Color.WHITE)
		draw_line(c + Vector2(-16, -14), c + Vector2(14, -9), Color("d8d0c4"), 5.0)      # a sobrancelha de sempre
		Pc.tecla(self, c - Vector2(0, 32), "Q")
	func _txt(s: String, c: Vector2, fs: int, col: Color) -> void:
		var w := _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(_f, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.9)); draw_string(_f, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

static func poe_olho(M, mg: Control, mk: String) -> void:
	if not ativo() or GS.current != "osvaldo" or not cheio("osvaldo") or mk in SEM or mk == "truco": return
	if M.auto or M.demo: return
	var o := Olho.new(); o.M = M; mg.add_child(o)
