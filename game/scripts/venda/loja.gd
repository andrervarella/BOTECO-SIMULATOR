extends Control
## VENDINHA DO ZIZICO: a loja da experiência de venda. Tudo de mentira (ver venda.gd).
const V := preload("res://scripts/venda/venda.gd")
signal comprou      # só no modo "acabou": levou o jogo e a história continua
signal saiu

var M
var modo := "loja"      # loja | acabou
var _pag: Control
var _zi: TextureRect
var _t := 0.0
var _fala: Label
var _balao: PanelContainer
const FALAS := {"entra": ["Égua, macho! Entra! Aqui tem de tudo. O que não tem, eu digo que chega amanhã.", "vd_entra"],
	"acabou": ["Acabou a parte de graça, macho. Mas eu faço bonito: paga uma vez só e leva o bairro inteiro.", "vd_acabou"],
	"nota": ["Nota eu não tenho, macho. Tenho bala. Obrigado pela preferência!", "vd_nota"]}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP; theme = UiTheme.make()
	var bg := TextureRect.new(); bg.texture = load("res://assets/ui/cenas/vendinha.png"); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var esc := ColorRect.new(); esc.color = Color(0.07, 0.04, 0.03, 0.45); esc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); esc.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(esc)
	_zi = TextureRect.new(); _zi.texture = load("res://assets/portraits/dico.png"); _zi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_zi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _zi.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_zi)
	_balao = PanelContainer.new(); _balao.add_theme_stylebox_override("panel", UiTheme.box(Color("fff8e6"), Color("3a2012"), 3, 12, 1.0)); add_child(_balao)
	_fala = UiTheme.label("", 14, Color("3a2012")); _fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; var mg := MarginContainer.new()
	for x in ["left", "right", "top", "bottom"]: mg.add_theme_constant_override("margin_" + x, 5)
	_balao.add_child(mg); mg.add_child(_fala)
	Sfx.music("bar")
	if modo == "acabou": _acabou()
	else: _prateleira("entra")
	get_viewport().size_changed.connect(_arruma); _arruma()

func _arruma() -> void:
	var s := get_viewport_rect().size; var lz := minf(s.x * 0.29, 236.0)
	_zi.position = Vector2(-6, s.y - lz + 4); _zi.size = Vector2(lz, lz)
	_balao.position = Vector2(12, 12); _fala.custom_minimum_size = Vector2(lz - 34, 0); _balao.reset_size()
func _process(d: float) -> void:
	_t += d      # o Zizico respira parado e balança quando fala
	var s := get_viewport_rect().size; var lz := _zi.size.x; var f: bool = Sfx.voice.playing
	_zi.pivot_offset = Vector2(lz / 2.0, lz); _zi.scale = Vector2(1.0, 1.0 + (absf(sin(_t * 11.0)) * 0.03 if f else 0.008 * sin(_t * 2.2)))
	_zi.rotation = sin(_t * 5.0) * 0.02 if f else 0.0; _zi.position.y = s.y - lz + 4

func _diz(k: String) -> void:
	_fala.text = FALAS[k][0]; Sfx.say("dico", FALAS[k][1]); _arruma()
	for i in 2: await get_tree().process_frame; _balao.reset_size()
func _nova() -> Control:
	if _pag: _pag.queue_free()
	_pag = PanelContainer.new(); _pag.add_theme_stylebox_override("panel", UiTheme.box(Color("211c19"), UiTheme.YELLOW, 3, 12, 0.94))
	_pag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _pag.offset_left = minf(get_viewport_rect().size.x * 0.29, 236.0) + 16
	_pag.offset_top = 10; _pag.offset_right = -10; _pag.offset_bottom = -10; add_child(_pag)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); _pag.add_child(v)
	return v
func _l(p: Node, t: String, fs: int, col := UiTheme.CREAM, centro := false) -> Label:
	var l := UiTheme.label(t, fs, col, 3); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if centro: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l); return l
