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
var firmino_line := ""
## Adversário (campeonato): quem senta do outro lado. Padrão: Seu Firmino.
var opp_pid := "firmino"
var opp_nome := "Firmino"
var sem_apagao := false
const FALAS_GEN := {
	"ini": ["Valendo. E sem choro depois.", "Embaralha direito, que eu tô de olho.", "Hoje eu tô com a mão boa, hein."],
	"perdeu": ["Sorte. Pura sorte.", "Essa eu deixei.", "Calma que o jogo é comprido."],
	"ganhou": ["Senta e aprende!", "Mais um ponto pro pai.", "Tá fácil hoje."],
	"correu": ["Correu, frango!", "Fugiu? Obrigado pelo ponto."],
}
func _fala_opp(tipo: String, original: String) -> String:
	if opp_pid == "firmino": return original
	var L: Array = FALAS_GEN.get(tipo, FALAS_GEN["ini"])
	return L[randi() % L.size()]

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
	b_truco.add_theme_stylebox_override("normal", UiTheme.tex("btn_hi", 7, 12, 6, 12, 8))
	b_truco.pressed.connect(func(): if waiting_player: _act.emit("truco", 0))
	side.add_child(b_truco)
	b_correr = Button.new(); b_correr.text = "Correr"; b_correr.custom_minimum_size = Vector2(110, 30)
	b_correr.pressed.connect(func(): if waiting_player: _act.emit("run", 0))
	side.add_child(b_correr)
	resp_box = HBoxContainer.new()
	resp_box.set_anchors_preset(Control.PRESET_CENTER)
	resp_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	resp_box.offset_top = 30
	add_child(resp_box)
	resp_box.hide()
	var pt := TextureRect.new()
	pt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pt.texture = load("res://assets/portraits/%s.png" % opp_pid) if ResourceLoader.exists("res://assets/portraits/%s.png" % opp_pid) else load("res://assets/portraits/firmino.png")
	pt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.position = Vector2(18, 16); pt.size = Vector2(60, 60)
	add_child(pt)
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
	value = 1; raiser = -1; tricks = []; hand_over = false; hand_winner = -1; played = [null, null]
	Sfx.play("embaralhar")

func _hand_decided() -> int:
	# retorna vencedor da mão ou -1 se ainda não decidido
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
			if tricks[0] >= 0: return tricks[0]
			return mao
		return tricks[2]
	return -1

func _run() -> void:
	firmino_line = ["Senta, magrelo, sô. Valendo %s.", "Embaralha direito, uai, que eu tô de olho. Valendo %s.", "Cê qué perder sentado ou em pé, minino? Valendo %s."][randi() % 3] % stake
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
		queue_redraw()
		_say_msg("Nova mão! Vira: %s de %s. Manilha: %s." % [RANKS[vira["r"]], SUITS[vira["s"]], RANKS[manilha]], UiTheme.YELLOW)
		await _wait(0.9)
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
			if res == -1:
				_say_msg("Empachou! Ninguém leva essa.", UiTheme.CREAM)
			else:
				_say_msg("Você levou a vaza!" if res == 0 else "Firmino levou a vaza.", UiTheme.GREEN if res == 0 else UiTheme.RED)
				Sfx.play("carta", -4)
				leader = res
			await _wait(0.9)
			var hw := _hand_decided()
			if hw >= 0:
				hand_winner = hw
				break
		if _closed:
			return
		if hand_winner < 0:
			hand_winner = mao
		score[hand_winner] += value
		if hand_winner == 0:
			cseq += 1; cseq_t = 0.0
			if cseq >= 2: Sfx.play("combo", -6)
			_say_msg("Você ganhou a mão! +%d" % value, UiTheme.GREEN)
			if value >= 3: Sfx.play("vitoria", -4)
			firmino_line = ["Uai, sô! Sorte de principiante!", "Tá bão, tá bão... a próxima cê num leva.", "Ô meu fio... aproveita, que dura pouco.", "Essa foi na sorte, mas tá valendo, sô."][randi() % 4]
			if value >= 3: if opp_pid == "firmino": Sfx.say("firmino", "cao")
		else:
			cseq = 0
			_say_msg("Firmino ganhou a mão. +%d pra ele" % value, UiTheme.RED)
			firmino_line = ["Senta aí e aprende, sô!", "Tchau, brigado!", "Véio é véio, uai! Brigado, vorta sempre!", "Mais um pra conta, magrelo.", "Isso aí é carta de pato, sô!"][randi() % 5]
			if value >= 3: if opp_pid == "firmino": Sfx.say("firmino", "aprende")
		queue_redraw()
		mao = 1 - mao
		await _wait(1.6)
	var win: bool = score[0] >= target
	_say_msg("VOCÊ VENCEU O TRUCO!" if win else "O Firmino venceu...", UiTheme.YELLOW if win else UiTheme.RED)
	await _wait(1.8)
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
			firmino_line = ["Correu, frango! Tchau, brigado!", "Correu? Ô dó, sô. Brigado pelo ponto!", "Fugiu igual pato da panela, uai!"][randi() % 3]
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
	queue_redraw()
	for b in card_btns: b.queue_redraw()

