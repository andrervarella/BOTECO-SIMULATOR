extends Control
## Pênalti de várzea (21/12, chute de dedo): DESLIZA o dedo na bola em direção ao gol.
## Direção do deslize = canto; velocidade = altura (rápido demais vai no telhado da Dona Cotinha);
## deslize em curva = bola com efeito (o goleiro alcança menos). Teclado: E/Enter chuta com a mira que balança.
## O goleiro adversário chuta um canto. Time forte (forca) deixa o goleiro mais lento.

signal finished(result: Dictionary)

## Tonelada, o goleiro do Real Matismo (224x144): 0 provocando, 1 voando de lado, 2 pulando, 3 levou gol, 4 tirando onda
const GOLEIRO := "res://assets/ui/minigames/tonelada_gol.png"
const ZOA_GOL := ["'Chora, Tonelada! Vai buscar no fundo!'", "'Esse goleiro é patrocinado pela padaria!'", "'Gol! Paga a gelada, Matismo!'", "'O Tonelada pulou e o chão reclamou!'"]
const ZOA_ERRO := ["'Ô perna de pau, o gol é o da frente!'", "'Minha vó bate melhor de chinelo!'", "'Devolve a chuteira que tu alugou!'", "'Chutou igual quem paga fiado: torto!'"]
var zoa := ""

var total := 5
var need := 3
var forca := 0
var kick := 0
var gols := 0
var fase := "chute"     # chute | voo | fim
var t := 0.0
var mx := 0.5
var my := 0.5
var kx := 0.5           # onde o goleiro pulou
var ball := 0.0         # 0..1 animação do chute
var msg := "Desliza o dedo na bola, pro gol!"
var msg_col := Color.WHITE
var marcou := false
var done := false
var autoplay := false
var _auto_t := 0.0
var seq := 0
var seq_t := 9.0
var _font: Font
var campo := Campo.new()      # cenário vivo, o mesmo do Genivaldo no gol
var _tp := 0.0           # relógio
var _vt := 0.0           # tempo desde o chute
var _giro := 0.0
var _bp := Vector2.ZERO  # bola depois do lance (px da imagem)
var _bv := Vector2.ZERO
var _bchao := 246.0
var _onde := ""          # gol | defesa | fora
var _gk: Texture2D
var placar: Array = []

func _init(p_forca: int, p_total := 5, p_need := 3) -> void:
	forca = p_forca; total = p_total; need = p_need

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(GOLEIRO): _gk = load(GOLEIRO)

func _vel() -> float:
	return 1.25 + 0.14 * kick + 0.12 * float(GS.f("mg_handicap", 0.0))

func _process(delta: float) -> void:
	_shk = maxf(0.0, _shk - delta * 4.0)
	seq_t += delta; _tp += delta; campo.passo(delta)
	if fase != "chute": _vt += delta
	if fase == "voo": _giro += delta * (20.0 + 14.0 * absf(efeito))
	elif fase == "fim" and _onde != "":
		_bv.y += 620.0 * delta; _bp += _bv * delta; _giro += _bv.x * delta * 0.1
		if _bp.y > _bchao and _bv.y > 0.0: _bp.y = _bchao; _bv = Vector2(_bv.x * 0.6, -_bv.y * 0.42)
	if fase == "chute":
		t += delta * _vel()
		if autoplay:
			_auto_t += delta
			if _auto_t > 0.7 and randf() < 0.06:
				_auto_t = 0.0
				_chuta(randf_range(0.05, 0.95), randf_range(0.1, 0.95), randf_range(-0.6, 0.6))
	elif fase == "voo":
		ball = minf(1.0, ball + delta * 2.4)
		if ball >= 1.0: _resolve()
	queue_redraw()

var _rastro: PackedVector2Array = []
var _rastro_t0 := 0
var _arrastando := false
var efeito := 0.0        # -1..1: curva do deslize
var _g := Rect2()        # gol na tela (do último desenho)
var _b0 := Vector2.ZERO  # bola parada na marca

