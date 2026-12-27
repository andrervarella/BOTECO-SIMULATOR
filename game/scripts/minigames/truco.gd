extends Control
## Truco paulista mano a mano (Adilson x Seu Firmino).
## Baralho de 40 cartas, vira e manilhas (paus > copas > espadas > ouros), melhor de 3 vazas,
## TRUCO (3) -> SEIS -> NOVE -> DOZE, correr dá os pontos ao outro. Partida até `target`.
## Partida até 12 tem "mão de onze" (quem chega a 11 vê as cartas e decide jogar valendo 3 ou correr)
## e "mão de ferro" (11 a 11: vale 1, sem truco). Sem carta coberta.

var cseq := 0
var cseq_t := 9.0
var _prev_music := ""
signal finished(result: Dictionary)
signal _act(kind: String, data: int)

const RANKS := ["4", "5", "6", "7", "Q", "J", "K", "A", "2", "3"]
const SUITS := ["ouros", "espadas", "copas", "paus"]
const RAISE_NAME := {3: "TRUCO!", 6: "SEIS!", 9: "NOVE!", 12: "DOZE!"}

var target := 6
var tilt := false
var stake := ""
var score := [0, 0]          # 0 = jogador, 1 = Firmino
var hands := [[], []]
var vira := {}
var manilha := 0
var value := 1
var raiser := -1
var bebado := 0              # 0 sóbrio, 1 alegre, 2 calibrado, 3 chumbado (vem da semana)
var onze := -1                # -1 normal; 0/1 = quem está na mão de onze; 2 = mão de ferro
var mao := 0                 # quem começa a mão
var tricks := []             # resultado de cada vaza: 0, 1 ou -1 (empate)
var hand_over := false
var hand_winner := -1
var played := [null, null]
var waiting_player := false
var _font: Font
var msg := ""
var msg_col := Color.WHITE
var hist := []               # cartas das rodadas já jogadas nesta mão: [minha, dele]
## Adversário (campeonato): quem senta do outro lado. Padrão: Seu Firmino.
var opp_pid := "firmino"
var opp_nome := "Firmino"
var sem_apagao := false
## Falas da mesa: [texto do balão, chave do áudio]. O texto é o que se ouve; chave "" = só escrito.
## 3/6/9/12 = pedir; desce = aceitar; corre; primeira = fez a 1ª rodada; vaza = fez outra rodada;
## ganhou/perdeu = a MÃO (nunca a partida); cangou; zap; ini; onze = o outro na mão de onze; correu = o outro fugiu.
const FALAS := {
	"firmino": {
		3: [["TRUCO, ladrão de milho!", "t3a"], ["TRUCO, marreco! Corre não, sô!", "t3b"], ["TRUCO, orelha seca!", "t3c"]],
		6: [["SEIS, seu reboque de igreja velha!", "t6a"], ["SEIS! Pede música, pato!", "t6b"]],
		9: [["NOVE, pé de rato!", "t9"]], 12: [["DOZE! Agora é no osso, uai!", "t12"]],
		"desce": [["Desce, sô!", "td1"], ["Cai dentro, marreco!", "td2"], ["Pode vim. Eu tô com o zap na mão e a dentadura no bolso.", "td3"]],
		"corre": [["Corro. Mas é estratégia, sô.", "tc1"], ["Essa aqui num presta nem pra forrar gaiola.", "tc2"]],
		"primeira": [["A primeira é minha. Quem faz a primeira dorme tranquilo, uai.", "tp1"]],
		"vaza": [["Baralho de marreco a gente torce o pescoço!", "tm1"]],
		"ganhou": [["Senta e aprende, minino! Mais um pra conta.", "tg1"]],
		"venceu": [["Véio é véio, uai! Brigado, vorta sempre!", "tg2"]],
		"perdeu": [["Uai! Sorte de principiante.", "tl1"], ["Aproveita, que dura pouco.", "tl2"]],
		"cangou": [["Cangou! Ninguém leva, ninguém chora.", "tk"]],
		"zap": [["Zap na testa, sô! Cola aí pra num cair!", "tz"]],
		"ini": [["Embaralha direito, que eu tô de olho. De um só, mas tô.", "ti"]],
		"onze": [["Ih, tá na mão de onze, magrelo. Vai encarar ou vai pedir pinico?", "to"]],
		"correu": [["Correu, frango! Brigado pelo ponto!", "tf"]],
	},
	"nelsinho": {
		3: [["TRUCO, rapá! Corre que é caô!", "t3a"]], 6: [["SEIS, mermão! Papo reto!", "t6a"]],
		9: [["NOVE! Eu inventei esse jogo, pô!", "t9"]], 12: [["DOZE! Valendo a magrela!", "t12"]],
		"desce": [["Pode descer, rapá!", "td1"]], "corre": [["Corri não, rapá. Fui ali resolver um bagulho.", "tc1"]],
		"ganhou": [["Chora na minha, otário!", "tg1"]],
	},
	"gumercindo": {
		3: [["TRUCO, tchê! Te aprochega!", "t3a"]], 6: [["SEIS, guri de apartamento!", "t6a"]],
		9: [["NOVE! Barbaridade!", "t9"]], 12: [["DOZE! Agora é no relho, tchê!", "t12"]],
		"desce": [["Pois vem, guri!", "td1"]], "corre": [["Bah, essa eu largo. Até o boi recua, tchê.", "tc1"]],
		"ganhou": [["Isso é truco de galpão, guri!", "tg1"]],
	},
	"adilson": {
		3: [["TRUCO, marreco!", "t3a"], ["TRUCO, ladrão! Desce!", "t3b"], ["TRUCO no véio!", "t3c"]],
		6: [["SEIS, ladrão!", "t6a"], ["É SEIS! Segura a dentadura!", "t6b"]],
		9: [["NOVE! Agora lascou!", "t9"]], 12: [["DOZE! Valendo até a mala!", "t12"]],
		"desce": [["Pode descer, uai! Eu pago pra ver!", "td1"]], "corre": [["Corri. Dívida eu já tenho demais.", "tc1"]],
		"zap": [["Olha o zap! Chora, véio!", "tz"]], "ganhou": [["Ara! Essa foi minha!", "tg1"]],
	},
	"tonhao": {
		3: [["TRUCO, meu rei!", "t3a"]], 6: [["SEIS! E eu nem vi minhas carta!", "t6a"]],
		9: [["NOVE! Paga na semana que vem!", "t9"]], 12: [["DOZE! Valendo a chave treze!", "t12"]],
	},
	"osvaldo": {
		3: [["TRUCO! E sem fiado!", "t3a"]], 6: [["SEIS, caloteiro!", "t6a"]],
		9: [["NOVE! Anota na caderneta!", "t9"]], 12: [["DOZE! Quem perder lava o copo!", "t12"]],
	},
}
## Só fazem sentido contra o Firmino.
const SO_VEIO := ["t3c", "t6b", "tz"]
## Quem não tem a fala própria usa estas, só escritas.
const FALAS_GEN := {
	"ini": ["Valendo. E sem choro depois."], "perdeu": ["Sorte. Pura sorte.", "Essa eu deixei."],
	"primeira": ["A primeira é minha."], "cangou": ["Cangou!"], "correu": ["Correu, frango!"],
}
const APELIDO := ["PICA-FUMO!", "ESPADILHA!", "COPETA!", "ZAP!"]   # manilha de ouros, espadas, copas e paus

