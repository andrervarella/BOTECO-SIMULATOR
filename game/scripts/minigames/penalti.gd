extends Control
## Pênalti de várzea: dois toques por cobrança. 1º trava o LADO (mira vai e volta no gol),
## 2º trava a ALTURA (barra sobe e desce; alto demais vai no telhado da Dona Cotinha).
## O goleiro adversário chuta um canto. Time forte (forca) deixa o goleiro mais lento.

signal finished(result: Dictionary)

const BG := "res://assets/ui/cenas/campo_varzea.png"
const GOLEIRO := "res://assets/chars/goleiro_matismo.png"   # Tonelada, o goleiro do Real Matismo (sprite próprio, 64x64)
const ZOA_GOL := ["'Chora, Tonelada! Vai buscar no fundo!'", "'Esse goleiro é patrocinado pela padaria!'", "'Gol! Paga a gelada, Matismo!'", "'O Tonelada pulou e o chão reclamou!'"]
const ZOA_ERRO := ["'Ô perna de pau, o gol é o da frente!'", "'Minha vó bate melhor de chinelo!'", "'Devolve a chuteira que tu alugou!'", "'Chutou igual quem paga fiado: torto!'"]
var zoa := ""

var total := 5
var need := 3
var forca := 0
var kick := 0
var gols := 0
var fase := "lado"      # lado | altura | voo | fim
var t := 0.0
var mx := 0.5
var my := 0.5
var kx := 0.5           # onde o goleiro pulou
var ball := 0.0         # 0..1 animação do chute
var msg := "Toque pra travar o LADO do chute!"
var msg_col := Color.WHITE
var marcou := false
var done := false
var autoplay := false
var _auto_t := 0.0
var seq := 0
var seq_t := 9.0
var _font: Font
var _bg: Texture2D
var _gk: Texture2D
var placar: Array = []

func _init(p_forca: int, p_total := 5, p_need := 3) -> void:
	forca = p_forca; total = p_total; need = p_need

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(BG): _bg = load(BG)
	if ResourceLoader.exists(GOLEIRO): _gk = load(GOLEIRO)

func _vel() -> float:
	return 1.25 + 0.14 * kick + 0.12 * float(GS.f("mg_handicap", 0.0))

func _process(delta: float) -> void:
	_shk = maxf(0.0, _shk - delta * 4.0)
	seq_t += delta
	if fase == "lado" or fase == "altura":
		t += delta * _vel()
		var p := 0.5 - 0.5 * cos(t * PI)
		if fase == "lado": mx = p
		else: my = p
		if autoplay:
			_auto_t += delta
			if _auto_t > 0.7 and randf() < 0.06:
				_auto_t = 0.0; _tap()
	elif fase == "voo":
		ball = minf(1.0, ball + delta * 2.4)
		if ball >= 1.0: _resolve()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_tap(); accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_tap(); get_viewport().set_input_as_handled()

func _tap() -> void:
	if done: return
	if fase == "lado":
		fase = "altura"; t = randf() * 2.0
		msg = "Agora a ALTURA! Alto demais vai no telhado!"; msg_col = UiTheme.YELLOW
	elif fase == "altura":
		fase = "voo"; ball = 0.0
			# goleiro escolhe um canto (ele "lê" um pouco o batedor quando o time é fraco)
		var leitura := clampf(0.30 - 0.05 * forca, 0.05, 0.30)
		kx = mx if randf() < leitura else [0.14, 0.5, 0.86][randi() % 3]
		Sfx.play("chute_gol", -3)
		_impacto(0.5)

func _resolve() -> void:
	var alcance := clampf(0.21 - 0.02 * forca + 0.02 * float(GS.f("mg_handicap", 0.0)), 0.1, 0.3)
	if my > 0.7: alcance *= 0.6      # bola alta no canto é mais difícil pro goleiro
	marcou = false
	if my > 0.9:
		msg = ["ISOLOU! Foi no telhado da Dona Cotinha!", "Mandou na lua! O Fiado foi buscar e não voltou."][randi() % 2]
	elif mx < 0.05 or mx > 0.95:
		msg = ["NA TRAVE! A trave entortou mais um pouco.", "Pra fora! Acertou o isopor do Cícero."][randi() % 2]
	elif absf(mx - kx) < alcance:
		msg = ["O Tonelada pegou! E nem tirou o palito da boca!", "Defendeu de barriga! Sem querer!"][randi() % 2]
	else:
		marcou = true; gols += 1
		seq += 1; seq_t = 0.0
		if seq >= 2: Sfx.play("combo", -6)
		msg = ["GOOOOL! É do Unidos do Fiado!", "GOL! A rede furou de novo!", "GOLAÇO! O Bira já tá narrando em três rádios!"][randi() % 3]
	msg_col = UiTheme.GREEN if marcou else UiTheme.RED
	zoa = (ZOA_GOL if marcou else ZOA_ERRO)[randi() % 4]
	if not marcou: seq = 0
	if marcou: Sfx.play("torcida_gol", -2); _impacto(1.0)
	else: Sfx.play("torcida_uuh", -2)
	placar.append(marcou)
	kick += 1
	fase = "fim"
	await get_tree().create_timer(1.5).timeout
	var faltam := total - kick
	if kick >= total or gols >= need or gols + faltam < need:
		done = true
		msg = "Fim da disputa: %d gols!" % gols; msg_col = UiTheme.YELLOW
		await get_tree().create_timer(1.1).timeout
		finished.emit({"gols": gols, "win": gols >= need, "score": gols})
		return
	fase = "lado"; t = randf() * 2.0; ball = 0.0
	msg = "Cobrança %d de %d. Toque pra travar o LADO!" % [kick + 1, total]; msg_col = Color.WHITE