func _can_raise(who: int) -> bool:
	return onze < 0 and value < 12 and raiser != who

## Mão de onze: devolve true se a mão vai ser jogada, false se alguém correu (ponto já marcado).
func _mao_de_onze() -> bool:
	if onze == 2:
		_say_msg("MÃO DE FERRO! 11 a 11: vale 1 e ninguém pode trucar.", UiTheme.YELLOW)
		firmino_line = "Agora é no escuro, sô. Reza pra Nossa Senhora do Zap."
		await _wait(1.6)
		return true
	if onze == 0:
		_say_msg("MÃO DE ONZE! Olhe suas cartas: jogar vale 3, correr dá 1 pro Firmino.", UiTheme.YELLOW)
		firmino_line = "Ih, tá na de onze, magrelo. Vai encarar ou vai pedir pinico?"
		queue_redraw()
		for b in card_btns: b.queue_redraw()
		var r: String = await _player_choice([["JOGAR (vale 3)", "accept"], ["Correr (Firmino +1)", "run"]])
		if r == "run":
			score[1] += 1
			_say_msg("Você correu da mão de onze. Firmino +1.", UiTheme.RED)
			firmino_line = "Correu, frango! Tchau, brigado!"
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
		firmino_line = "Tô de onze e tô de zap, uai! Senta que lá vem."
		await _wait(1.4)
		return true
	score[0] += 1
	_say_msg("Firmino correu da mão de onze! Você +1.", UiTheme.GREEN)
	firmino_line = "Essa num presta nem pra forrar gaiola. Corro, sô."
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
			b.add_theme_stylebox_override("normal", UiTheme.tex("btn_hi", 7, 12, 6, 12, 8))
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
		if proposer == 0:
			_say_msg("Você gritou %s" % shout, UiTheme.RED)
			Sfx.say("adilson", "truco" if proposed == 3 else "seis")
			Sfx.play("soco_mesa", -6)
		else:
			_say_msg("Firmino gritou %s" % shout, UiTheme.RED)
			var gritos := {3: ["TRUCO, ladrão!", "TRUCO, pato!", "TRUCO, vagabundo sem-vergonha!", "TRUCO! Corre não, frango!"],
				6: ["SEIS, marreco!", "SEIS! Pede música, pato!"], 9: ["NOVE! Cê num aguenta, sô!", "NOVE, sem-vergonha!"], 12: ["DOZE! Agora é no osso, uai!", "DOZE, ladrão!"]}
			var g: Array = gritos.get(proposed, [shout])
			firmino_line = g[randi() % g.size()]
			if opp_pid == "firmino": Sfx.say("firmino", "truco" if proposed == 3 else "seis")
			Sfx.play("soco_mesa", -4)
		queue_redraw()
		await _wait(1.0)
		var resp := ""
		if proposer == 0:
			resp = _ai_respond(proposed)
			await _wait(0.6)
			match resp:
				"accept": firmino_line = ["Desce, sô!", "Cai dentro, pato!", "Aceito, minino. Num tenho medo de cara feia.", "Manda vê, que o zap tá aqui, uai!"][randi() % 4]
				"run": firmino_line = (["Ih, o magrelo bebeu e tá com cara de zap... corro, uai.", "Com esse bafo de cachaça ele tá trucando com fé. Deixa."][randi() % 2] if bebado in [1, 2] else ["Corro. Mas é estratégia, sô.", "Essa eu deixo... por educação.", "Tchau, brigado! A próxima é minha."][randi() % 3])
				"raise": pass
		else:
			resp = await _player_respond(proposed)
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
			b.add_theme_stylebox_override("normal", UiTheme.tex("btn_hi", 7, 12, 6, 12, 8))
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
	# leitura de blefe: às vezes paga pra ver
	if s < acc and randf() < (0.3 if tilt else 0.18):
		return "accept"
	if s >= rai and proposed < 12:
		return "raise"
	if s >= acc:
		return "accept"
	return "run"