## SITUAÇÕES SORTEADAS (27/12, ideia do Juan): o jeito do adversário e a honestidade do peru mudam a cada partida.
## O jeito nunca é dito: só dá pra desconfiar pela frase de abertura e pelo que ele faz.
const JEITOS := ["blefador", "medroso", "invocado", "sono"]
const JEITO_FIRMINO := {
	"blefador": ["Hoje eu tô só na verdade, uai.", "Pode confiar em mim, sô. Eu fui coroinha.", "O zap? Nem lembro mais a cara dele."],
	"medroso": ["Vai com calma, que esse coração é de segunda mão.", "O doutor falou pra eu num passar raiva, sô.", "Num grita, não, que a dentadura solta."],
	"invocado": ["A véia roncou a noite inteira. Vem que hoje eu tô bão, sô!", "Hoje eu num corro nem de cachorro.", "Meu time perdeu. Cê que vai pagar, uai."],
	"sono": ["Cochilei três hora e acordei com mais sono, sô.", "Se eu roncar, me cutuca na minha vez.", "Que dia é hoje, uai? Já é minha vez?"],
}
const JEITO_GERAL := {
	"blefador": ["Eu nunca menti na vida. Só hoje, umas duas vezes.", "Olha bem na minha cara: isso é cara de quem mente?", "Pela alma da minha sogra, que tá viva: vim jogar limpo."],
	"medroso": ["Aposta baixa, hein? Tenho três pensão pra pagar.", "É só brincadeirinha, né? Né?", "Se gritar comigo eu conto pra minha mãe."],
	"invocado": ["Pisaram no meu pé vindo pra cá. Alguém vai pagar.", "Hoje até o vento eu encaro.", "Tô sem almoço. Não me provoca."],
	"sono": ["Virei a noite. Nem sei em qual jogo eu tô.", "Isso aqui é truco ou é buraco?", "Peraí que eu tô vendo quatro mão. E só duas é minha."],
}
var jeito := "invocado"
## O PERU: quem fica em volta da mesa dando palpite. verdade = chance de o palpite ser certo (sorteada por partida).
const PERUS := {"beto": 0, "tonhao": 1, "gumercindo": 2, "nelsinho": 3, "osvaldo": 5}
const PERU_CHEIO := {
	"tonhao": ["Ó o sorriso dele, véi. Ali tem carta.", "Corre, painho, que o homem tá armado!"], "beto": ["Psiu: ele tá montado na carta, porra.", "Essa aí eu não botava um real, véio."],
	"gumercindo": ["Bah, guri, ali tem coisa grande.", "Tá com a mão mais cheia que churrasco de domingo."], "nelsinho": ["Mermão, o cara tá sinistro de carta.", "Papo reto: sai dessa, rapá."],
	"osvaldo": ["Ele tá com carta. Conheço essa cara de quem não paga.", "Corre, que essa é cara igual cerveja."]}
const PERU_SECO := {
	"tonhao": ["Vai na fé, meu rei, que ele tá liso!", "Ali só tem papel, véi. Papel!"], "beto": ["Tá liso igual meu crédito, véio. Mete o truco.", "Psiu: ali não tem porra nenhuma."],
	"gumercindo": ["Mete relho, guri, que ele tá seco!", "Bah, aquela mão tá mais vazia que mate lavado."], "nelsinho": ["Vai que é tua, rapá, o cara tá duro!", "Mermão, ele tá com quatro na mão. Quatro!"],
	"osvaldo": ["Tá mais duro que o pão de ontem. Vai!", "Aquilo ali não vale um fiado."]}
var peru := ""
var peru_verdade := 0.5
var peru_fala := ""
var _pf_t := 99.0
var _peru_h := "torce"
var _ph_t := 0.0
var _t := 0.0
var _bgv: Vivo.Fundo

func _sorteia_mesa() -> void:
	jeito = JEITOS[randi() % JEITOS.size()]
	var ps: Array = PERUS.keys().filter(func(p): return p != opp_pid and p != GS.current)
	peru = ps[randi() % ps.size()]
	peru_verdade = [0.92, 0.55, 0.15][randi() % 3]

func _frase_jeito() -> String:
	var d: Dictionary = JEITO_FIRMINO if opp_pid == "firmino" else JEITO_GERAL
	return d[jeito][randi() % 3]

## Palpite do peru no começo de algumas mãos. Pode ser verdade, engano ou sacanagem.
func _palpite() -> void:
	if randf() > 0.45: return
	var tem := _ai_strength() > 0.6
	if randf() > peru_verdade: tem = not tem
	var l: Array = (PERU_CHEIO if tem else PERU_SECO)[peru]
	peru_fala = l[randi() % l.size()]; _pf_t = 0.0

func _peru_reage(h: String) -> void:
	_peru_h = h; _ph_t = 0.0

var fala_opp := ""       # balão do adversário
var fala_eu := ""        # balão do jogador
var _fo_t := 99.0
var _fe_t := 99.0
var _ult := {}
var _est := []           # estouros na tela: {txt, sub, cor, t, c, fs, dur}

func _eu() -> String:
	return GS.current if FALAS.has(GS.current) else "adilson"

