extends Control
## VASSOURADA (23/12/2026, 2ª versão): ação no salão do bar, com os bonecos do jogo.
## ARRASTE o dedo pra correr com o Osvaldo. Chegou perto, ele dá a vassourada sozinho e o Naldo voa
## pro lado contrário: o jogo é se posicionar pra mandar ele PORTA AFORA. Quanto mais embalado, mais longe ele voa.
## Uma novidade por rodada: 1ª salão vazio; 2ª ele volta e tem mesa no caminho; 3ª o Fiado passa correndo.
## No microfone ele canta; se terminar a música, o jogador perde.

signal finished(result: Dictionary)

const RODADAS := 3
const MUSICA := 20.0      # segundos cantando até acabar a música
const ALC := 50.0         # alcance da vassoura
const V_OSV := 235.0
# salão (coordenadas da imagem 688x384, sempre no pé do boneco)
const CHAO := Rect2(34, 152, 620, 184)
const PORTA := Vector2(565, 152)
const PORTA_M := 50.0     # meia largura do vão (a porta fica na parede de cima)
const PALCO := Vector2(66, 306)
const MESAS := [Vector2(270, 225), Vector2(425, 280)]
const PLATEIA := [["firmino", Vector2(178, 138)], ["genivaldo", Vector2(242, 138)], ["gumercindo", Vector2(306, 138)], ["zemaria", Vector2(462, 138)]]
const FALAS := {
	"naldo": {"vs_c1": "Ela levou o sofá, levou a televisão, só esqueceu de levar as prestação, uai!", "vs_c2": "Meu amor foi embora de mototáxi, sô. E quem pagou a corrida fui eu!", "vs_c3": "Essa eu fiz pra minha ex. Não essa ex, a outra. Não, a outra!", "vs_c4": "Cadê as palma, gente? Ninguém? Nem de pena, sô?", "vs_c5": "Te amei no fiado, meu bem, e tô pagando com juros!", "vs_c6": "Agora uma animada! Chama: Corno Também Tem Aniversário!", "vs_h1": "Ai! Na poupança não, que tá sem fundo!", "vs_h2": "Ui! Isso é agressão à cultura, sô!", "vs_h3": "Ai, minha lombar! É a que eu uso pra rebolar!", "vs_h4": "No cabelo não, que é permanente, uai!", "vs_f1": "Socorro! Artista apanhando!", "vs_f2": "Calma, Osvaldo! Faltava só o refrão!", "vs_f3": "Corre, Naldo! Corre que o véio tá sem o remédio!", "vs_s1": "Eu volto, hein! Artista bom sempre volta pro bis!", "vs_v1": "Voltei! Esqueci minha dignidade aí dentro, uai!", "vs_v2": "Ocês pediram bis? Eu ouvi bis!", "escondido": "Essa aqui é pra quem ama escondido! E bebe fiado!", "disco": "Não tô sofrendo, não. Tô investindo no próximo disco.", "coracao": "Ai, ai, ai... coração!"},
	"osvaldo": {"vs_1": "Sai daqui, desgraça! Isso aqui é bar, não é velório!", "vs_2": "Rua! Tu cantou e a cerveja esquentou!", "vs_3": "Vôte! Nem o cachorro aguenta mais esse refrão!", "vs_4": "Fora! E abaixa a cabeça, que o chifre pega no batente!", "vs_5": "Vai cantar pra tua ex, que ela já tá acostumada a sofrer!", "vs_6": "Passa! Passa! Xispa daqui, traste!", "vs_7": "Aqui quem canta paga dobrado!", "vs_8": "De novo? Esse homem é que nem boleto: todo mês volta!", "vs_9": "A minha cerveja! Isso vai pra tua caderneta, infeliz!", "vs_10": "E não me volta mais aqui! Só se for pra pagar.", "v19_04": "Anotei. Tua conta tá ficando mais comprida que a novela das oito."},
	"firmino": {"vs_1": "Quá, quá, quá! Acertou bem na nota dó, sô!", "vs_2": "Uai, essa vassoura tem mais ritmo que ele!", "vs_3": "Eu pago uma dose pra ver de novo, sô!", "vs_4": "Ê, trem bão! Melhor que televisão, uai!"},
	"genivaldo": {"vs_1": "Bate no da esquerda também, daí! Ah, é um só?", "vs_2": "Eu tava gostando, piá. Hic! Do tombo.", "vs_3": "Eu já saí por essa porta voando também, daí. É gostoso.", "vs_4": "He, he, he! Pede música, Naldo! Ah não, para, para!"},
	"gumercindo": {"vs_1": "Mas bah, tchê. O vivente voa mais que quero-quero.", "vs_2": "Barbaridade. Já vi boi sair do brete com mais classe.", "vs_3": "Rá, rá, rá. Toca-lhe vassoura nesse bagual, tchê."},
	"zemaria": {"vs_1": "Eita, meu fíi! Levou no meio do repertório! Rá, rá, rá!", "vs_2": "Segura firme no cabo, Osvaldo, que o cabra tá gostando!", "vs_3": "Ô Naldo, tu prefere sair de frente ou de costas, meu fíi?"},
}
const CANTA := ["escondido", "vs_c1", "vs_c2", "vs_c3", "vs_c4", "vs_c5", "vs_c6", "disco"]
const APANHA := ["vs_h1", "vs_h2", "vs_h3", "vs_h4", "coracao"]
const FOGE := ["vs_f1", "vs_f2", "vs_f3"]
const XINGA := ["vs_1", "vs_2", "vs_3", "vs_4", "vs_5", "vs_6", "vs_7"]
const TORCIDA := [["firmino", "vs_1"], ["genivaldo", "vs_1"], ["zemaria", "vs_2"], ["gumercindo", "vs_1"], ["firmino", "vs_2"], ["genivaldo", "vs_2"], ["zemaria", "vs_3"], ["gumercindo", "vs_2"], ["firmino", "vs_3"], ["genivaldo", "vs_4"]]
const FESTA := [["zemaria", "vs_1"], ["gumercindo", "vs_3"], ["firmino", "vs_4"], ["genivaldo", "vs_3"]]
const ONO := ["FLAP!", "SLAP!", "POW!", "PLAFT!", "TUM!", "PÁ!"]
const R_MESA := 34.0
const ESC := 1.5

