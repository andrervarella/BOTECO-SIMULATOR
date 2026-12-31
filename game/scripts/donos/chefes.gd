extends RefCounted
class_name Chefes
## DONOS DO PEDAÇO (31/12/2026): quatro sujeitos com entrada, nome na tela, música própria e um ponto fraco que se descobre jogando.
const C := {
	"expedito": {"n": "EXPEDITO", "t": "O repórter que cobra ao vivo", "fr": "Notícia melhor que a dívida.", "arte": "res://assets/ui/minigames/cobrador/reporter.png", "q": 8, "cel": Vector2(192, 192), "cor": "2f78a8", "item": "Microfone do Expedito"},
	"moreira": {"n": "SARGENTO MOREIRA", "t": "Trinta anos sem perder uma pensão", "fr": "Cafezinho passado na hora.", "arte": "res://assets/ui/minigames/pensao_moreira.png", "q": 9, "cel": Vector2(144, 144), "cor": "5c7690", "item": "Quepe do Sargento"},
	"brutao": {"n": "BRUTÃO", "t": "Segurança, namorado e parede", "fr": "Ciúme. Principalmente do Naldo.", "arte": "res://assets/ui/minigames/fuga_brutao_v3.png", "q": 9, "cel": Vector2(176, 144), "cor": "a8322a", "item": "Óculos do Brutão"},
	"beto": {"n": "BETO DO ROLO", "t": "Vinte e oito anos esperando", "fr": "Quem conhece a história dele.", "arte": "res://assets/ui/minigames/bancada/beto.png", "q": 9, "cel": Vector2(224, 224), "cor": "3f6f3a", "item": ""},
}
static func venceu(id: String) -> bool: return bool(GS.f("dono_v_" + id, false))
static func sabe(id: String) -> bool: return bool(GS.f("dono_f_" + id, false))
static func quantos() -> int: return C.keys().filter(func(k: String) -> bool: return venceu(k)).size()
static func descobriu(id: String) -> void: GS.setf("dono_f_" + id, true)

static func entrada(M, id: String) -> void:
	GS.setf("dono_visto_" + id, true)
	if M.auto: print("  DONO DO PEDAÇO: ", C[id]["n"]); return
	M.state = "busy"; M.touch.release_all(); M.clima("tensao")
	Sfx.theme(""); Sfx.music("dono_pedaco")
	var e := Entrada.new(); e.d = C[id]; M.overlay.add_child(e)
	Sfx.play("meme_boom", -2)
	await e.fim
	e.queue_free()

static func sai(M) -> void:
	M.clima("")
	if not M.auto: Sfx.music(M.bar_music() if M.map_id == "bar" else ("oficina" if M.map_id == "oficina" else "rua"))

## Chame depois do desfecho.
static func vence(M, id: String, pid: String) -> void:
	if venceu(id): return
	GS.setf("dono_v_" + id, true)
	if not M.auto: M._banner("DONO DO PEDAÇO %d DE 4" % quantos(), "%s CAIU!" % C[id]["n"])
	if String(C[id]["item"]) != "":
		if not M.auto: await M.wait(1.6)
		Itens.ganha(M, pid, C[id]["item"])

class Entrada extends Control:
	signal fim
	const DUR := 3.4
	var d := {}
	var t := 0.0
	var ok := false
	var _tx: Texture2D
	var _f: Font
	var _bateu := false
	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP; z_index = 60; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tx = load(d["arte"]); _f = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	func _process(dt: float) -> void:
		t += dt; queue_redraw()
		if t > 0.75 and not _bateu: _bateu = true; Sfx.play("soco_mesa", -2); Input.vibrate_handheld(60)
		if t >= DUR: _sai()
	func _sai() -> void:
		if not ok: ok = true; fim.emit()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: accept_event(); if t > 0.9: _sai()
	func _unhandled_input(e: InputEvent) -> void:
		if t > 0.9 and (e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_interact")): get_viewport().set_input_as_handled(); _sai()
	func _draw() -> void:
		var W := size.x; var H := size.y; var cor := Color(String(d["cor"])); var a := clampf(t / 0.2, 0, 1); var s := clampf((DUR - t) / 0.25, 0, 1)
		draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.02, 0.02, 0.9 * a * s))
		var y0 := H * 0.5 - H * 0.29 * a * s; var y1 := H * 0.5 + H * 0.29 * a * s      # faixa que rasga a tela
		draw_colored_polygon(PackedVector2Array([Vector2(0, y0 + 18), Vector2(W, y0 - 18), Vector2(W, y1 - 18), Vector2(0, y1 + 18)]), cor.darkened(0.35))
		for i in 16:
			var x := fposmod(i * W / 8.0 - t * 900.0 * (1.0 + (i % 3) * 0.3), W * 1.3) - W * 0.15; var y := lerpf(y0, y1, fposmod(i * 0.37, 1.0))
			draw_line(Vector2(x, y), Vector2(x + 90, y - 4), Color(1, 1, 1, 0.13 * s), 3.0)
		var cel: Vector2 = d["cel"]; var bh := H * 0.86; var k := bh / cel.y; var vem := 1.0 - pow(1.0 - clampf(t / 0.5, 0, 1), 3)
		var q := (1 + int(t * 9.0) % (int(d["q"]) - 1)) if t < 0.5 else (0 if int(d["q"]) != 9 or cel.x != 224 else int(t * 7.0) % 9)
		var px := lerpf(-cel.x * k, W * 0.23 - cel.x * k * 0.5, vem) + (sin(t * 60.0) * 4.0 if t > 0.75 and t < 1.0 else 0.0)
		draw_texture_rect_region(_tx, Rect2(px + 8, H * 0.97 - bh + 6, cel.x * k, bh), Rect2(q * cel.x, 0, cel.x, cel.y), Color(0, 0, 0, 0.45 * s))
		draw_texture_rect_region(_tx, Rect2(px, H * 0.97 - bh, cel.x * k, bh), Rect2(q * cel.x, 0, cel.x, cel.y), Color(1, 1, 1, s))
		if t > 0.55:
			var z := lerpf(2.4, 1.0, clampf((t - 0.55) / 0.2, 0, 1)); var cx := W * 0.67
			_txt("DONO DO PEDAÇO", Vector2(cx, H * 0.36), 20, UiTheme.CREAM, W * 0.5, s)
			_txt(String(d["n"]), Vector2(cx, H * 0.54), int(54 * z), UiTheme.YELLOW, W * 0.56 * z, s)
			if t > 1.0: _txt(String(d["t"]), Vector2(cx, H * 0.64), 20, Color.WHITE, W * 0.54, s)
	func _txt(x: String, c: Vector2, fs: int, col: Color, larg: float, al: float) -> void:
		fs = MgUi.cabe(x, larg, fs); var w := _f.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(_f, c - Vector2(w / 2, 0), x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, Color(0, 0, 0, 0.9 * al)); draw_string(_f, c - Vector2(w / 2, 0), x, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, al))