func _gui_input(e: InputEvent) -> void:
	if done or fase != "chute":
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_arrastando = true; _rastro = PackedVector2Array([e.position]); _rastro_t0 = Time.get_ticks_msec()
		elif _arrastando:
			_arrastando = false
			_rastro.append(e.position)
			_le_deslize()
		accept_event()
	elif e is InputEventMouseMotion and _arrastando:
		_rastro.append(e.position)
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		if fase == "chute" and not done: _chuta(0.5 - 0.5 * cos(t * PI), 0.5, 0.0)
		get_viewport().set_input_as_handled()

## Lê o deslize: pra onde foi (canto), quão rápido (altura) e quanto curvou (efeito).
func _le_deslize() -> void:
	if _rastro.size() < 2: return
	var a := _rastro[0]; var b := _rastro[_rastro.size() - 1]
	var v := b - a
	if v.y > -30.0 or v.length() < 40.0:
		msg = "Desliza PRA CIMA, na direção do gol!"; msg_col = UiTheme.YELLOW
		return
	var dt := maxf(0.04, (Time.get_ticks_msec() - _rastro_t0) / 1000.0)
	var vel := v.length() / dt / maxf(size.y, 1.0)          # telas por segundo
	# canto: a reta do deslize continuada até a linha do gol
	var dist := maxf(40.0, _b0.y - _g.get_center().y)
	var x_gol := _b0.x + v.x / -v.y * dist
	if _g.grow(12.0).has_point(b): x_gol = b.x      # soltou o dedo dentro do gol: é ali que ele quer
	var cx := (x_gol - _g.position.x) / maxf(_g.size.x, 1.0)
	# altura pela velocidade: devagar = rasteira, rápido = no ângulo, rápido demais = telhado
	var cy := clampf((vel - 0.7) / 3.0, 0.02, 1.15)
	# curva: o meio do rastro saiu da reta
	var meio := _rastro[_rastro.size() / 2]
	var n := Vector2(-v.y, v.x).normalized()
	var cv := clampf((meio - a).dot(n) / maxf(v.length(), 1.0) * 4.0, -1.0, 1.0)
	_chuta(cx, cy, cv)

func _chuta(cx: float, cy: float, cv: float) -> void:
	if done or fase != "chute": return
	efeito = cv
	mx = clampf(cx + 0.08 * cv, -0.1, 1.1); my = cy
	if true:
		fase = "voo"; ball = 0.0; _vt = 0.0; _onde = ""; campo.sente("tenso")
			# goleiro escolhe um canto (ele "lê" um pouco o batedor quando o time é fraco)
		var leitura := clampf(0.30 - 0.05 * forca, 0.05, 0.30)
		kx = mx if randf() < leitura else [0.14, 0.5, 0.86][randi() % 3]
		Sfx.play("chute_gol", -3)
		_impacto(0.5)

func _resolve() -> void:
	var alcance := clampf(0.21 - 0.02 * forca + 0.02 * float(GS.f("mg_handicap", 0.0)), 0.1, 0.3)
	if my > 0.7: alcance *= 0.6      # bola alta no canto é mais difícil pro goleiro
	if absf(efeito) > 0.3: alcance *= 0.8   # bola com efeito engana o Tonelada
	marcou = false
	if my > 0.9:
		_onde = "fora"; _bv = Vector2(randf_range(-30, 30), -520.0); _bchao = 900.0
		msg = ["ISOLOU! Foi no telhado da Dona Cotinha!", "Mandou na lua! O Fiado foi buscar e não voltou."][randi() % 2]
	elif mx < 0.05 or mx > 0.95:
		_onde = "fora"; _bv = Vector2(-70.0 if mx < 0.5 else 70.0, -60.0); _bchao = 262.0
		msg = ["NA TRAVE! A trave entortou mais um pouco.", "Pra fora! Acertou o isopor do Cícero."][randi() % 2]
	elif absf(mx - kx) < alcance:
		_onde = "defesa"; _bv = Vector2(randf_range(50, 110) * (1.0 if mx > 0.5 else -1.0), -120.0); _bchao = 284.0
		msg = ["O Tonelada pegou! E nem tirou o palito da boca!", "Defendeu de barriga! Sem querer!"][randi() % 2]
	else:
		marcou = true; gols += 1
		_onde = "gol"; _bv = Vector2(0, 20); _bchao = 246.0
		seq += 1; seq_t = 0.0
		if seq >= 2: Sfx.play("combo", -6)
		msg = ["GOOOOL! É do Unidos do Fiado!", "GOL! A rede furou de novo!", "GOLAÇO! O Bira já tá narrando em três rádios!"][randi() % 3]
		if absf(efeito) > 0.3: msg = "GOL DE EFEITO! A bola fez a curva e o Tonelada ficou olhando!"
	_bp = _alvo(); campo.sente("festa" if marcou else "triste")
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
	campo.sente("torce"); _onde = ""; zoa = ""
	fase = "chute"; t = randf() * 2.0; ball = 0.0; efeito = 0.0; _rastro = PackedVector2Array()
	msg = "Cobrança %d de %d. Desliza o dedo na bola!" % [kick + 1, total]; msg_col = Color.WHITE