## Alguém fala: balão + voz juntos. Comentário leve (forte = false) não atropela quem já está falando.
func _fala(quem: int, tipo, forte := true) -> void:
	var pid: String = _eu() if quem == 0 else opp_pid
	var ops: Array = (FALAS.get(pid, {}) as Dictionary).get(tipo, [])
	if str(tipo) == "venceu" and ops.is_empty(): ops = (FALAS.get(pid, {}) as Dictionary).get("ganhou", [])
	if quem == 0 and opp_pid != "firmino": ops = ops.filter(func(o): return not SO_VEIO.has(o[1]))
	if ops.is_empty():
		if quem == 0 or not FALAS_GEN.has(tipo): return
		ops = (FALAS_GEN[tipo] as Array).map(func(x): return [x, ""])
	if not forte and Sfx.voice.playing: return
	var k := "%s%s" % [pid, tipo]
	var i := randi() % ops.size()
	if ops.size() > 1 and i == int(_ult.get(k, -1)): i = (i + 1) % ops.size()
	_ult[k] = i
	var o: Array = ops[i]
	if quem == 0: fala_eu = o[0]; _fe_t = 0.0; _fo_t = maxf(_fo_t, 90.0)
	else: fala_opp = o[0]; _fo_t = 0.0; _fe_t = maxf(_fe_t, 90.0)
	if o[1] != "": Sfx.say(pid, o[1])
	elif Sfx.voice.playing: Sfx.voice.stop()
	queue_redraw()

## Fala só escrita (sem gravação).
func _escreve(t: String) -> void:
	fala_opp = t; _fo_t = 0.0; queue_redraw()

func _estoura(txt: String, sub: String, cor: Color, c: Vector2, fs := 40, dur := 1.25) -> void:
	_est.append({"txt": txt, "sub": sub, "cor": cor, "t": 0.0, "c": c, "fs": fs, "dur": dur})

## Espera a voz terminar, pra uma fala não cortar a outra no meio.
func _espera_voz(maximo := 3.2) -> void:
	if autoplay: return
	var t := 0.0
	while Sfx.voice.playing and t < maximo and not _closed:
		await get_tree().process_frame
		t += get_process_delta_time()

# UI
var card_btns := []
var b_truco: Button
var b_correr: Button
var resp_box: HBoxContainer
var _closed := false
var autoplay := false
var _apagou := false

func _init(p_target: int, p_tilt: bool, p_stake: String) -> void:
	target = p_target; tilt = p_tilt; stake = p_stake

func _ready() -> void:
	bebado = int(GS.f("mg_bebado", 0))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prev_music = Sfx.current_music; Sfx.music("truco")
	var bh := HBoxContainer.new()
	bh.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bh.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bh.offset_top = -112; bh.offset_bottom = -12
	bh.add_theme_constant_override("separation", 10)
	add_child(bh)
	for i in 3:
		var b := Button.new()
		b.custom_minimum_size = Vector2(66, 96)
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		var ii := i
		b.pressed.connect(func(): if waiting_player: _act.emit("card", ii))
		b.draw.connect(func(): _draw_card_on(b, ii))
		bh.add_child(b)
		card_btns.append(b)
	var side := VBoxContainer.new()
	side.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	side.grow_horizontal = Control.GROW_DIRECTION_BEGIN; side.grow_vertical = Control.GROW_DIRECTION_BEGIN
	side.offset_right = -12; side.offset_bottom = -14
	add_child(side)
	b_truco = Button.new(); b_truco.text = "TRUCO!"; b_truco.custom_minimum_size = Vector2(110, 40)
	UiTheme.relevo(b_truco, UiTheme.B_PERIGO); b_truco.add_theme_font_size_override("font_size", 19)
	b_truco.pressed.connect(func(): if waiting_player: _act.emit("truco", 0))
	side.add_child(b_truco)
	b_correr = Button.new(); b_correr.text = "Correr"; b_correr.custom_minimum_size = Vector2(110, 30)
	b_correr.pressed.connect(func(): if waiting_player: _act.emit("run", 0))
	side.add_child(b_correr)
	resp_box = HBoxContainer.new()
	resp_box.set_anchors_preset(Control.PRESET_CENTER)
	resp_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	resp_box.offset_top = 44
	add_child(resp_box)
	resp_box.hide()
	_sorteia_mesa()
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/truco_bg.png"), "truco")
	_cima = Control.new(); _cima.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cima.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_cima)
	_cima.draw.connect(_draw_cima)
	_update_buttons(false)
	_run()

# ------------------------------------------------------------ REGRAS
func power(c: Dictionary) -> int:
	if c["r"] == manilha:
		return 100 + c["s"]
	return c["r"]

func nextv(v: int) -> int:
	return 3 if v == 1 else v + 3

func _deal() -> void:
	var deck := []
	for r in RANKS.size():
		for s in SUITS.size():
			deck.append({"r": r, "s": s})
	deck.shuffle()
	hands = [[deck.pop_back(), deck.pop_back(), deck.pop_back()], [deck.pop_back(), deck.pop_back(), deck.pop_back()]]
	vira = deck.pop_back()
	manilha = (vira["r"] + 1) % RANKS.size()
	value = 1; raiser = -1; tricks = []; hist = []; hand_over = false; hand_winner = -1; played = [null, null]
	Sfx.play("embaralhar")

func _hand_decided() -> int:
	# melhor de 3 rodadas: vencedor da mão, -1 se ainda não decidiu, -2 se empatou tudo (ninguém pontua)
	var w := [0, 0]
	for t in tricks:
		if t >= 0: w[t] += 1
	if w[0] >= 2: return 0
	if w[1] >= 2: return 1
	var n := tricks.size()
	if n >= 2:
		if tricks[0] == -1 and tricks[1] >= 0: return tricks[1]
		if tricks[0] >= 0 and tricks[1] == -1: return tricks[0]
	if n == 3:
		if tricks[2] == -1:
			return tricks[0] if tricks[0] >= 0 else -2
		return tricks[2]
	return -1

