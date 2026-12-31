extends RefCounted
class_name Jornal
## O LINGUARUDO, o jornal do bairro (22/12/2026): fecha cada dia no lugar do texto da meia-noite.
## Manchete = a maior burrada (ou o maior feito) do dia, com foto; do lado, a lata, os classificados e o gancho de amanhã.

const DP := preload("res://scripts/semana/despejo.gd")
const DIAS := {2: "TERÇA", 3: "QUARTA", 4: "QUINTA", 5: "SEXTA", 6: "SÁBADO", 7: "DOMINGO"}
const TINTA := Color("2a2018")
const CLASSI := {
	2: "VENDO sogra com pouco uso. Tratar com Nelsinho, de costas.",
	3: "ALUGO Fusca pra casamento. A noiva senta atrás e empurra na subida.",
	4: "PERDI a paciência na fila do Zizico. Quem achar, pode ficar.",
	5: "COMPRO Del Rey. Pago pra não ver.",
	6: "PROCURA-SE navalha boa. Motivo: pessoal. Tratar com Beto.",
	7: "VENDO dois mil capinhas com glitter. Motivo: mudança de planos. Tratar com Beto.",
}
const TEMPO := {2: "Sol, com chance de cobrança.", 3: "Nublado. Falta de luz à noite, não por causa da chuva.", 4: "Choveu fiado.",
	5: "Abafado. Culpa do velório.", 6: "Calor de feijoada.", 7: "Céu limpo. Bigode sob risco."}
const AMANHA := {
	2: "O Padre ensaia a novena e o paredão testa o som. Na mesma rua.",
	3: "Tem sargento perguntando pelo Adilson na padaria. E ele não quer pão.",
	4: "O Seu Juvêncio Pindura passou mal ao ver a própria conta no bar.",
	5: "Feijoada, pagode e flashback na mesma noite. O Naldo prometeu cantar. É ameaça.",
	6: "Oito da noite, o Beto conta a lata. Leve lenço. E cuidado com o bigode.",
}
const SUB_RUIM := ["%s nega tudo. A foto, não.", "Procurado pela reportagem, %s correu.", "A família {d} pede privacidade. O bairro pede detalhe.",
	"%s diz que foi mal interpretado. Foi filmado.", "Testemunhas pedem bis. %s pede silêncio.", "Dona Cotinha viu tudo. Até o que %s ainda não fez."]
const SUB_BOM := ["O bairro ainda não sabe lidar com %s acertando.", "%s acertou. Técnicos investigam.", "Dona Cotinha chegou a elogiar %s. Já passa bem.",
	"%s pede que não vire costume."]
const FINAL := {
	true: ["O BAR FICA!", "O fiado também. O Beto saiu sem o bar. O Firmino pagou uma rodada. Ninguém tem foto, então ninguém acredita."],
	false: ["VIROU CAPINHA", "O bairro acordou, pediu uma gelada e saiu com película 3D. O Osvaldo é o novo consultor."],
}

## guarda o melhor momento do dia (a burrada já é guardada pelo main)
static func anota(title: String, moral: int, pid: String) -> void:
	if GS.step != "semana" or moral < 6: return
	var p: Dictionary = GS.f("proeza", {})
	var d := int(GS.f("dia", 2))
	if int(p.get("dia", 0)) != d or moral > int(p.get("moral", 0)): GS.setf("proeza", {"dia": d, "quem": pid, "t": title, "moral": moral})

static func edicao(d: int, final := false) -> Dictionary:
	if final:
		var ok := bool(GS.f("bar_salvo", false))
		if GS.f("dono_bairro", false): return {"m": "VIRA-LATA É DONO DE TUDO", "s": "Bairro inteiro deve aluguel a cachorro. Moradores correm pra comprar espetinho. O Cícero dobrou o preço.", "art": "res://assets/endings/desfecho_dono_do_bairro.jpg", "quem": "osvaldo"}
		return {"m": FINAL[ok][0], "s": FINAL[ok][1], "art": "res://assets/endings/desfecho_bar_salvo.jpg" if ok else "res://assets/endings/desfecho_beto_capinhas.jpg", "quem": "osvaldo"}
	var b: Dictionary = GS.f("burrada", {})
	var p: Dictionary = GS.f("proeza", {})
	var tem_b := int(b.get("dia", 0)) == d
	var tem_p := int(p.get("dia", 0)) == d
	if not tem_b and not tem_p:
		return {"m": "NADA ACONTECEU", "s": "Moradores assustados. 'Nunca vi isso', diz Dona Cotinha, que viu tudo.", "art": "", "quem": GS.current}
	var ruim: bool = tem_b and (not tem_p or -int(b.get("moral", 0)) * 1.4 >= int(p.get("moral", 0)))
	var x: Dictionary = b if ruim else p
	var nome: String = GS.NAMES.get(x["quem"], x["quem"])
	var L: Array = SUB_RUIM if ruim else SUB_BOM
	var modelo := String(L[Variado.sorteia("jornal_r" if ruim else "jornal_b", L.size())])
	var sub: String = modelo.format({"d": "do " + nome}) if "{d}" in modelo else modelo.replace(". %s", ". O " + nome).replace("%s", "o " + nome)
	return {"m": String(x["t"]), "s": sub.substr(0, 1).to_upper() + sub.substr(1), "art": "", "quem": String(x["quem"])}