func _alvo() -> Vector2: return Campo.GOL.position + Campo.GOL.size * Vector2(mx, 1.0 - (clampf(my, 0.04, 0.9) if my <= 0.9 else 1.12 + (my - 0.9) * 0.4))
func onde_onomato() -> Vector2: return Vector2(-1, -1)

func _draw() -> void:
	var W := size.x; var H := size.y
	campo.prepara(W, H)
	if _shk > 0.0: campo.off += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shk * 6.0
	_g = campo.gol(); _b0 = campo.p(Campo.MARCA)
	campo.desenha(self)
	if fase == "fim" and _onde == "gol": campo.rede(self, _alvo(), 1.0 - (_vt - 0.42) * 1.4); campo.bola(self, _bp, 7.5, _giro)      # lá dentro, atrás do goleiro
	_goleiro()
	# a bola na marca, no ar e depois do lance
	var b0 := Campo.MARCA
	if fase == "chute":
		if _arrastando and _rastro.size() > 1: draw_polyline(_rastro, Color(1, 0.9, 0.5, 0.75), 7.0, true)
		elif not done:      # dica: seta subindo da bola pro gol
			for i in 3:
				var u := fmod(t * 0.55 + i / 3.0, 1.0); var c := campo.p(b0.lerp(Vector2(344, 205), 0.18 + 0.8 * u)); var a := sin(u * PI)
				draw_polyline(PackedVector2Array([c + Vector2(-15, 10), c, c + Vector2(15, 10)]), Color(0.16, 0.08, 0.03, a * 0.8), 9.0, true)
				draw_polyline(PackedVector2Array([c + Vector2(-15, 10), c, c + Vector2(15, 10)]), Color(UiTheme.YELLOW, a), 5.0, true)
		campo.sombra(self, b0 + Vector2(0, 11), 12.0); campo.bola(self, b0, 12.0, _giro)
	elif fase == "voo":
		var al := _alvo()
		for i in range(4, -1, -1):      # rastro
			var f := maxf(0.0, ball - i * 0.045)
			var bp := b0.lerp(al, f)
			bp.y -= sin(f * PI) * 16.0; bp.x -= sin(f * PI) * efeito * 48.0
			if i > 0: draw_circle(campo.p(bp), lerpf(11.0, 6.0, f) * campo.k * (1.0 - i * 0.14), Color(1, 1, 1, 0.16)); continue
			campo.sombra(self, Vector2(bp.x, lerpf(b0.y + 11.0, 262.0, f)), lerpf(12.0, 7.0, f)); campo.bola(self, bp, lerpf(12.0, 7.5, f), _giro)
	elif _onde == "defesa" or (_onde == "fora" and (_bchao < 400.0 or _bv.y < 0.0)):      # a isolada some lá no alto
		if _onde == "defesa" or _bchao < 400.0: campo.sombra(self, Vector2(_bp.x, _bchao + 7.0), 8.0)
		campo.bola(self, _bp, 8.0 if _onde == "defesa" else maxf(3.0, 7.0 - (_vt - 0.42) * 3.0), _giro)
	if fase == "fim" and _vt < 1.5:
		var u2 := _vt - 0.42
		if _onde == "gol": MgUi.estouro(self, Vector2(W / 2, H * 0.27), "GOOOL!", 44, Color("2fb457"), u2, 1.1)
		elif _onde == "defesa": MgUi.estouro(self, campo.p(_alvo()) + Vector2(0, -30), "PAF!", 40, Color("ff9a1f"), u2, 0.8)
	MgUi.combo(self, Vector2(W * 0.14, H * 0.5), seq, seq_t)
	# placar
	MgUi.faixa(self, 0, 46, W)
	_text("PÊNALTI DE VÁRZEA  •  Unidos do Fiado", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	var px := W / 2 - total * 13.0
	for i in total:
		var c := Color(1, 1, 1, 0.25)
		if i < placar.size(): c = UiTheme.GREEN if placar[i] else UiTheme.RED
		draw_circle(Vector2(px + i * 26 + 13, 36), 7, c)
	_text("Precisa de %d" % need, Vector2(W - 70, 34), 16, UiTheme.CREAM)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)
	if zoa != "" and fase in ["voo", "fim"]: MgUi.balao(self, campo.p(Vector2(566, 190)), zoa, 220.0, 15)