func _run() -> void:
	_fala(1, "ini")
	await _wait(0.6)
	await _espera_voz(4.0)
	await _wait(0.5)
	_escreve(_frase_jeito())
	await _wait(1.9)
	while score[0] < target and score[1] < target:
		# faltou luz bem na mão decisiva (uma vez por partida, às vezes)
		if not sem_apagao and not _apagou and maxi(score[0], score[1]) >= target - 1 and randf() < 0.3:
			_apagou = true
			Sfx.play("apagao", -1)
			var breu := ColorRect.new(); breu.color = Color(0, 0, 0, 0.0); breu.mouse_filter = Control.MOUSE_FILTER_STOP
			add_child(breu); breu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var lb := UiTheme.label("FALTOU LUZ!", 34, UiTheme.YELLOW, 4); lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; breu.add_child(lb); lb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			create_tween().tween_property(breu, "color:a", 0.96, 0.25)
			await _wait(2.4)
			Sfx.music(_prev_music if _prev_music != "" else "bar")
			finished.emit({"win": false, "pts": score.duplicate(), "apagao": true})
			return
		_deal()
		_update_buttons(false)
		queue_redraw()
		_say_msg("Nova mão! Vira: %s de %s. Manilha: %s." % [RANKS[vira["r"]], SUITS[vira["s"]], RANKS[manilha]], UiTheme.YELLOW)
		await _wait(0.9)
		_palpite()
		onze = -1
		if target >= 12:
			if score[0] == target - 1 and score[1] == target - 1: onze = 2
			elif score[0] == target - 1: onze = 0
			elif score[1] == target - 1: onze = 1
		if onze >= 0 and not await _mao_de_onze():
			# alguém correu da mão de onze
			queue_redraw()
			mao = 1 - mao
			await _wait(1.4)
			continue
		var leader := mao
		for t in 3:
			played = [null, null]
			_say_msg(["1ª RODADA", "2ª RODADA", "3ª RODADA: essa decide!"][t] + ("  •  você começa" if leader == 0 else "  •  %s começa" % opp_nome), UiTheme.CREAM)
			var first := leader
			var second := 1 - leader
			await _turn(first)
			if hand_over or _closed: break
			await _turn(second)
			if hand_over or _closed: break
			await _wait(0.6)
			var p0 := power(played[0]); var p1 := power(played[1])
			var res := -1
			if p0 > p1: res = 0
			elif p1 > p0: res = 1
			tricks.append(res)
			hist.append([played[0], played[1]])
			Sfx.play("carta", -4)
			if res >= 0: leader = res
			var hw := _hand_decided()
			var m := tricks.count(0); var d := tricks.count(1)
			if res == -1:
				_say_msg("CANGOU! " + ("Quem fizer a próxima leva a mão." if t == 0 or hw == -1 else ("Ninguém pontua." if hw == -2 else "Vale quem fez a 1ª.")), UiTheme.CREAM)
				if hw < 0: _fala(1, "cangou", false)
			elif hw >= 0 and t == 1 and maxi(m, d) == 2:
				_say_msg("%s fez as duas primeiras: nem precisa da 3ª!" % ("VOCÊ" if res == 0 else opp_nome.to_upper()), UiTheme.GREEN if res == 0 else UiTheme.RED)
			elif hw < 0 and m == 1 and d == 1:
				_say_msg("1 a 1! A 3ª rodada decide.", UiTheme.YELLOW)
				if res == 1: _fala(1, "vaza", false)
			else:
				_say_msg("Você fez a %dª rodada!" % (t + 1) if res == 0 else "%s fez a %dª rodada." % [opp_nome, t + 1], UiTheme.GREEN if res == 0 else UiTheme.RED)
				if t == 0 and res == 1 and randf() < 0.6: _fala(1, "primeira", false)
			await _wait(1.2)
			if hw != -1:
				hand_winner = hw
				break
		if _closed:
			return
		if hand_winner < 0:   # as três cangaram
			await _espera_voz()
			mao = 1 - mao
			await _wait(0.6)
			continue
		score[hand_winner] += value
		await _espera_voz(2.6)
		var fim: bool = score[hand_winner] >= target
		if hand_winner == 0:
			cseq += 1; cseq_t = 0.0
			_peru_reage("festa")
			if cseq >= 2: Sfx.play("combo", -6)
			_estoura("+%d" % value, "PONTO SEU!" if value == 1 else "PONTOS SEUS!", Color("2fb457"), Vector2(size.x * 0.5, size.y * 0.42), 44)
			_say_msg("Você ganhou a mão! +%d" % value, UiTheme.GREEN)
			if value >= 3: Sfx.play("vitoria", -4)
			# quem comenta a MÃO; a partida tem a fala dela depois
			if not fim:
				if value >= 3 and randf() < 0.5 and (FALAS[_eu()] as Dictionary).has("ganhou"): _fala(0, "ganhou")
				elif not hand_over: _fala(1, "perdeu")
		else:
			cseq = 0
			_peru_reage("triste")
			_estoura("+%d" % value, "PRO %s" % opp_nome.to_upper(), Color("ff5a3c"), Vector2(size.x * 0.5, size.y * 0.42), 44)
			_say_msg("%s ganhou a mão. +%d pra ele" % [opp_nome, value], UiTheme.RED)
			if not fim and not hand_over: _fala(1, "ganhou")
		queue_redraw()
		mao = 1 - mao
		await _wait(1.6)
		await _espera_voz()
	var win: bool = score[0] >= target
	_say_msg("VOCÊ VENCEU O TRUCO!" if win else "%s venceu a partida." % opp_nome, UiTheme.YELLOW if win else UiTheme.RED)
	_estoura("GANHOU!" if win else "PERDEU!", "%d a %d" % [score[0], score[1]], Color("ff9a1f") if win else Color("8a4ce0"), size * Vector2(0.5, 0.42), 50, 1.9)
	if not win: _fala(1, "venceu")
	await _wait(1.9)
	await _espera_voz()
	Sfx.music(_prev_music if _prev_music != "" else "bar")
	finished.emit({"win": win, "pts": score.duplicate()})

func _turn(who: int) -> void:
	if who == 1:
		await _wait(0.7)
		if _can_raise(1) and _ai_wants_truco():
			await _truco_flow(1)
			if hand_over: return
		var idx := _ai_pick_card()
		_play(1, idx)
		return
	# jogador
	while true:
		_update_buttons(true)
		var a: Array = await _await_act()
		_update_buttons(false)
		if a[0] == "card":
			if a[1] < hands[0].size():
				_play(0, a[1])
				return
		elif a[0] == "truco" and _can_raise(0):
			await _truco_flow(0)
			if hand_over: return
		elif a[0] == "run":
			_say_msg("Você correu. Firmino leva %d." % value, UiTheme.RED)
			_fala(1, "correu")
			hand_over = true; hand_winner = 1
			return