var autoplay := false
var rodada := 0
var cantou := 0.0
var quebradas := 0
var golpes := 0
var os := Vector2(300, 260)
var os_v := Vector2.ZERO
var os_lado := 1
var os_tonto := 0.0
var na := PALCO
var na_v := Vector2.ZERO
var na_lado := 0
var na_voa := false
var na_tonto := 0.0
var na_giro := 0.0
var na_cai := 0.0         # voltando pela janela (altura)
var _alvo := Vector2.ZERO
var _cd := 0.0
var _golpe := 9.0
var _mira := Vector2.RIGHT
var _mesas := []          # {p, inteira}
var _dog := {}
var _dog_t := 3.0
var _cacos := []
var _t := 0.0
var _trem := 0.0
var _para := 0.0          # congela um instante na pancada
var _espera := 1.6
var _dedo := -1
var _d0 := Vector2.ZERO
var _a0 := Vector2.ZERO
var _so_toque := false
var _txt := []
var _msg := ""
var _msg_c := UiTheme.CREAM
var _msg_t := 0.0
var _fala := ""
var _fala_t := 0.0
var _fala_q := "naldo"
var _vez := {}            # por lista: ordem embaralhada das falas, pra não repetir
var _fila := []           # quem fala em seguida: [pid, chave]
var _fala_pausa := 0.0
var _panico := 0.0        # Naldo correndo apavorado
var _livra := 0.0         # instante em que acabou de levantar e não apanha
var _sai_t := 9.0         # Naldo sumindo rua afora
var _kk := []             # risadas subindo dos fregueses {p, t, s}
var _kk_t := 0.0
var _fim := false
var _k := 1.0
var _off := Vector2.ZERO
var _font: Font
var _letra: Font
var _tex := {}
var _bgv: Vivo.Fundo

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_letra = load("res://assets/fonts/LilitaOne-Regular.ttf")
	var arq := {"bg": "ui/minigames/vassourada_bg", "osvaldo": "chars/osvaldo", "naldo": "chars/naldo", "vassoura": "props/cena/vassoura", "mesa": "props/mesa_plastico", "caco": "props/cena/fx_garrafa_quebrada", "dog": "ui/minigames/fiado_sheet", "fuga": "ui/minigames/naldo_fuga"}
	for x in PLATEIA: arq[x[0]] = "chars/" + x[0]
	for x in arq: _tex[x] = load("res://assets/%s.png" % arq[x])
	_bgv = Vivo.fundo(self, _tex["bg"], "vassourada")
	_alvo = os
	Sfx.music("brega")
	_aviso("ARRASTE pra correr. Jogue o Naldo pela PORTA!", UiTheme.YELLOW, 4.0)

func _aviso(s: String, c: Color, d := 1.4) -> void: _msg = s; _msg_c = c; _msg_t = d
## Falas: uma por vez. "ja" corta quem está falando (só pancada e expulsão); o resto entra na fila.
func _tira(nome: String, L: Array):
	if not _vez.has(nome) or (_vez[nome] as Array).is_empty():
		var c := L.duplicate(); c.shuffle(); _vez[nome] = c
	return (_vez[nome] as Array).pop_back()