static func mostra(M, d: int, final := false) -> void:
	var E := edicao(d, final)
	if M.auto:
		print("  JORNAL: %s | %s | amanhã: %s" % [E["m"], E["s"], AMANHA.get(d, "-")])
		return
	M.state = "busy"; M.touch.release_all()
	var art: String = E["art"]
	if art == "": art = M.DESFECHO_ART.get(E["m"], M.DESFECHO_ART_EXTRA.get(E["m"], ""))
	var dim := ColorRect.new(); dim.color = Color(0, 0, 0, 0.72)
	M.overlay.add_child(dim); dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new(); M.overlay.add_child(cc); cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	var st := UiTheme.box(Color("efe4c8"), Color("6a5638"), 2, 2, 1.0); st.set_content_margin_all(8)
	st.shadow_color = Color(0, 0, 0, 0.5); st.shadow_size = 8; st.shadow_offset = Vector2(3, 5)
	card.add_theme_stylebox_override("panel", st); cc.add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); card.add_child(v)
	var cab := HBoxContainer.new(); v.add_child(cab)
	var nm := _l("O LINGUARUDO", 23, Color("7a1e1e"), true); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cab.add_child(nm)
	var ed := _l("EDIÇÃO DE %s\nR$ 1,00. Fiado, só amanhã." % ("ÚLTIMA HORA" if final else DIAS.get(d, "")), 11, Color("6a5638")); ed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; cab.add_child(ed)
	v.add_child(_fio(2))
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 12); v.add_child(row)
	# coluna da manchete
	var a := VBoxContainer.new(); a.add_theme_constant_override("separation", 4); a.custom_minimum_size = Vector2(322, 0); row.add_child(a)
	var man := _l(String(E["m"]).to_upper(), 21 if String(E["m"]).length() < 22 else 17, TINTA, true); man.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; man.custom_minimum_size = Vector2(322, 0); a.add_child(man)
	a.add_child(_foto(art, String(E["quem"]), final))
	var sub := _l(String(E["s"]), 17, TINTA); sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sub.custom_minimum_size = Vector2(322, 0); a.add_child(sub)
	# coluna do lado
	var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 3); c.custom_minimum_size = Vector2(232, 0); row.add_child(c)
	_bloco(c, "SALVE O BAR", "", Color("7a1e1e"))
	var pb := ProgressBar.new(); pb.show_percentage = false; pb.custom_minimum_size = Vector2(232, 12); pb.max_value = DP.META; pb.value = 0
	var fu := StyleBoxFlat.new(); fu.bg_color = Color("cbbb95"); fu.set_corner_radius_all(3); var ch := StyleBoxFlat.new(); ch.bg_color = Color("3f8f4f") if DP.salvo() else Color("c8762a"); ch.set_corner_radius_all(3)
	pb.add_theme_stylebox_override("background", fu); pb.add_theme_stylebox_override("fill", ch); c.add_child(pb)
	var falta_d := maxi(0, 7 - d)
	_txt(c, "%s de %s. %s" % [GS.brl(DP.lata()), GS.brl(DP.META), "Meta batida!" if DP.salvo() else ("Acabou o prazo." if final else ("Falta 1 dia." if falta_d == 1 else "Faltam %d dias." % falta_d))])
	var cl := String(CLASSI.get(d, ""))
	if final and not bool(GS.f("bar_salvo", false)): cl = "VENDO cadeira amarela com marca de Genivaldo. Tratar com Osvaldo, em pé."
	_bloco(c, "CLASSIFICADOS", cl, Color("6a5638"))
	if not final:
		_bloco(c, "TEMPO", "Calor de sábado." if d == 6 and DP.salvo() else String(TEMPO.get(d, "")), Color("6a5638"))
		# com a lata cheia não tem feijoada beneficente: o gancho muda
		if AMANHA.has(d): _bloco(c, "AMANHÃ", "Baile flashback e campeonato de dança. O Naldo prometeu cantar. É ameaça." if d == 5 and DP.salvo() else String(AMANHA[d]), Color("7a1e1e"))
	else:
		_bloco(c, "NOTA DA REDAÇÃO", "O Linguarudo volta segunda. Se o jornaleiro receber.", Color("6a5638"))
	v.add_child(_fio(1))
	var h := _l(Pc.t("toque para continuar"), 10, Color("6a5638")); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; v.add_child(h)
	_solta(card)
	# o jornal chega girando, como em filme antigo
	card.modulate.a = 0.0
	await M.get_tree().process_frame
	await M.get_tree().process_frame
	card.pivot_offset = card.size / 2.0
	var cabe: float = minf(1.0, (M.overlay.size.y - 14.0) / maxf(card.size.y, 1.0))   # edição cheia encolhe até caber
	card.scale = Vector2(0.15, 0.15); card.rotation = -TAU; card.modulate.a = 1.0
	Sfx.play("carta", -2)
	var tw: Tween = M.create_tween().set_parallel(true)
	tw.tween_property(card, "rotation", deg_to_rad(-1.2), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(card, "scale", Vector2(cabe, cabe), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await tw.finished
	Sfx.play("tumtss", -6)
	M.create_tween().tween_property(pb, "value", minf(DP.lata(), DP.META), 0.8).set_ease(Tween.EASE_OUT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	# MANDAR NO ZAP: a manchete vira cartão (31/12)
	var bz := Button.new(); bz.text = "MANDAR\nNO ZAP"; UiTheme.relevo(bz, UiTheme.B_OK, 8, 6, 8, 10); bz.add_theme_font_size_override("font_size", 16); bz.focus_mode = Control.FOCUS_NONE
	M.overlay.add_child(bz); bz.size = Vector2(96, 62); bz.position = Vector2(M.overlay.size.x - 104, M.overlay.size.y - 74)
	var az := UiTheme.label("", 14, UiTheme.YELLOW, 5); az.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; az.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; az.size = Vector2(108, 90); az.position = Vector2(M.overlay.size.x - 112, M.overlay.size.y - 176); M.overlay.add_child(az)
	bz.pressed.connect(func(): Sfx.play("clique", -6); M._conta("manchete"); Zap.manda(M, Zap.jornal(String(E["m"]), String(E["s"]), art, String(E["quem"]), "ÚLTIMA HORA" if final else String(DIAS.get(d, ""))), "Saiu no Linguarudo: \"%s\". E a sua manchete, qual foi?" % E["m"], az))
	await M.wait(0.4)
	await M._tap_on(dim, cc, card)
	bz.queue_free(); az.queue_free()
	dim.queue_free(); cc.queue_free()

static func _l(t: String, s: int, cor: Color, titulo := false) -> Label:
	var l := UiTheme.label(t, s, cor, 0)
	l.add_theme_color_override("font_color", cor)
	if titulo and UiTheme.title_font(): l.add_theme_font_override("font", UiTheme.title_font())
	return l
static func _fio(alt: int) -> ColorRect:
	var r := ColorRect.new(); r.color = Color("6a5638"); r.custom_minimum_size = Vector2(0, alt); return r
static func _txt(c: VBoxContainer, t: String) -> void:
	var l := _l(t, 15, TINTA); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(232, 0); c.add_child(l)
static func _bloco(c: VBoxContainer, tit: String, t: String, cor: Color) -> void:
	c.add_child(_l(tit, 15, cor, true))
	if t != "": _txt(c, t)
static func _foto(art: String, pid: String, _final: bool) -> Control:
	var f := PanelContainer.new(); var s := UiTheme.box(Color("b9a988"), TINTA, 2, 0, 1.0); s.set_content_margin_all(2)
	f.add_theme_stylebox_override("panel", s); f.clip_contents = true
	var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if art != "" and ResourceLoader.exists(art):
		t.texture = load(art); t.custom_minimum_size = Vector2(318, 128); t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	else:   # sem cena própria: retrato de documento, como todo jornal faz
		var p := "res://assets/portraits/%s.png" % pid
		if ResourceLoader.exists(p): t.texture = load(p)
		t.custom_minimum_size = Vector2(318, 112); t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.modulate = Color(0.95, 0.88, 0.74)
	f.add_child(t); return f
static func _solta(n: Node) -> void:
	for c in n.get_children(): _solta(c)
	if n is Control: n.mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ ONDE A GENTE PAROU (ao continuar o jogo salvo)
static func recap(M) -> void:
	if M.auto or M.demo: return
	var d := int(GS.f("dia", 2)); var t := int(GS.f("turno", 0))
	var linhas := []
	var u := {}
	for k in ["burrada", "proeza"]:
		var x: Dictionary = GS.f(k, {})
		if x.has("t") and (u.is_empty() or int(x["dia"]) > int(u["dia"])): u = x
	if not u.is_empty(): linhas.append("Última do bairro: \"%s\". Foi o %s." % [u["t"], GS.NAMES.get(u["quem"], u["quem"])])
	linhas.append(DP.barra() + (". Tá salvo!" if DP.salvo() else ". Faltam %s." % GS.brl(DP.falta())))
	var m: Dictionary = preload("res://scripts/semana/mutirao.gd").missao(M)
	if String(m.get("t", "")) != "": linhas.append("Agora: " + String(m["t"]))
	M._banner("%s, %s" % [DIAS.get(d, ""), ["DE MANHÃ", "DE TARDE", "DE NOITE"][t]], "Você é o %s" % GS.NAMES[GS.current])
	await M.wait(1.6)
	await M.say("narrador", "ONDE A GENTE PAROU. " + " ".join(linhas))