func _b(p: Node, t: String, cor: Color, f: Callable, w := 0) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 40); UiTheme.relevo(b, cor); b.pressed.connect(func(): Sfx.play("clique", -8); f.call()); p.add_child(b); return b
func _ic(p: Node, n: String, lado := 54.0) -> TextureRect:
	var t := TextureRect.new(); t.texture = load("res://assets/venda/%s.png" % n); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; t.custom_minimum_size = Vector2(lado, lado); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(t); return t
func _rola(p: Node) -> VBoxContainer:
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; p.add_child(sc)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 7); sc.add_child(v); return v

func _acabou() -> void:
	_diz("acabou"); var v := _nova()
	_l(v, "O BAR FECHA NO DOMINGO", 26, UiTheme.YELLOW, true)
	_l(v, "O primeiro dia foi por conta da casa. Seu jogo está salvo aqui e continua deste ponto.", 15, UiTheme.CREAM, true)
	_l(v, "TESTE: nada aqui cobra de verdade", 13, UiTheme.GREEN, true)
	var r := _rola(v)
	for x in [["embrulho", "A semana inteira pra juntar os R$ 250 e salvar o bar"], ["chinelo", "Todas as confusões, bicos e finais da história"], ["trono", "Paga uma vez só. A história vem inteira"]]:
		var h := HBoxContainer.new(); r.add_child(h); _ic(h, x[0], 38); _l(h, x[1], 16)
	_b(v, "LEVAR O JOGO COMPLETO  •  " + V.brl("jogo"), UiTheme.B_OK, func(): _caixa("jogo"))
	var hh := HBoxContainer.new(); hh.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hh)
	_b(hh, "Ver a vendinha toda", UiTheme.B_PADRAO, func(): _prateleira(""), 190)
	_b(hh, "Agora não", UiTheme.B_MENU, func(): M.volta_titulo(), 130)

func _prateleira(fala := "") -> void:
	if fala != "": _diz(fala)
	var v := _nova(); _l(v, "VENDINHA DO ZIZICO", 24, UiTheme.YELLOW, true)
	_l(v, "TESTE: nada aqui cobra de verdade", 13, UiTheme.GREEN, true)
	var r := _rola(v)
	for p: String in V.ORDEM:
		var d: Dictionary = V.PRODUTOS[p]; var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", UiTheme.box(Color("3a2a20"), UiTheme.YELLOW if p == "pacote" else Color("7a5a3a"), 2, 9, 0.95)); r.add_child(c)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); c.add_child(h); _ic(h, d["icone"])
		var t := VBoxContainer.new(); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(t); _l(t, d["nome"], 17, UiTheme.YELLOW)
		var ds: String = d["desc"]
		if p == "pacote" and not V.tem(p):
			if V.preco(p) < 5.0 or V.avulso() <= V.preco(p): c.queue_free(); continue
			ds = ("Tudo da prateleira de uma vez." if V.dados()["tem"].is_empty() else "O que falta da prateleira, já descontado o que é seu.") + " Separado sairia %s." % GS.brl(V.avulso())
		_l(t, ds, 14)
		if V.tem(p): var ok := _b(h, "É SEU", UiTheme.B_OFF, func(): pass, 104); ok.disabled = true
		else: _b(h, V.brl(p), UiTheme.B_OK, func(): _caixa(p), 104)
	_b(r, "Arrumar a casa e o carro" + ("" if V.tem("casa") else " (experimentar)"), UiTheme.B_PADRAO, _enfeites)
	if not V.dados()["tem"].is_empty() and modo == "loja": _b(r, "Zerar as compras (só no teste)", UiTheme.B_PERIGO, func(): V.zera(); _prateleira())
	_b(v, "Voltar", UiTheme.B_MENU, func(): _acabou() if modo == "acabou" else saiu.emit())