func _diz(quem: String, k: String, ja := false) -> void:
	if not ja and (_fala_t > 0.0 or _fala_pausa > 0.0):
		if _fila.size() < 2: _fila.append([quem, k])
		return
	if ja: _fila.clear()
	Sfx.say(quem, k)
	_fala = FALAS[quem][k]; _fala_q = quem
	var a: AudioStream = Sfx._load("res://assets/audio/vox/%s/%s.ogg" % [quem, k])
	_fala_t = a.get_length() + 0.1 if a else 1.2 + _fala.length() * 0.06
	_fala_pausa = 0.0
func _fala_passo(d: float) -> void:
	if _fala_t > 0.0:
		_fala_t -= d
		if _fala_t <= 0.0: _fala_pausa = 0.18
	elif _fala_pausa > 0.0: _fala_pausa -= d
	elif not _fila.is_empty():
		var f: Array = _fila.pop_front(); _diz(f[0], f[1])
func _quieto() -> bool: return _fala_t <= 0.0 and _fala_pausa <= 0.0 and _fila.is_empty()
func _pop(s: String, p: Vector2, c: Color, estrela := false) -> void: _txt.append({"s": s, "p": p, "t": 0.0, "c": c, "e": estrela, "g": randf_range(-0.22, 0.1)})

func _process(delta: float) -> void:
	var resto := minf(delta, 1.5)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0)
		_passo(d); resto -= d
	queue_redraw()

func _passo(d: float) -> void:
	_t += d; _msg_t -= d; _golpe += d; _cd -= d; _sai_t += d
	_fala_passo(d); _ri(d)
	_trem = maxf(0.0, _trem - d * 3.2)
	for x in _txt: x["t"] = float(x["t"]) + d
	_txt = _txt.filter(func(x): return float(x["t"]) < 0.8)
	if _fim: return
	_panico -= d; _livra -= d
	if _para > 0.0: _para -= d; return
	if autoplay: _robo()
	_anda_osvaldo(d)
	_cachorro(d)
	if _espera > 0.0:
		_espera -= d
		if _espera < 0.85 and na_cai > 0.0:
			na_cai = maxf(0.0, na_cai - d * 640.0)
			if na_cai <= 0.0:
				_aviso("VOLTOU PELA JANELA! Cuidado com as mesas." if rodada == 1 else "VOLTOU DE NOVO! E o Fiado tá solto.", UiTheme.YELLOW, 2.8)
				Sfx.play("tombo", 0); _pop("POF!", na, UiTheme.CREAM, true); _trem = 0.6
				_diz("naldo", "vs_v1" if rodada == 1 else "vs_v2"); _diz("osvaldo", "vs_8" if rodada == 1 else _tira("xinga", XINGA))
		return
	_anda_naldo(d)
	if _cd <= 0.0 and os_tonto <= 0.0 and na_cai <= 0.0 and not na_voa and na_tonto <= 0.0 and _livra <= 0.0 and os.distance_to(na) < ALC: _bate()

## fregueses rindo: KKK sobe da cabeça de cada um depois da pancada
func _ri(d: float) -> void:
	for x in _kk: x["t"] = float(x["t"]) + d
	_kk = _kk.filter(func(x): return float(x["t"]) < 1.0)
	if _golpe < 1.6 or (_fim and rodada >= RODADAS):
		_kk_t -= d
		if _kk_t <= 0.0:
			_kk_t = 0.16
			var q: Array = PLATEIA[randi() % PLATEIA.size()]
			_kk.append({"p": q[1] + Vector2(randf_range(-22, 22), -40), "t": 0.0, "s": {"firmino": "QUÁ QUÁ", "genivaldo": "HE HE", "gumercindo": "RÁ RÁ", "zemaria": "KKKK"}[q[0]]})

func _anda_osvaldo(d: float) -> void:
	var tec := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if tec != Vector2.ZERO: _alvo = os + tec * 60.0
	if os_tonto > 0.0: os_tonto -= d; os_v = Vector2.ZERO; _alvo = os; _d0 = _dx; _a0 = os; return
	var ant := os
	os = os.move_toward(_alvo, V_OSV * d)
	os = _prende(os)
	for m in _mesas:
		var dm: Vector2 = os - m["p"]
		if dm.length() < R_MESA + 8.0: os = m["p"] + (dm if dm != Vector2.ZERO else Vector2.DOWN).normalized() * (R_MESA + 8.0)
	os_v = os_v.lerp((os - ant) / d, 0.25)
	if os_v.length() > 20.0: os_lado = _lado(os_v)
func _prende(p: Vector2) -> Vector2:
	return p.clamp(CHAO.position, CHAO.end)
func _lado(v: Vector2) -> int:   # linha do sprite: 0 frente, 1 direita, 2 costas, 3 esquerda
	if absf(v.x) > absf(v.y): return 1 if v.x > 0.0 else 3
	return 0 if v.y > 0.0 else 2