func _await_act() -> Array:
	if autoplay:
		await _wait(1.0 if GS.demo else 0.2)
		if randf() < 0.12 and _can_raise(0): return ["truco", 0]
		return ["card", randi() % hands[0].size()]
	waiting_player = true
	var r: Array = await _act
	waiting_player = false
	return r

func _play(who: int, idx: int) -> void:
	var c: Dictionary = hands[who][idx]
	hands[who].remove_at(idx)
	played[who] = c
	Sfx.play("carta")
	if c["r"] == manilha:   # manilha na mesa sempre faz barulho
		var s_: int = c["s"]
		_estoura(APELIDO[s_], "", [Color("ff9a1f"), Color("3aa0f0"), Color("ff3f86"), Color("8a4ce0")][s_], Vector2(size.x * 0.5 + (125.0 if who == 1 else -125.0), 150.0), 34 if s_ == 3 else 25, 1.1)
		if s_ == 3: _fala(who, "zap", false)
	queue_redraw()
	for b in card_btns: b.queue_redraw()

func _can_raise(who: int) -> bool:
	return onze < 0 and value < 12 and raiser != who

## Mão de onze: devolve true se a mão vai ser jogada, false se alguém correu (ponto já marcado).
func _mao_de_onze() -> bool:
	if onze == 2:
		_say_msg("MÃO DE FERRO! 11 a 11: vale 1 e ninguém pode trucar.", UiTheme.YELLOW)
		_escreve("Onze a onze, sô. Reza pra Nossa Senhora do Zap." if opp_pid == "firmino" else "Agora é tudo ou nada.")
		await _wait(1.6)
		return true
	if onze == 0:
		_say_msg("MÃO DE ONZE! Olhe suas cartas: jogar vale 3, correr dá 1 pro Firmino.", UiTheme.YELLOW)
		if opp_pid == "firmino" and _eu() != "adilson": _escreve("Ih, tá na mão de onze. Vai encarar ou vai pedir pinico?")
		else: _fala(1, "onze")
		queue_redraw()
		for b in card_btns: b.queue_redraw()
		var r: String = await _player_choice([["JOGAR (vale 3)", "accept"], ["Correr (Firmino +1)", "run"]])
		if r == "run":
			score[1] += 1
			_say_msg("Você correu da mão de onze. Firmino +1.", UiTheme.RED)
			await _espera_voz(4.2)
			_fala(1, "correu")
			return false
		value = 3
		_say_msg("Vai pra cima! Valendo 3, sem truco.", UiTheme.GREEN)
		await _wait(0.8)
		return true
	# Firmino na mão de onze
	var s := _ai_strength()
	if s >= 0.5 or randf() < 0.25:
		value = 3
		_say_msg("Firmino está na mão de onze e topou jogar: vale 3!", UiTheme.RED)
		_fala(1, "desce")
		await _wait(1.4)
		return true
	score[0] += 1
	_say_msg("Firmino correu da mão de onze! Você +1.", UiTheme.GREEN)
	_fala(1, "corre")
	return false

func _player_choice(opts: Array) -> String:
	if autoplay:
		await _wait(1.0 if GS.demo else 0.2)
		return opts[randi() % opts.size()][1]
	for c in resp_box.get_children(): c.queue_free()
	var result := [""]
	for o in opts:
		var b := Button.new(); b.text = o[0]; b.custom_minimum_size = Vector2(130, 40)
		if o[1] == "accept":
			UiTheme.relevo(b, UiTheme.B_OK)
		var kind: String = o[1]
		b.pressed.connect(func(): result[0] = kind; resp_box.hide(); _act.emit("resp", 0))
		resp_box.add_child(b)
	resp_box.show()
	_update_buttons(false)
	await _act
	return result[0]

## Pedido de truco/aumento. caller pede; o outro responde (aceitar, correr ou aumentar).
func _truco_flow(caller: int) -> void:
	var proposer := caller
	var proposed := nextv(value)
	while true:
		var shout: String = RAISE_NAME[proposed]
		await _espera_voz(2.0)
		_fala(proposer, proposed)
		var dito: String = fala_eu if proposer == 0 else fala_opp
		# o grito vira balão de efeito: palavra grande + o resto da provocação
		var corte := dito.find(" ") + 1 if dito.begins_with("É ") else 0
		var fim_p := dito.find(" ", corte)
		var resto := dito.substr(fim_p + 1).to_upper() if fim_p > 0 else ""
		if resto.contains("!"): resto = resto.substr(0, resto.find("!") + 1)
		_estoura(shout, resto if resto.length() <= 22 else "", {3: Color("ff5a3c"), 6: Color("8a4ce0"), 9: Color("3aa0f0"), 12: Color("ff3f86")}[proposed],
			Vector2(size.x * 0.5, size.y * (0.56 if proposer == 0 else 0.34)), 46, 1.7)
		_peru_reage("tenso")
		_say_msg("%s pediu %s" % ["Você" if proposer == 0 else opp_nome, shout], UiTheme.RED)
		Sfx.play("soco_mesa", -5)
		queue_redraw()
		await _wait(1.0)
		var resp := ""
		if proposer == 0:
			resp = _ai_respond(proposed)
			await _espera_voz()
			await _wait(0.4)
			match resp:
				"accept": _fala(1, "desce")
				"run":
					if opp_pid == "firmino" and bebado in [1, 2]: _escreve("Com esse bafo de cachaça ele tá trucando com fé. Deixa.")
					else: _fala(1, "corre")
				"raise": pass
		else:
			resp = await _player_respond(proposed)
			await _espera_voz()
			if resp == "accept": _fala(0, "desce")
			elif resp == "run": _fala(0, "corre")
		if resp == "run":
			hand_over = true
			hand_winner = proposer
			_say_msg(("Firmino correu! Você leva %d." if proposer == 0 else "Você correu. Firmino leva %d.") % value, UiTheme.YELLOW)
			await _wait(0.8)
			return
		if resp == "accept":
			value = proposed
			raiser = proposer
			_say_msg("Valendo %d!" % value, UiTheme.YELLOW)
			queue_redraw()
			await _wait(0.6)
			return
		# aumentou: aceita o anterior e pede mais
		value = proposed
		raiser = proposer
		proposer = 1 - proposer
		proposed = nextv(value)
		if proposed > 12:
			return

