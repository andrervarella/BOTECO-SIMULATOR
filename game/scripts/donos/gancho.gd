extends RefCounted
class_name Gancho
## GANCHO DO FIM DO DIA (31/12/2026): três segundos de "amanhã tem". Batida na porta, silhueta e uma frase só.
const G := {
	2: [["naldo"], "Amanhã a luz acaba.", "E alguém vai cantar no escuro."],
	3: [["expedito", "moreira"], "Amanhã vem cobrança.", "De manhã, a geladeira. De noite, a pensão."],
	4: [["delrey"], "Amanhã o Del Rey vai passear.", "Sem você."],
	5: [["brutao"], "Amanhã tem baile.", "E a Sandra tem namorado."],
	6: [["beto"], "Amanhã, oito da noite.", "Ele espera desde 1998."]}
const ARTE := {"naldo": ["res://assets/ui/minigames/briga_naldo.png", 176, 144], "delrey": ["res://assets/props/delrey.png", 0, 0]}

static func mostra(M, d: int) -> void:
	if not G.has(d): return
	var g: Array = G[d]
	if d == 5 and int(GS.f("brutao_visto", 0)) > 0: g = [["naldo"], "Amanhã tem baile.", "O Naldo prometeu cantar. É ameaça."]
	if M.auto: print("  GANCHO: ", g[1], " ", g[2]); return
	M.state = "busy"
	var t := Tela.new(); t.g = g; M.overlay.add_child(t); Sfx.play("batida_porta", 0)
	await t.fim
	t.queue_free()

class Tela extends Control:
	signal fim
	var g := []
	var t := 0.0
	var ok := false
	var _f: Font
	var _tx := {}      # segura as texturas: solta no meio do desenho vira retângulo preto
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP; z_index = 60; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_f = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	func _process(d: float) -> void:
		t += d; queue_redraw()
		if t > 5.0: _sai()
	func _sai() -> void:
		if not ok and t > 1.6: ok = true; fim.emit()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: accept_event(); _sai()
	func _unhandled_input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_interact"): get_viewport().set_input_as_handled(); _sai()
	func _draw() -> void:
		var W := size.x; var H := size.y; var ab := clampf((t - 0.5) / 1.1, 0, 1); ab = ab * ab * (3 - 2 * ab)
		draw_rect(Rect2(0, 0, W, H), Color("0b0706"))
		# a porta do bar abre e a luz da rua recorta quem chega
		var c := Vector2(W * 0.5, H * 0.44); var pw := H * 0.62 * ab * (1.35 if g[0].size() > 1 or g[0][0] == "delrey" else 1.0); var ph := H * 0.72
		if ab > 0.0:
			draw_rect(Rect2(c.x - pw / 2, c.y - ph / 2, pw, ph), Color("f0a848"))
			draw_rect(Rect2(c.x - pw / 2, c.y - ph / 2, pw, ph * 0.35), Color("ffcf78", 0.6))
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - pw / 2, c.y + ph / 2), Vector2(c.x + pw / 2, c.y + ph / 2), Vector2(c.x + pw * 1.1, H), Vector2(c.x - pw * 1.1, H)]), Color(0.94, 0.62, 0.25, 0.28))
			var n: int = g[0].size()
			for i in n: _vulto(g[0][i], Vector2(c.x + (i - (n - 1) / 2.0) * pw * 0.44, c.y + ph / 2 + 2), ph * 0.88, clampf((t - 0.9) / 0.4, 0, 1))
			for s in [-1.0, 1.0]: draw_rect(Rect2(c.x + s * pw / 2 - (14.0 if s < 0 else 0.0), c.y - ph / 2, 14, ph), Color("3a2012"))
		if t > 1.3: _txt(String(g[1]), Vector2(W / 2, H * 0.89), 30, UiTheme.YELLOW, clampf((t - 1.3) / 0.3, 0, 1))
		if t > 2.0: _txt(String(g[2]), Vector2(W / 2, H * 0.97), 19, UiTheme.CREAM, clampf((t - 2.0) / 0.3, 0, 1))
	func _vulto(q: String, pe: Vector2, alt: float, al: float) -> void:
		var a: Array = Gancho.ARTE.get(q, []); var tx: Texture2D; var r := Rect2()
		if not _tx.has(q): _tx[q] = load(Chefes.C[q]["arte"] if a.is_empty() else a[0])
		tx = _tx[q]
		if a.is_empty(): r = Rect2(Vector2.ZERO, Chefes.C[q]["cel"])
		else: r = Rect2(0, 0, a[1], a[2]) if int(a[1]) > 0 else Rect2(Vector2.ZERO, tx.get_size())
		if q == "delrey": alt *= 0.42
		var s := alt / r.size.y; draw_texture_rect_region(tx, Rect2(pe - Vector2(r.size.x * s / 2, alt), r.size * s), r, Color(0.05, 0.03, 0.03, al))
	func _txt(x: String, c: Vector2, fs: int, col: Color, al: float) -> void:
		var w := _f.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(_f, c - Vector2(w / 2, 0), x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0, 0, 0, 0.9 * al)); draw_string(_f, c - Vector2(w / 2, 0), x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, al))