func _anda_naldo(d: float) -> void:
	if na_voa:
		na += na_v * d
		na_giro += na_v.length() * 0.045 * d * signf(na_v.x if na_v.x != 0.0 else 1.0)
		na_v *= pow(0.2, d)
		# porta: passou, tá na rua
		if na.y < CHAO.position.y + 6.0 and absf(na.x - PORTA.x) < PORTA_M and na_v.y < 0.0: _saiu(); return
		for m in _mesas:
			var dm: Vector2 = na - m["p"]
			if dm.length() < R_MESA + 6.0:
				var n := dm.normalized() if dm != Vector2.ZERO else Vector2.LEFT
				na = m["p"] + n * (R_MESA + 7.0); na_v = na_v.bounce(n) * 0.7; _trem = 0.6
				if m["inteira"]:
					m["inteira"] = false; quebradas += 1
					Sfx.play("garrafa", 0); _pop("CRASH!", m["p"], UiTheme.RED, true); _diz("osvaldo", "vs_9")
					_cacos.append(m["p"] + Vector2(randf_range(-30, 30), 26))
				else: Sfx.play("meme_boing", -8); _pop("BOING!", na, UiTheme.BLUE)
		if na.x < CHAO.position.x or na.x > CHAO.end.x: na_v.x *= -0.65; Sfx.play("meme_boing", -8); _trem = 0.4; _pop("BOING!", _prende(na), UiTheme.BLUE)
		if na.y < CHAO.position.y or na.y > CHAO.end.y: na_v.y *= -0.65; Sfx.play("meme_boing", -8); _trem = 0.4; _pop("TUM!", _prende(na), UiTheme.BLUE)
		na = _prende(na)
		if na_v.length() < 55.0: na_voa = false; na_giro = 0.0; na_tonto = 0.4
		return
	if na_tonto > 0.0:
		na_tonto -= d
		if na_tonto <= 0.0:   # levantou: sai correndo apavorado
			_panico = 1.9; _livra = 0.55; Sfx.play("vs_corre", -4)
			if randf() < 0.7: _diz("naldo", _tira("foge", FOGE))
		return
	if _panico > 0.0:
		var longe := na - os
		var rumo := (longe.normalized() if longe != Vector2.ZERO else Vector2.RIGHT) + (CHAO.get_center() - na) / 260.0
		for m in _mesas:
			var dp: Vector2 = na - m["p"]
			if dp.length() < R_MESA + 24.0: rumo += dp.normalized() * 1.4
		na = _prende(na + rumo.normalized() * (205.0 if _livra > 0.0 else 150.0) * d); na_lado = _lado(rumo)
		return
	if na.distance_to(PALCO) < 8.0:
		na_lado = 0
		cantou += d * (0.75 if rodada == 0 else 1.0) * (1.0 + 0.3 * float(GS.f("mg_handicap", 0.0)))
		if _quieto(): _diz("naldo", _tira("canta", CANTA))
		if cantou >= MUSICA: _acaba(false)
		return
	# volta pro microfone, desviando um pouco do Osvaldo e das mesas
	var dir := (PALCO - na).normalized()
	for m in _mesas:
		var dm2: Vector2 = na - m["p"]
		if dm2.length() < R_MESA + 26.0: dir += dm2.normalized().rotated(0.6) * 1.1
	var fora := na - os
	if fora.length() < 95.0: dir += fora.normalized() * 0.55
	na = _prende(na + dir.normalized() * [62.0, 78.0, 92.0][mini(rodada, 2)] * d)
	na_lado = _lado(dir)

func _bate() -> void:
	_golpe = 0.0; _cd = 0.5; golpes += 1
	_mira = (na - os).normalized() if na != os else Vector2.RIGHT
	os_lado = _lado(_mira)
	var emb := clampf(os_v.length() / V_OSV, 0.0, 1.0)
	na_v = _mira * (330.0 + 330.0 * emb)
	na_voa = true; na_tonto = 0.0
	_para = 0.05 + 0.05 * emb; _trem = 0.5 + 0.7 * emb
	Sfx.play("vs_flap", -3); Sfx.play("vs_pow" if emb > 0.8 else "vs_slap", 0)
	if emb > 0.8: Sfx.play("combo", -10)
	_pop(ONO[randi() % ONO.size()], (na + os) / 2.0 + Vector2(85 if na.x + os.x < 688.0 else -85, 62), UiTheme.YELLOW, true)
	_panico = 0.0
	# revezamento: ele geme, o Osvaldo xinga, o balcão tira sarro
	match golpes % 3:
		1: _diz("naldo", _tira("apanha", APANHA), _fala_q == "naldo" or _fala_t <= 0.0); _diz("osvaldo", _tira("xinga", XINGA))
		2:
			var c: Array = _tira("torcida", TORCIDA)
			_diz("osvaldo", _tira("xinga", XINGA), _fala_q == "naldo"); _diz(c[0], c[1])
		0:
			var c2: Array = _tira("torcida", TORCIDA)
			_diz("naldo", _tira("apanha", APANHA), _fala_q == "naldo" or _fala_t <= 0.0); _diz(c2[0], c2[1])