func _player_respond(proposed: int) -> String:
	if autoplay:
		await _wait(1.0 if GS.demo else 0.2)
		return ["accept", "accept", "run", "raise"][randi() % (4 if proposed < 12 else 3)]
	for c in resp_box.get_children(): c.queue_free()
	var opts := [["Aceitar (%d)" % proposed, "accept"], ["Correr", "run"]]
	if proposed < 12:
		opts.append([RAISE_NAME[nextv(proposed)], "raise"])
	var result := [""]
	for o in opts:
		var b := Button.new(); b.text = o[0]; b.custom_minimum_size = Vector2(110, 40)
		if o[1] == "raise":
			UiTheme.relevo(b, UiTheme.B_OK)
		var kind: String = o[1]
		b.pressed.connect(func(): result[0] = kind; resp_box.hide(); _act.emit("resp", 0))
		resp_box.add_child(b)
	resp_box.show()
	_update_buttons(false)
	await _act
	return result[0]

# ------------------------------------------------------------ IA DO FIRMINO
func _norm(c: Dictionary) -> float:
	if c["r"] == manilha:
		return 0.9 + c["s"] * 0.033
	return c["r"] / 9.0 * 0.82

func _ai_strength() -> float:
	var h: Array = hands[1]
	if h.is_empty():
		return 0.5
	var best := 0.0; var sum := 0.0
	for c in h:
		var n := _norm(c); sum += n; best = maxf(best, n)
	var s := best * 0.6 + (sum / h.size()) * 0.4
	var won := tricks.count(1); var lost := tricks.count(0)
	s += 0.15 * won - 0.18 * lost
	if played[0] != null and not h.is_empty():
		# já sabe a carta do adversário nesta vaza
		var can_beat := false
		for c in h:
			if power(c) > power(played[0]): can_beat = true
		s += 0.12 if can_beat else -0.2
	return clampf(s, 0.0, 1.0)

func _ai_wants_truco() -> bool:
	var s := _ai_strength()
	var bluff := 0.25 if tilt else 0.1
	match jeito:
		"blefador": bluff += 0.2
		"medroso": bluff = 0.02; s -= 0.08
		"invocado": bluff += 0.06; s += 0.06
	if value > 1:
		return s > 0.85 or randf() < bluff * 0.4
	return s > 0.7 or randf() < bluff

func _ai_respond(proposed: int) -> String:
	var s := _ai_strength()
	var acc := 0.38 if tilt else 0.5
	# bebeu um pouco: o truco sai com convicção e o Firmino corre mais fácil
	if bebado in [1, 2]:
		acc += 0.07 * bebado
	var rai := 0.68 if tilt else 0.8
	acc += (proposed - 3) * 0.03
	var paga := 0.3 if tilt else 0.18
	match jeito:
		"blefador": acc += 0.06; rai -= 0.08      # grita muito, mas não aguenta grito
		"medroso": acc += 0.13; rai += 0.08; paga = 0.04
		"invocado": acc -= 0.14; rai -= 0.08; paga += 0.15
	# leitura de blefe: às vezes paga pra ver
	if s < acc and randf() < paga:
		return "accept"
	if s >= rai and proposed < 12:
		return "raise"
	if s >= acc:
		return "accept"
	return "run"

func _ai_pick_card() -> int:
	var h: Array = hands[1]
	var order := range(h.size())
	if jeito == "sono" and randf() < 0.28: return randi() % h.size()      # jogou dormindo
	order.sort_custom(func(a, b): return power(h[a]) < power(h[b]))
	if played[0] != null:
		# responde: menor carta que ganha; senão a menor
		for i in order:
			if power(h[i]) > power(played[0]):
				return i
		return order[0]
	# começa a vaza
	if tricks.size() == 0:
		return order[order.size() / 2] if h.size() == 3 else order[0]
	if tricks.count(1) > 0:
		return order[0]
	return order[order.size() - 1]

# ------------------------------------------------------------ UI
func _update_buttons(on: bool) -> void:
	for i in 3:
		card_btns[i].disabled = not on or i >= hands[0].size()
		card_btns[i].visible = i < hands[0].size()
		card_btns[i].queue_redraw()
	b_truco.disabled = not on or not _can_raise(0)
	b_truco.text = RAISE_NAME.get(nextv(value), "DOZE!") if value < 12 else "—"
	b_correr.disabled = not on

func _say_msg(t: String, c: Color) -> void:
	msg = t.replace("Firmino", opp_nome); msg_col = c
	queue_redraw()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _process(_d: float) -> void:
	cseq_t += _d; _fo_t += _d; _fe_t += _d; _t += _d; _pf_t += _d; _ph_t += _d
	if _peru_h != "torce" and _ph_t > 2.6: _peru_h = "torce"
	for e in _est: e["t"] = float(e["t"]) + _d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	queue_redraw()
	if _cima: _cima.queue_redraw()
	if bebado >= 3:
		for b in card_btns: b.queue_redraw()

## Quem está do outro lado: fala mexendo a boca, pisca, respira, e fica tenso quando o jogo aperta.
func _oponente() -> void:
	var fala: bool = _fo_t < 0.4 or (_fo_t < 6.0 and Sfx.voice.playing and _fe_t > _fo_t) or (_fo_t < 1.6 and not Sfx.voice.playing and fala_opp != "")
	var by := sin(_t * 1.9) * 1.6; var r := Rect2(8, 42 + by, 108, 108 - by)
	var tex: Texture2D = null; var src := Rect2()
	match opp_pid:
		"firmino": tex = Vivo.tx("res://assets/ui/minigames/truco/firmino_fala.png"); src = Rect2(([1, 2, 3, 2, 4, 5][int(_t * 9.0) % 6] if fala else (7 if fmod(_t, 3.4) < 0.18 else ([0, 8][int(_t / 2.7) % 2]))) * 256, 0, 256, 256)
		"nelsinho": tex = Vivo.tx("res://assets/ui/minigames/moeda/nelsinho.png"); src = Rect2((int(_t * 9.0) % 9 if fala else [0, 6, 7, 6][int(_t * 1.3) % 4]) * 224, 0, 224, 224)
		_:
			tex = Vivo.tx("res://assets/portraits/%s.png" % opp_pid)
			if tex == null: tex = Vivo.tx("res://assets/portraits/firmino.png")
			src = Rect2(Vector2.ZERO, tex.get_size())
			if fala: r.position.y -= absf(sin(_t * 11.0)) * 3.0; r.position.x += sin(_t * 7.0) * 1.5
			else: r.position.x += sin(_t * 0.8) * 2.0
	draw_texture_rect_region(tex, r, src)