func _caixa(p: String) -> void:
	var d: Dictionary = V.PRODUTOS[p]; var v := _nova(); v.alignment = BoxContainer.ALIGNMENT_CENTER
	_ic(v, d["icone"], 74); _l(v, d["nome"], 22, UiTheme.YELLOW, true); _l(v, V.brl(p) + ", uma vez só", 20, UiTheme.CREAM, true)
	_l(v, "Sem mensalidade, sem caixa surpresa e sem anúncio.", 14, UiTheme.CREAM, true)
	_l(v, "ISTO É UM TESTE. Aqui entraria o Pix. Ninguém paga nada.", 15, UiTheme.GREEN, true)
	_b(v, "FINGIR QUE PAGUEI", UiTheme.B_OK, func(): _pagou(p))
	_b(v, "Voltar", UiTheme.B_MENU, func(): _prateleira() if modo == "loja" or p != "jogo" else _acabou())

func _pagou(p: String) -> void:
	V.compra_de_mentira(p); Sfx.play("moedas", -2); _diz("nota")
	var v := _nova(); v.alignment = BoxContainer.ALIGNMENT_CENTER
	_ic(v, V.PRODUTOS[p]["icone"], 96); _l(v, "É SEU!", 30, UiTheme.YELLOW, true); _l(v, V.PRODUTOS[p]["nome"], 18, UiTheme.CREAM, true); _ic(v, "embrulho", 40)
	if modo == "acabou" and V.tem("jogo"): _b(v, "VOLTAR PRO BAIRRO", UiTheme.B_OK, func(): comprou.emit())
	else: _b(v, "Continuar", UiTheme.B_OK, func(): _prateleira())

## Prova antes de comprar: a casa pronta com os enfeites ligados e o carro pintado.
var _prova := []
var _tinta := ""
func _enfeites() -> void:
	_prova = V.dados()["enf"].duplicate() if V.tem("casa") else (V.ENFEITES.keys() if _prova.is_empty() else _prova)
	_tinta = V.dados()["pint"] if V.tem("casa") else (_tinta if _tinta != "" else "rosa")
	_monta_enfeites()
func _monta_enfeites() -> void:
	var v := _nova(); _l(v, "CASA E CARRO DO PATRÃO", 20, UiTheme.YELLOW, true)
	var vit := Control.new(); vit.custom_minimum_size = Vector2(0, 168); vit.clip_contents = true; v.add_child(vit)
	var ch := ColorRect.new(); ch.color = Color("7fb4d6"); ch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); vit.add_child(ch)
	var ca := ColorRect.new(); ca.color = Color("8d8577"); ca.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ca.offset_top = 138; vit.add_child(ca)
	var casa := Sprite2D.new(); casa.texture = load("res://assets/props/casa_adilson_5.png"); casa.centered = false; casa.offset = Vector2(-96, -160); casa.position = Vector2(172, 158); casa.scale = Vector2(0.95, 0.95); casa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; vit.add_child(casa)
	V.enfeita(casa, _prova)
	var car := Sprite2D.new(); car.texture = load("res://assets/venda/carro_%s.png" % _tinta) if _tinta != "" else load("res://assets/props/delrey.png"); car.centered = false; car.position = Vector2(minf(320, get_viewport_rect().size.x * 0.66 - 150), 88); car.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; vit.add_child(car)
	var r := _rola(v); var g := GridContainer.new(); g.columns = 3; r.add_child(g)
	for e: String in V.ENFEITES:
		_b(g, V.ENFEITES[e][0], UiTheme.B_OK if e in _prova else UiTheme.B_OFF, func(): (_prova.erase(e) if e in _prova else _prova.append(e)); _guarda()).add_theme_font_size_override("font_size", 13)
	for c: String in V.PINTURAS:
		_b(g, V.PINTURAS[c], UiTheme.B_OK if c == _tinta else UiTheme.B_OFF, func(): _tinta = c; _guarda()).add_theme_font_size_override("font_size", 13)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	if not V.tem("casa"): _b(h, "LEVAR  •  " + V.brl("casa"), UiTheme.B_OK, func(): _caixa("casa"), 180)
	_b(h, "Voltar", UiTheme.B_MENU, func(): _prateleira(), 120)
func _guarda() -> void:
	if V.tem("casa"): V.dados()["enf"] = _prova.duplicate(); V.dados()["pint"] = _tinta; V.grava()
	_monta_enfeites()