func _saiu() -> void:
	rodada += 1; na_voa = false; na_giro = 0.0
	_trem = 1.2; _sai_t = 0.0
	Sfx.play("vs_corre", 0); Sfx.play("torcida_gol", -9)
	_txt.clear(); _pop("PRA RUA!", Vector2(350, 300), UiTheme.CREAM, true)
	var fs: Array = _tira("festa", FESTA)
	_diz("naldo", "vs_s1", true); _diz(fs[0], fs[1])
	if rodada >= RODADAS: _acaba(true); return
	Sfx.play("vitoria", -9)
	na = PALCO; na_cai = 420.0; _espera = 2.6; na_lado = 0
	if rodada == 1:
		_mesas = []
		for m in MESAS:
			_mesas.append({"p": m, "inteira": true})
			if os.distance_to(m) < R_MESA + 10.0: os = _prende(m + Vector2(0, R_MESA + 12.0)); _alvo = os; _d0 = _dx; _a0 = os

func _cachorro(d: float) -> void:
	if rodada < 2: return
	if _dog.is_empty():
		_dog_t -= d
		if _dog_t <= 0.0:
			var s := 1 if randf() < 0.5 else -1
			_dog = {"p": Vector2(20.0 if s > 0 else 668.0, randf_range(190, 320)), "s": s, "av": 0.8}
			Sfx.play("latido", -3)
		return
	if float(_dog["av"]) > 0.0: _dog["av"] = float(_dog["av"]) - d; return
	_dog["p"] = (_dog["p"] as Vector2) + Vector2(250.0 * int(_dog["s"]) * d, 0)
	if os_tonto <= 0.0 and not _dog.has("ja") and os.distance_to(_dog["p"]) < 26.0:
		_dog["ja"] = true; os_tonto = 0.9; Sfx.play("tombo", -3); _pop("TROPEÇOU!", os, UiTheme.RED)
	var x: float = (_dog["p"] as Vector2).x
	if x < -40.0 or x > 728.0: _dog = {}; _dog_t = randf_range(2.6, 4.2)

func _robo() -> void:   # joga como gente: tenta ficar do lado oposto à porta; demorou, bate do jeito que der
	var pd := (PORTA + Vector2(0, -10) - na).normalized()
	var rel := os - na
	var atras := _prende(na - pd * 82.0)
	if na_voa or na_tonto > 0.0 or _livra > 0.0: _alvo = atras; return
	if rel.normalized().dot(-pd) > 0.8 or os.distance_to(atras) < 14.0 or _golpe > 3.0: _alvo = na
	elif rel.dot(-pd) > 0.0: _alvo = atras
	else: _alvo = _prende(na + pd.orthogonal() * 85.0 * (signf(pd.orthogonal().dot(rel)) if pd.orthogonal().dot(rel) != 0.0 else 1.0))

func _acaba(ganhou: bool) -> void:
	_fim = true
	if not ganhou: _fila.clear()
	_aviso("EXPULSO COM SUCESSO!" if ganhou else "ELE CANTOU ATÉ O FIM...", UiTheme.GREEN if ganhou else UiTheme.RED, 9.0)
	Sfx.play("vitoria" if ganhou else "meme_trombone", -4)
	if ganhou: _fila.append(["osvaldo", "vs_10"])
	else: _diz("osvaldo", "v19_04", true)
	# deixa todo mundo terminar de falar (toque na tela pula)
	var lim := 13.0
	_pula = false
	await get_tree().create_timer(1.5).timeout
	while lim > 0.0 and not _quieto() and not _pula and not autoplay:
		await get_tree().process_frame
		lim -= get_process_delta_time()
	finished.emit({"score": rodada, "quebradas": quebradas, "golpes": golpes, "win": ganhou})

var _dx := Vector2.ZERO
var _pula := false
func _gui_input(e: InputEvent) -> void:
	if _fim and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: _pula = true
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _so_toque = true
	elif _so_toque: return   # o toque também chega como mouse: vale um só
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		var id: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and _dedo < 0: _dedo = id; _dx = e.position; _d0 = _dx; _a0 = os
		elif not e.pressed and id == _dedo: _dedo = -1; _alvo = os
		accept_event()
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id2: int = e.index if e is InputEventScreenDrag else 0
		if id2 != _dedo: return
		_dx = e.position
		_alvo = _a0 + (_dx - _d0) / _k * 1.7
		# dedo que passou do limite não acumula: voltar responde na hora
		var pr := _prende(_alvo)
		if pr != _alvo: _d0 = _dx - (pr - _a0) * _k / 1.7; _alvo = pr
		accept_event()