func _peru_desenha(W: float) -> void:
	# busto do palpiteiro, na beira da mesa, entre o placar das rodadas e os botões
	var q: int = PERUS[peru]; var a: Array = [0, [0, 1, 2, 1][int(_t * 4.0) % 4], 0.0]
	match _peru_h:
		"festa": a = [0, mini(int(_ph_t * 14.0), 4) if _ph_t < 0.36 else 4 + int(_ph_t * 9.0) % 5, absf(sin(_ph_t * 7.0)) * 6.0]
		"triste": a = [1, mini(int(_ph_t * 10.0), 8) if _ph_t < 1.4 else 7 + int(_t * 2.0) % 2, 0.0]
		"tenso": a = [1, 3, absf(sin(_t * 16.0)) * 1.5]
		_: if q == 5: a = [0, [3, 8, 3, 7][int(_t * 3.0) % 4], 0.0]
	draw_texture_rect_region(Vivo.tx("res://assets/ui/minigames/torcida.png"), Rect2(W - 156, 172 - float(a[2]), 150, 98), Rect2(int(a[1]) * 160, (q * 2 + int(a[0])) * 144, 160, 104))

var _bg: Texture2D
func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg == null: _bg = load("res://assets/ui/minigames/truco_bg.png")
	var kf: Array = Vivo.cobre(_bgv, W, H); var k: float = kf[0]; var off: Vector2 = kf[1]
	# sombra do ventilador de teto girando em cima da mesa, fumaça do cinzeiro e a mosca da casa
	for i in 3:
		var an := _t * 1.7 + TAU * i / 3.0; var c0 := off + Vector2(344, 190) * k
		draw_colored_polygon(PackedVector2Array([c0, c0 + Vector2.from_angle(an) * 230.0 * k, c0 + Vector2.from_angle(an + 0.2) * 230.0 * k]), Color(0, 0, 0, 0.10))
	Vivo.fumaca(self, off + Vector2(462, 288) * k, k, _t, Color(0.9, 0.88, 0.85), 6, 60.0)
	Vivo.poeira(self, Rect2(0, 60, 688, 300), k, off, _t, 12)
	Vivo.mosca(self, k, off, Vector2(330, 150), _t, 60.0)
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.12))
	MgUi.faixa(self, 0, 52, W)
	# placar
	_text("VOCÊ %d  x  %d %s" % [score[0], score[1], opp_nome.to_upper()], Vector2(W / 2 + 40, 26), 18, UiTheme.YELLOW)
	_text("Partida até %d  •  Valendo %d  •  Prêmio: %s" % [target, value, stake], Vector2(W / 2 + 40, 44), 11, UiTheme.CREAM)
	# Firmino
	_text_left("Seu Firmino" if opp_pid == "firmino" else opp_nome, Vector2(12, 34), 15, UiTheme.YELLOW)
	_oponente()
	_peru_desenha(W)
	for i in hands[1].size():
		_card_back(Rect2(W / 2 - 52 + i * 36, 52, 30, 44))
	# vira
	if not vira.is_empty():
		_text("Vira", Vector2(60, H / 2 - 20), 11, UiTheme.CREAM)
		_card(Rect2(34, H / 2 - 15, 52, 74), vira, false)
		_text("Manilha: %s" % RANKS[manilha], Vector2(60, H / 2 + 76), 12, UiTheme.YELLOW)
	_rodadas(W)
	# cartas na mesa
	if played[1] != null: _carta_mesa(Rect2(W / 2 + 6, 117, 54, 78), played[1], opp_nome.to_upper())
	if played[0] != null: _carta_mesa(Rect2(W / 2 - 60, 117, 54, 78), played[0], "VOCÊ")
	if msg != "": _placa(msg, Vector2(W / 2, 212), msg_col)
	MgUi.combo(self, Vector2(size.x * 0.5 - 150, size.y * 0.5), cseq, cseq_t)

## Placar da mão: as 3 rodadas sempre à vista, com as cartas que já saíram e quem fez cada uma.
func _rodadas(W: float) -> void:
	var lw := 58.0
	var r := Rect2(W - lw * 3 - 22, 60, lw * 3 + 12, 112)
	var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.07, 0.04, 0.82); st.set_corner_radius_all(10)
	st.border_color = Color("e0a83a"); st.set_border_width_all(2)
	draw_style_box(st, r)
	_text("MELHOR DE 3 RODADAS", Vector2(r.get_center().x, r.position.y + 17), 13, UiTheme.YELLOW)
	var agora := tricks.size() if hand_winner == -1 and not hand_over else -1
	for i in 3:
		var c := Rect2(r.position.x + 6 + i * lw, r.position.y + 23, lw - 3, 84)
		var feito: bool = i < tricks.size()
		var cor := Color(1, 1, 1, 0.10)
		if feito: cor = Color("2f8f46") if tricks[i] == 0 else (Color("a8322a") if tricks[i] == 1 else Color("8a7a62"))
		var sc := StyleBoxFlat.new(); sc.bg_color = cor; sc.set_corner_radius_all(6)
		if i == agora: sc.border_color = Color(UiTheme.YELLOW, 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.006)); sc.set_border_width_all(2)
		draw_style_box(sc, c)
		_text("%dª" % (i + 1), Vector2(c.get_center().x, c.position.y + 16), 15, UiTheme.CREAM)
		if feito:
			_mini(Rect2(c.position + Vector2(4, 22), Vector2(22, 31)), hist[i][0], tricks[i] == 1)
			_mini(Rect2(c.position + Vector2(29, 22), Vector2(22, 31)), hist[i][1], tricks[i] == 0)
			_text("VOCÊ" if tricks[i] == 0 else ("ELE" if tricks[i] == 1 else "CANGOU"), Vector2(c.get_center().x, c.position.y + 74), 13, Color.WHITE)
		elif hand_winner >= 0 or hand_over: _text("—", Vector2(c.get_center().x, c.position.y + 50), 16, Color(1, 1, 1, 0.5))

func _carta_mesa(r: Rect2, c: Dictionary, dono: String) -> void:
	_card(r, c, false)
	_text(dono, Vector2(r.get_center().x - 4, r.position.y - 3) if dono == "VOCÊ" else Vector2(r.get_center().x + 4, r.position.y - 3), 13, UiTheme.CREAM)