func _ai_pick_card() -> int:
	var h: Array = hands[1]
	var order := range(h.size())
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

var _lg_src := ""
var _lg := ""
## Fora do Firmino, troca a fala mineira dele por uma genérica (uma nova a cada mudança).
func _linha_gen() -> String:
	if firmino_line != _lg_src:
		_lg_src = firmino_line
		var tipo := "ini"
		if firmino_line.contains("Correu") or firmino_line.contains("Fugiu"): tipo = "correu"
		elif firmino_line.contains("aprende") or firmino_line.contains("Tchau") or firmino_line.contains("conta"): tipo = "ganhou"
		elif firmino_line.contains("Sorte") or firmino_line.contains("leva") or firmino_line.contains("dura pouco"): tipo = "perdeu"
		_lg = _fala_opp(tipo, firmino_line)
	return _lg

func _say_msg(t: String, c: Color) -> void:
	msg = t.replace("Firmino", opp_nome); msg_col = c
	queue_redraw()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _process(_d: float) -> void:
	cseq_t += _d
	if cseq_t < 1.8: queue_redraw()
	if bebado >= 3:
		for b in card_btns: b.queue_redraw()

var _bg: Texture2D
func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg == null: _bg = load("res://assets/ui/minigames/truco_bg.png")
	MgUi.cover(self, _bg, W, H)
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.12))
	MgUi.faixa(self, 0, 52, W)
	# placar
	_text("VOCÊ %d  x  %d %s" % [score[0], score[1], opp_nome.to_upper()], Vector2(W / 2 + 40, 26), 18, UiTheme.YELLOW)
	_text("Partida até %d  •  Valendo %d  •  Prêmio: %s" % [target, value, stake], Vector2(W / 2 + 40, 44), 11, UiTheme.CREAM)
	# Firmino
	_text_left("Seu Firmino" if opp_pid == "firmino" else opp_nome, Vector2(84, 30), 13, UiTheme.YELLOW)
	_text_left(firmino_line if opp_pid == "firmino" else _linha_gen(), Vector2(84, 72), 12, UiTheme.CREAM)
	for i in hands[1].size():
		_card_back(Rect2(W / 2 - 52 + i * 36, 52, 30, 44))
	# vira
	if not vira.is_empty():
		_text("Vira", Vector2(60, H / 2 - 44), 11, UiTheme.CREAM)
		_card(Rect2(34, H / 2 - 38, 52, 74), vira, false)
		_text("Manilha: %s" % RANKS[manilha], Vector2(60, H / 2 + 52), 12, UiTheme.YELLOW)
	# vazas
	for i in 3:
		var col := Color(1, 1, 1, 0.2)
		if i < tricks.size():
			col = UiTheme.GREEN if tricks[i] == 0 else (UiTheme.RED if tricks[i] == 1 else UiTheme.CREAM)
		draw_circle(Vector2(W - 70 + i * 20, 80), 7, col)
	_text("vazas", Vector2(W - 50, 100), 10, UiTheme.CREAM)
	# cartas na mesa
	if played[1] != null: _card(Rect2(W / 2 - 26, 104, 48, 68), played[1], false)
	if played[0] != null: _card(Rect2(W / 2 - 20, 176, 48, 68), played[0], false)
	var any_card: bool = played[0] != null or played[1] != null
	_text(msg, Vector2(W / 2 + 190, 160) if any_card else Vector2(W / 2, 150), 14, msg_col)
	MgUi.combo(self, Vector2(size.x / 2, size.y * 0.36), cseq, cseq_t)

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
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _text_left(s: String, p: Vector2, fs: int, col: Color) -> void:
	draw_string_outline(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _exit_tree() -> void:
	_closed = true