# ------------------------------------------------------------------ DESENHO
func _pt(p: Vector2) -> Vector2: return _off + p * _k

func _boneco(q: String, p: Vector2, lado: int, anda: bool, giro := 0.0, alt := 0.0) -> void:
	var c := _pt(p); var s := 64.0 * ESC * _k
	draw_set_transform(c, 0, Vector2(1.0, 0.4)); draw_circle(Vector2.ZERO, 17.0 * ESC * _k * (0.6 if alt > 40.0 else 1.0), Color(0, 0, 0, 0.28))
	var col := 1 + int(_t * 11.0) % 4 if anda else 0
	draw_set_transform(c + Vector2(0, -s * 0.48 - alt * _k), giro, Vector2.ONE)
	draw_texture_rect_region(_tex[q], Rect2(-s / 2, -s / 2, s, s), Rect2(col * 64, lado * 64, 64, 64))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

## Naldo em pânico/cantando: folha 92x92 (linhas: frente, direita, costas, esquerda, cantando)
func _naldo92(p: Vector2, lin: int, col: int, giro := 0.0, alt := 0.0, esc := 1.0) -> void:
	var c := _pt(p); var s := 92.0 * ESC * _k * esc
	draw_set_transform(c, 0, Vector2(1.0, 0.4)); draw_circle(Vector2.ZERO, 17.0 * ESC * _k * esc, Color(0, 0, 0, 0.28))
	draw_set_transform(c + Vector2(0, -30.7 * ESC * _k * esc - alt * _k), giro, Vector2.ONE)
	draw_texture_rect_region(_tex["fuga"], Rect2(-s / 2, -s / 2, s, s), Rect2(col * 92, lin * 92, 92, 92))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _estrelas(p: Vector2) -> void:
	for i in 3:
		var a := _t * 6.0 + i * TAU / 3.0
		draw_circle(_pt(p) + Vector2(cos(a) * 20, sin(a) * 7 - 60 * ESC) * _k, 3.5 * _k, UiTheme.YELLOW)