func _draw() -> void:
	if _shk > 0.0: draw_set_transform(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shk * 6.0)
	else: draw_set_transform(Vector2.ZERO)
	var W := size.x; var H := size.y
	var gw := minf(W * 0.56, 520.0); var gh := gw * 0.36
	var g := Rect2((W - gw) / 2, H * 0.2, gw, gh)
	if _bg:
		# o gol da arte fica em (217,130)-(477,255) numa imagem de 688x384: a mira casa com ele
		var cv: Array = MgUi.cover(self, _bg, W, H)
		var k0: float = cv[0]; var off: Vector2 = cv[1]
		g = Rect2(off + Vector2(221, 136) * k0, Vector2(252, 118) * k0)
		gw = g.size.x; gh = g.size.y
	else:
		draw_rect(Rect2(0, 0, W, H), Color("6b4a2e"))
		draw_rect(g, Color(0, 0, 0, 0.28))
		draw_rect(Rect2(g.position.x - 6, g.position.y - 6, 6, gh + 6), Color("e8e0d0"))
		draw_rect(Rect2(g.end.x, g.position.y - 6, 6, gh + 6), Color("e8e0d0"))
		draw_rect(Rect2(g.position.x - 6, g.position.y - 6, gw + 12, 6), Color("e8e0d0"))
	# goleiro
	var gx := 0.5
	if fase == "voo": gx = lerpf(0.5, kx, ball)
	elif fase == "fim": gx = kx
	var gp := Vector2(g.position.x + gw * gx, g.end.y)
	if _gk:
		var k := gh / 64.0 * 0.95
		draw_texture_rect_region(_gk, Rect2(gp.x - 32 * k, gp.y - 62 * k, 64 * k, 64 * k), Rect2(0, 0, 64, 64))
	else:
		draw_rect(Rect2(gp.x - 14, gp.y - 60, 28, 60), Color("3a6ea8"))
	# mira
	var alvo := Vector2(g.position.x + gw * mx, g.end.y - gh * clampf(my, 0.0, 1.15))
	if fase == "lado":
		draw_line(Vector2(alvo.x, g.position.y - 14), Vector2(alvo.x, g.end.y + 6), UiTheme.YELLOW, 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(alvo.x - 9, g.position.y - 22), Vector2(alvo.x + 9, g.position.y - 22), Vector2(alvo.x, g.position.y - 10)]), UiTheme.YELLOW)
	elif fase == "altura":
		draw_line(Vector2(alvo.x, g.position.y - 14), Vector2(alvo.x, g.end.y + 6), Color(UiTheme.YELLOW, 0.5), 2.0)
		draw_arc(alvo, 13, 0, TAU, 24, UiTheme.YELLOW, 3.0, true)
		draw_line(alvo - Vector2(18, 0), alvo + Vector2(18, 0), UiTheme.YELLOW, 2.0)
		draw_line(alvo - Vector2(0, 18), alvo + Vector2(0, 18), UiTheme.YELLOW, 2.0)
		# barra de altura
		var bx := g.end.x + 26; var bh := gh * 1.15
		draw_rect(Rect2(bx, g.end.y - bh, 16, bh), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(bx, g.end.y - bh, 16, bh * 0.13), Color(UiTheme.RED, 0.85))
		draw_rect(Rect2(bx, g.end.y - gh * my - 3, 16, 6), UiTheme.YELLOW)
		draw_rect(Rect2(bx, g.end.y - bh, 16, bh), UiTheme.CREAM, false, 2.0)
	# bola
	var b0 := Vector2(g.get_center().x, H * 0.86)
	var bp := b0
	var br := 15.0
	if fase == "voo" or fase == "fim":
		var f := ball if fase == "voo" else 1.0
		bp = b0.lerp(alvo, f); br = lerpf(15.0, 7.0, f)
		bp.y -= sin(f * PI) * 26.0
	draw_circle(bp + Vector2(2, 3), br, Color(0, 0, 0, 0.4))
	draw_circle(bp, br, Color("f4f0e6"))
	draw_arc(bp, br, 0, TAU, 20, Color("2a2a2a"), 2.0, true)
	draw_circle(bp, br * 0.32, Color("2a2a2a"))
	MgUi.combo(self, Vector2(W * 0.14, H * 0.5), seq, seq_t)
	# placar
	MgUi.faixa(self, 0, 46, W)
	_text("PÊNALTI DE VÁRZEA  •  Unidos do Fiado", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	var px := W / 2 - total * 13.0
	for i in total:
		var c := Color(1, 1, 1, 0.25)
		if i < placar.size(): c = UiTheme.GREEN if placar[i] else UiTheme.RED
		draw_circle(Vector2(px + i * 26 + 13, 36), 7, c)
	_text("Precisa de %d" % need, Vector2(W - 70, 36), 11, UiTheme.CREAM)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)
	if zoa != "" and fase in ["voo", "fim"]: MgUi.balao(self, Vector2(W * 0.84, H * 0.52), "TORCIDA: " + zoa, 230.0, 12)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Impacto (aprendizados 1.3): pausa curtinha no tempo do jogo + tremida do painel do minigame.
var _shk := 0.0
func _impacto(forca: float) -> void:
	_shk = maxf(_shk, 0.6 * forca)
	Impacto.hit_stop(get_tree(), 0.035 * forca)