func _mini(r: Rect2, c, perdeu: bool) -> void:
	if c == null: return
	draw_rect(r, Color("f6efdf") if not perdeu else Color("a89c88"))
	draw_rect(r, UiTheme.YELLOW if c["r"] == manilha else Color("5a4a3a"), false, 1.5)
	var col := Color("c0302a") if c["s"] in [0, 2] else Color("1a1a1a")
	draw_string(_font, r.position + Vector2(3, 14), RANKS[c["r"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)
	_suit(self, c["s"], r.position + Vector2(r.size.x * 0.58, 22), 5.5, col)

## Recado da mesa numa plaquinha, pra não brigar com o fundo.
func _placa(t: String, c: Vector2, col: Color) -> void:
	var fs := MgUi.cabe(t, 400.0, 16)
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.07, 0.04, 0.85); st.set_corner_radius_all(11)
	st.border_color = Color(col, 0.9); st.set_border_width_all(2)
	draw_style_box(st, Rect2(c.x - w / 2 - 14, c.y - 12, w + 28, 24))
	draw_string(_font, Vector2(c.x - w / 2, c.y + fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col.lightened(0.25))

## Balões e estouros ficam numa camada por cima das cartas e dos botões.
## Aqui os balões são da própria mesa: nada de TUM! por cima do TRUCO!
func onde_onomato() -> Vector2: return Vector2(-1, -1)

func _draw_cima() -> void:
	var W := size.x; var H := size.y
	if fala_opp != "" and _fo_t < 4.2:
		MgUi.balao(_cima, Vector2(118, 84), fala_opp, 215.0, 15, 1, clampf(_fo_t / 0.16, 0.0, 1.0), Color("a8322a"))
	if peru_fala != "" and _pf_t < 3.6 and _fe_t > 0.0:
		MgUi.balao(_cima, Vector2(W - 124, 208), peru_fala, 170.0, 14, -1, clampf(_pf_t / 0.16, 0.0, 1.0), Color("6a5a3a"))
	if fala_eu != "" and _fe_t < 3.4:
		MgUi.balao(_cima, Vector2(W * 0.5 - 235, H - 52), fala_eu, 165.0, 15, 0, clampf(_fe_t / 0.16, 0.0, 1.0), Color("2f78a8"))
	for e in _est: MgUi.estouro(_cima, e["c"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"], e["sub"])

var _cima: Control

func _draw_card_on(b: Button, i: int) -> void:
	if i >= hands[0].size():
		return
	var r := Rect2(Vector2.ZERO, b.size)
	var c: Dictionary = hands[0][i]
	_card_ci(b, r, c, b.disabled and waiting_player == false)

func _card(r: Rect2, c: Dictionary, dim: bool) -> void:
	_card_ci(self, r, c, dim)

func _card_ci(ci: CanvasItem, r: Rect2, c: Dictionary, dim: bool) -> void:
	if bebado >= 3 and ci != self:
		# chumbado: a carta embaça e dobra (visão dupla)
		var sh := Vector2(4.0 * sin(Time.get_ticks_msec() * 0.003), 2.0)
		_card_face(ci, Rect2(r.position + sh, r.size), c, dim, 0.35)
		_card_face(ci, r, c, dim, 0.75)
		return
	_card_face(ci, r, c, dim, 1.0)

func _card_face(ci: CanvasItem, r: Rect2, c: Dictionary, dim: bool, a: float) -> void:
	var is_m: bool = c["r"] == manilha
	ci.draw_rect(r.grow(1), Color(0, 0, 0, 0.5 * a))
	ci.draw_rect(r, Color(Color("f6efdf") if not dim else Color("cfc6b4"), a))
	ci.draw_rect(r, Color(UiTheme.YELLOW if is_m else Color("5a4a3a"), a), false, 3.0 if is_m else 1.5)
	var red: bool = c["s"] in [0, 2]
	var col := Color(Color("c0302a") if red else Color("1a1a1a"), a)
	var fs := int(r.size.y * 0.26)
	ci.draw_string(_font, r.position + Vector2(5, fs + 2), RANKS[c["r"]], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	_suit(ci, c["s"], r.get_center() + Vector2(0, r.size.y * 0.12), r.size.x * 0.22, col)
	if is_m:
		ci.draw_string(_font, r.position + Vector2(4, r.size.y - 5), "MANILHA", HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(7, int(r.size.y * 0.09)), Color("9a6a00"))

func _suit(ci: CanvasItem, s: int, c: Vector2, k: float, col: Color) -> void:
	match s:
		0: # ouros
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k * 0.75, 0), c + Vector2(0, k), c + Vector2(-k * 0.75, 0)]), col)
		2: # copas
			ci.draw_circle(c + Vector2(-k * 0.45, -k * 0.25), k * 0.5, col)
			ci.draw_circle(c + Vector2(k * 0.45, -k * 0.25), k * 0.5, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.93, -k * 0.1), c + Vector2(k * 0.93, -k * 0.1), c + Vector2(0, k)]), col)
		1: # espadas
			ci.draw_circle(c + Vector2(-k * 0.42, k * 0.15), k * 0.45, col)
			ci.draw_circle(c + Vector2(k * 0.42, k * 0.15), k * 0.45, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.85, k * 0.05), c + Vector2(k * 0.85, k * 0.05), c + Vector2(0, -k)]), col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, k * 0.2), c + Vector2(k * 0.3, k), c + Vector2(-k * 0.3, k)]), col)
		3: # paus
			ci.draw_circle(c + Vector2(0, -k * 0.45), k * 0.4, col)
			ci.draw_circle(c + Vector2(-k * 0.45, k * 0.12), k * 0.4, col)
			ci.draw_circle(c + Vector2(k * 0.45, k * 0.12), k * 0.4, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 0), c + Vector2(k * 0.3, k), c + Vector2(-k * 0.3, k)]), col)

func _card_back(r: Rect2) -> void:
	draw_rect(r, Color("8a1d1d"))
	draw_rect(r.grow(-3), Color("b0302a"), false, 1.5)
	draw_rect(r, Color("f6efdf"), false, 1.5)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _text_left(s: String, p: Vector2, fs: int, col: Color) -> void:
	draw_string_outline(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _exit_tree() -> void:
	_closed = true