func _vassoura() -> void:
	var a: float
	if _golpe < 0.2: a = _mira.angle() + lerpf(-1.5, 1.1, _golpe / 0.2)
	else: a = [-0.8, -0.95, -0.95, -2.2][os_lado] + (sin(_t * 14.0) * 0.12 if os_v.length() > 20.0 else 0.0)
	var mao := _pt(os) + Vector2([17, 10, 14, -10][os_lado], -26) * ESC * _k
	var s := Vector2(43, 44) * 1.35 * _k
	if _golpe < 0.2:
		draw_arc(mao, 50.0 * _k, _mira.angle() - 1.4, a, 18, Color(1, 1, 1, 0.55), 9.0 * _k, true)
	draw_set_transform(mao + Vector2.from_angle(a) * 28.0 * _k, a - PI * 0.75, Vector2.ONE)
	draw_texture_rect(_tex["vassoura"], Rect2(-s / 2, s), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _nota(p: Vector2, a: float) -> void:
	var c := Color(UiTheme.YELLOW, a)
	draw_circle(p, 4.0 * _k, c); draw_line(p + Vector2(3.4, 0) * _k, p + Vector2(3.4, -13) * _k, c, 2.0 * _k); draw_line(p + Vector2(3.4, -13) * _k, p + Vector2(9, -9) * _k, c, 2.5 * _k)

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, (H - 384.0 * _k) * 0.5)
	_off += Vector2(sin(_t * 71.0), cos(_t * 83.0)) * 6.0 * _trem
	_bgv.poe(_off, _k)
	# rua viva pelo vão da porta, mosca na geladeira, poeira na luz
	var vao := [Rect2(526, 28, 80, 98)]
	for v: Rect2 in vao:
		Vivo.passante(self, "uelinton", 112.0, 1.15, _k, _off, _t, 7.0, 40.0, 470.0, 660.0, Color(0.86, 0.84, 0.9), 64.0, v)
		Vivo.passante(self, "rosi", 116.0, 1.15, _k, _off, _t + 6.0, 9.0, 28.0, 470.0, 660.0, Color(0.86, 0.84, 0.9), 64.0, v)
	Vivo.poeira(self, Rect2(470, 130, 190, 90), _k, _off, _t, 12)
	Vivo.mosca(self, _k, _off, Vector2(380, 60), _t)
	# setas pra porta
	for i in 3:
		var a := 0.45 + 0.55 * maxf(0.0, sin(_t * 6.0 - i * 0.9))
		var q := _pt(PORTA + Vector2(0, 88 - i * 24)); var z := 11.0 * _k
		draw_polyline(PackedVector2Array([q + Vector2(-z, z * 0.6), q + Vector2(0, -z * 0.5), q + Vector2(z, z * 0.6)]), Color(UiTheme.GREEN, a), 5.0 * _k, true)
	for c in _cacos: draw_texture_rect(_tex["caco"], Rect2(_pt(c) - Vector2(22, 10) * _k, Vector2(44, 20) * _k), false)
	if not _dog.is_empty() and float(_dog["av"]) > 0.0:
		var ax: float = 46.0 if int(_dog["s"]) > 0 else W - 46.0
		if fmod(_t, 0.3) < 0.2: _t_c("FIADO!", Vector2(ax, _pt(_dog["p"]).y), 17, UiTheme.RED)
	# fregueses encostados no balcão: pulam a cada pancada
	for i in PLATEIA.size():
		var pul := absf(sin(_golpe * 13.0 + i)) * 14.0 * maxf(0.0, 0.8 - _golpe)
		var pp: Vector2 = PLATEIA[i][1]
		var ld := 0 if _golpe < 0.8 else _lado(na - pp)
		_boneco(PLATEIA[i][0], pp, ld if ld != 2 else 0, false, 0.0, pul)
	# expulso: some correndo rua afora, de braço pra cima
	if _sai_t < 1.4:
		var us := _sai_t / 1.4
		_naldo92(PORTA + Vector2(sin(_sai_t * 9.0) * 5.0, 4.0 - 92.0 * us), 2, 3 + int(_t * 16.0) % 5, 0.0, 0.0, 1.0 - 0.35 * us)
	# quem está mais embaixo aparece na frente
	var L := [[na.y, "na"], [os.y, "os"]]
	for m in _mesas: L.append([(m["p"] as Vector2).y + 12.0, m])
	if not _dog.is_empty(): L.append([(_dog["p"] as Vector2).y, "dog"])
	L.sort_custom(func(a, b): return a[0] < b[0])
	for it in L:
		if it[1] is Dictionary:
			var c2 := _pt(it[1]["p"]); var ms := Vector2(75, 72) * 1.2 * _k
			draw_texture_rect(_tex["mesa"], Rect2(c2 - Vector2(ms.x / 2, ms.y * 0.62), ms), false, Color.WHITE if it[1]["inteira"] else Color(0.72, 0.66, 0.6))
		elif it[1] == "na":
			if not (_fim and rodada >= RODADAS):
				var no_mic := na.distance_to(PALCO) < 8.0 and not na_voa
				if na_voa: _naldo92(na, 0, 3 + int(_t * 14.0) % 5, na_giro, 10.0)
				elif na_cai > 0.0:
					if _espera < 0.85: _naldo92(na, 0, 4, sin(_t * 18.0) * 0.3, na_cai)
				elif _panico > 0.0 and na_tonto <= 0.0: _naldo92(na, na_lado, 3 + int(_t * 14.0) % 5)
				elif no_mic: _naldo92(na, 4, [1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2][int(_t * 7.0) % 12], sin(_t * 5.0) * 0.06)
				else: _boneco("naldo", na, na_lado, na_tonto <= 0.0 and _espera <= 0.0)
				if na_tonto > 0.0: _estrelas(na)
				if no_mic and _espera <= 0.0 and not _fim:
					for i in 3:
						var u := fmod(_t * 0.7 + i / 3.0, 1.0)
						_nota(_pt(na + Vector2(30 + 14 * sin(u * 7.0 + i), -62 - 46 * u)), 1.0 - u)
		elif it[1] == "os":
			if _golpe >= 0.2 and os_lado == 2: _vassoura()
			_boneco("osvaldo", os, os_lado, os_v.length() > 20.0 and os_tonto <= 0.0, 1.4 if os_tonto > 0.25 else 0.0)
			if os_tonto > 0.0: _estrelas(os)
			elif _golpe < 0.2 or os_lado != 2: _vassoura()
		else:
			var dp := _pt(_dog["p"]); var ds := 96.0 * 1.25 * _k
			draw_set_transform(dp, 0, Vector2(float(_dog["s"]), 1.0))
			draw_texture_rect_region(_tex["dog"], Rect2(-ds / 2, -ds * 0.66, ds, ds), Rect2((int(_t * 14.0) % 6) * 96, 96, 96, 96))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for x in _kk:
		var uk := float(x["t"])
		var pk := _pt(x["p"]) + Vector2(sin(uk * 9.0) * 5.0, 58.0 - 34.0 * uk)
		draw_string_outline(_letra, pk, x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0.1, 0.05, 0.03, 1.0 - uk))
		draw_string(_letra, pk, x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 1.0 - uk))
	if _fala_t > 0.0:
		var pl := Vector2.ZERO
		for q in PLATEIA: if q[0] == _fala_q: pl = q[1]
		if pl != Vector2.ZERO: _balao_baixo(_pt(pl + Vector2(0, 8)), _fala)
		else:
			var fora_na := _fala_q == "naldo" and (_sai_t < 1.6 or na_cai > 0.0)
			var fp := _pt(PORTA + Vector2(0, 30)) if fora_na else _pt((na if _fala_q == "naldo" else os) + Vector2(0, -62 * ESC))
			fp.y = maxf(fp.y, 104.0)   # nunca atrás da barra de cima
			MgUi.balao(self, fp, _fala, 210.0, 14)
	for x in _txt:
		var tt := float(x["t"])
		var s := (1.0 + 0.5 * exp(-tt * 9.0) * cos(tt * 26.0)) * minf(1.0, 0.35 + tt * 7.0)
		var fs := maxi(8, int((36 if x.get("e", false) else 26) * s))
		var w := _letra.get_string_size(x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var q2 := _pt(x["p"]) + Vector2(0, -96.0 * _k - 14.0 * tt)
		q2.x = clampf(q2.x, w / 2 + 10, W - w / 2 - 10)
		draw_set_transform(q2, float(x.get("g", -0.1)), Vector2.ONE)
		if x.get("e", false):   # estouro de gibi atrás da onomatopeia
			var est := PackedVector2Array(); var est2 := PackedVector2Array()
			for i in 26:
				var rr := (w * 0.5 + 30.0 * s) * (1.0 if i % 2 == 0 else 0.74) * (1.0 + 0.08 * sin(i * 2.7))
				var v := Vector2.from_angle(TAU * i / 26.0) * Vector2(rr, rr * 0.62) + Vector2(0, -fs * 0.34)
				est.append(v * 1.09 + Vector2(0, fs * 0.03)); est2.append(v)
			draw_colored_polygon(est, Color(0.14, 0.07, 0.04)); draw_colored_polygon(est2, Color("d8402c") if x["c"] != UiTheme.RED else Color("fff0c8"))
		draw_string_outline(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 11, Color(0.14, 0.07, 0.04))
		draw_string(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, x["c"])
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# HUD
	MgUi.faixa(self, 0, 34, W, 0.7)
	draw_string(_font, Vector2(12, 23), "EXPULSÕES", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.CREAM)
	for i in RODADAS:
		draw_circle(Vector2(108 + i * 24, 17), 9, UiTheme.GREEN if i < rodada else Color("3a302a")); draw_arc(Vector2(108 + i * 24, 17), 9, 0, TAU, 24, UiTheme.CREAM, 1.5, true)
	var bw := W * 0.3
	draw_string(_font, Vector2(W - bw - 92, 23), "A MÚSICA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.CREAM)
	draw_rect(Rect2(W - bw - 12, 11, bw, 12), Color("3a302a"))
	draw_rect(Rect2(W - bw - 12, 11, bw * clampf(cantou / MUSICA, 0, 1), 12), UiTheme.RED if cantou > MUSICA * 0.65 else UiTheme.YELLOW)
	draw_rect(Rect2(W - bw - 12, 11, bw, 12), UiTheme.CREAM, false, 1.0)
	if _msg_t > 0.0 and _msg != "": _t_c(_msg, Vector2(W / 2, H - 18), MgUi.cabe(_msg, W - 40, 21), _msg_c)
	# mostra o gesto até o primeiro golpe
	if golpes == 0 and _dedo < 0:
		var g := _pt(os) + Vector2(sin(_t * 3.0) * 34.0, 22.0) * _k
		MgUi.cap(self, g, 15, Color("2f78a8"), 0.0, fposmod(_t * 1.2, 1.0), "hand")

## balão embaixo de quem está encostado no balcão (em cima não cabe)
func _balao_baixo(p: Vector2, txt: String) -> void:
	var L := []; var cur := ""
	for w in txt.split(" "):
		var tt := (cur + " " + w).strip_edges()
		if _font.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 200.0 and cur != "": L.append(cur); cur = w
		else: cur = tt
	L.append(cur)
	var lw := 0.0
	for l in L: lw = maxf(lw, _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
	var r := Rect2(clampf(p.x - lw / 2 - 10, 6, size.x - lw - 26), p.y + 12, lw + 20, L.size() * 18 + 12)
	draw_rect(r.grow(2), Color(0.12, 0.07, 0.04)); draw_rect(r, Color("fff6e0"))
	draw_colored_polygon(PackedVector2Array([p, p + Vector2(-8, 14), p + Vector2(8, 14)]), Color("fff6e0"))
	for i in L.size(): draw_string(_font, Vector2(r.position.x + 10, r.position.y + 19 + i * 18), L[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.15, 0.08, 0.04))

func _t_c(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0, 0, 0, 0.92))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