## O Tonelada: provoca rebolando de um lado pro outro, voa no canto, pula, desaba ou tira onda.
func _goleiro() -> void:
	if _gk == null: return
	var ln := 0; var q := 0; var x := 0.5 + 0.07 * sin(_tp * 1.7); var sobe := 0.0; var esp := false
	var lado := kx - 0.5
	if fase == "chute":
		var c := fmod(_tp, 4.6)
		q = [0, 1, 2, 1][int(_tp * 7.0) % 4] if c < 3.0 else 4 + int(_tp * 6.0) % 5
		sobe = absf(sin(_tp * 7.0)) * 3.0
	else:
		x = 0.5
		if absf(lado) > 0.12:
			ln = 1; esp = lado < 0.0; q = mini(2 + int(_vt * 13.0), 8)
			x = lerpf(0.5, kx - 0.13 * signf(lado), ease(clampf(_vt / 0.42, 0.0, 1.0), 0.6))
			sobe = sin(clampf(_vt / 0.5, 0.0, 1.0) * PI) * (20.0 if my > 0.45 else 7.0)
		else:
			ln = 2; q = mini(1 + int(_vt * 12.0), 8); x = kx; sobe = sin(clampf(_vt / 0.55, 0.0, 1.0) * PI) * (24.0 if my > 0.5 else 5.0)
		if fase == "fim" and _vt > 1.0:
			ln = 3 if _onde == "gol" else 4; esp = false; sobe = 0.0
			q = mini(int((_vt - 1.0) * 13.0), 8) if _vt < 1.6 else (6 + int(_tp * 5.0) % 3 if ln == 3 else 3 + int(_tp * 7.0) % 6)
	var pe_i := Vector2(Campo.GOL.position.x + Campo.GOL.size.x * x, Campo.GOL.end.y + 4.0)
	campo.sombra(self, pe_i, 34.0 - sobe * 0.5)
	var s := Campo.GENTE_ESC * campo.k; var pe := campo.p(pe_i - Vector2(0, sobe))
	var r := Rect2(pe.x - 112.0 * s, pe.y - 140.0 * s, 224.0 * s, 144.0 * s)
	if esp: r.size.x = -r.size.x
	draw_texture_rect_region(_gk, r, Rect2(q * 224, ln * 144, 224, 144))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Impacto (aprendizados 1.3): pausa curtinha no tempo do jogo + tremida do painel do minigame.
var _shk := 0.0
func _impacto(forca: float) -> void:
	_shk = maxf(_shk, 0.6 * forca)
	Impacto.hit_stop(get_tree(), 0.035 * forca)
