extends Control
## BALCÃO DO OSVALDO (23/12/2026): a dinâmica de servir do FIADO SÓ AMANHÃ na tela deitada, sem loja nem upgrade.
## - O balcão é o cenário: isopor (cerveja), churrasqueira (espeto), estufa (coxinha) e prateleira (pinga) são os botões.
## - Freguês entra pela porta, anda até o balcão, pede num balão com ícone e a paciência corre.
## - CERVEJA e PINGA: a mão segura a garrafa; arrasta pra baixo pra virar, pro lado pra mirar no copo.
## - COXINHA: a mão com a pinça; para em cima da boa e segura. ESPETO: bota na brasa, vira e tira enquanto faz o resto.
## - ENTREGA: arrasta do balcão até o freguês (ou toca nele). Forte demais passa direto.
## - Uns pedem FIADO: anota (paga metade agora) ou nega (paga tudo ou vai embora).
## Coordenadas "de imagem" = pixels do cenário 688x384; _p() leva pra tela.

signal finished(result: Dictionary)

const DIR := "res://assets/ui/minigames/balcao/"
## preço por item (com 2 itens em alguns pedidos, o caixa do turno fica parecido com o de antes)
const ITENS := {"cerveja": ["Cerveja", 7.0], "pinga": ["Pinga", 4.0], "coxinha": ["Coxinha", 5.0], "espeto": ["Espetinho", 7.0]}
const ORDEM_EST := ["cerveja", "pinga", "coxinha", "espeto"]
const NOME_ART := {"cerveja": "uma cerveja", "pinga": "uma pinga", "coxinha": "uma coxinha", "espeto": "um espetinho"}
const ONDE_TEM := {"cerveja": "no ISOPOR", "pinga": "na PRATELEIRA de pinga", "coxinha": "na ESTUFA", "espeto": "na CHURRASQUEIRA"}
## o que cada um costuma pedir e quanto espera (1 = normal), como no Fiado Só Amanhã
const GENTE := {
	"genivaldo": [["pinga", "cerveja"], 1.3], "gumercindo": [["cerveja", "espeto"], 1.1], "firmino": [["cerveja", "coxinha", "pinga"], 0.9],
	"naldo": [["pinga", "cerveja"], 1.05], "nelsinho": [["coxinha", "cerveja"], 0.95], "tonhao": [["cerveja", "espeto"], 1.0],
	"beto": [["cerveja", "espeto"], 0.95], "jurandir": [["coxinha", "pinga"], 1.2], "padre": [["coxinha", "pinga"], 1.15],
	"bira": [["cerveja", "pinga"], 0.95], "zuleide": [["pinga", "coxinha"], 1.25], "uelinton": [["cerveja", "coxinha"], 0.8],
	"expedito": [["pinga", "coxinha"], 0.85], "lourival": [["cerveja", "espeto"], 0.95], "zemaria": [["cerveja", "pinga"], 1.1],
}
## falas com gravação de texto idêntico: [texto, chave]. Chave com "_" no começo = cópia do Fiado Só Amanhã em DIR/vox.
var titulo := "INTERVALO DO JOGO"
const V_PEDE := {
	"genivaldo": {"cerveja": [["Daí, Osvaldo... uma gelada, piá. Que a quente eu já tomei em casa.", "bc_cerveja"]], "pinga": [["Me vê uma branquinha... pra alma.", "pede"], ["Osvaldo, meu amigo... hoje eu vim só pra conversar, daí. Bota uma pra eu conversar melhor.", "_e1"]], "dupla": [["Uma cerveja e uma pinga, daí. Uma é pra mim. A outra também.", "bc_dupla"]]},
	"gumercindo": {"cerveja": [["Bah, tchê! Uma loira bem gelada!", "pede"], ["Buenas, Osvaldo! Me vê uma gelada, tchê, que hoje o calor tá de rachar até a cuia, bah!", "_e1"]], "espeto": [["Me vê um espetinho, tchê. Lá em casa, churrasco desse tamanho é aperitivo de nenê.", "bc_espeto"]], "dupla": [["Uma loira gelada e um espetinho, vivente! Que homem vazio não para em pé, bah!", "bc_dupla"]]},
	"firmino": {"cerveja": [["Boa noite, sô. Cerveja gelada, que da última vez veio quente e eu tô lembrando até hoje.", "_e1"], ["Uma cerveja, sô. Gelada, que quente já basta o meu joelho.", "bc_cerveja"]], "pinga": [["Uma pinguinha, sô. É remédio. A receita eu perdi em mil novecentos e oitenta.", "bc_pinga"]], "coxinha": [["Uma coxinha molinha, uai. Que os dente ficou em casa, no copo.", "bc_coxinha"]], "dupla": [["Uma cerveja e uma coxinha, sô. E anda logo, que na minha idade eu não compro nem banana verde.", "bc_dupla"]]},
	"naldo": {"cerveja": [["Uma cerveja chorando, sô. Que nem eu, toda segunda-feira.", "bc_cerveja"]], "pinga": [["Boa noite, Osvaldo! Hoje eu vim cantar pra quem me abandonou, sô. Me dá uma dose pra afinar.", "_e1"], ["Uma pinga, uai. Pra limpar a garganta e sujar o juízo.", "bc_pinga"]], "dupla": [["Uma cerveja e uma pinga, uai. Uma pra cada ex. E ainda ficou faltando.", "bc_dupla"]]},
	"nelsinho": {"cerveja": [["Coé, Osvaldo! Desce uma gelada aí, meu cumpadi. Na conta do Genivaldo.", "bc_cerveja"]], "coxinha": [["Uma de frango com catupiry... e anota aí.", "pede"]], "dupla": [["Uma cerva e uma coxinha, sangue bom. Hoje eu pago. Mentira.", "bc_dupla"]]},
	"tonhao": {"cerveja": [["Uma gelada, Osvaldo. Pelo amor de Deus.", "pede"], ["Painho, boa noite! Oxe, hoje eu consertei três carro. Um ficou bom. Bota uma pra comemorar, meu rei.", "_e1"]], "espeto": [["Um espetinho, meu rei. Se tiver prego, deixa, que eu sou mecânico.", "bc_espeto"]], "dupla": [["Uma cerveja e um espeto, painho. O conserto do estômago é pra ontem.", "bc_dupla"]]},
	"beto": {"cerveja": [["Ôrra, véio, me vê uma gelada. Troco por um radinho que quase funciona.", "bc_cerveja"]], "espeto": [["Um espetinho, véio. Se for de gato, nem me conta, que eu como feliz.", "bc_espeto"]], "dupla": [["Uma cerveja e um espeto, ôrra! Faz os dois pelo preço de um, que eu te arrumo um rolo.", "bc_dupla"]]},
	"jurandir": {"pinga": [["Uma pinguinha, patrão. E guarda a garrafa pra mim, que vale dez centavo.", "bc_pinga"]], "coxinha": [["Uma coxinha, patrão. Pago em latinha.", "_n01"]], "dupla": [["Uma coxinha e uma pinga, patrão. Almoço completo, com sobremesa.", "bc_dupla"]]},
	"padre": {"pinga": [["Me vê uma água benta, sô. Daquela de quarenta graus.", "bc_pinga"]], "coxinha": [["Uma coxinha, meu filho. A gula é pecado, mas a fome também não é virtude, uai.", "bc_coxinha"]], "dupla": [["Uma coxinha e uma pinguinha, meu filho. Uma pro corpo, outra pro sermão.", "bc_dupla"]]},
	"bira": {"cerveja": [["Alô, alô, Osvaldo! Uma cerveja gelada pro ouvinte número um: eu!", "bc_cerveja"]], "pinga": [["E atenção pra hora certa: hora da pinga! Uma dose, meu amigo.", "bc_pinga"]], "dupla": [["Uma cerveja e uma pinga, num oferecimento do meu fígado!", "bc_dupla"]]},
	"zuleide": {"pinga": [["Uma dose pro santo, meu filho. O santo hoje sou eu.", "bc_pinga"]], "coxinha": [["Uma coxinha, meu filho. Sem olho gordo, que gordura já tem.", "bc_coxinha"]], "dupla": [["Uma pinga e uma coxinha, meu filho. Já vi nas conchas que tu vai demorar.", "bc_dupla"]]},
	"uelinton": {"cerveja": [["Uma cerveja, tio! Relaxa, que a bike eu tô empurrando.", "bc_cerveja"]], "coxinha": [["Uma coxinha pra viagem, tio! A viagem é daqui até a minha boca.", "bc_coxinha"]], "dupla": [["Uma cerveja e uma coxinha, tio! Rápido, que o cliente tá esperando desde ontem!", "bc_dupla"]]},
	"expedito": {"pinga": [["Urgente! Repórter é encontrado com sede no balcão. Uma pinga, Osvaldo!", "bc_pinga"]], "coxinha": [["Plantão da fome: uma coxinha, meu rapaz! E o recheio eu não revelo a fonte.", "bc_coxinha"]], "dupla": [["Notícia em dobro: uma pinga e uma coxinha pro Expedito! Voltamos já.", "bc_dupla"]]},
	"lourival": {"cerveja": [["Uma cerveja, pé de rato! E traz no toque, sem firula!", "bc_cerveja"]], "espeto": [["Me vê um espeto, tchê! Que esse time só me dá azia.", "bc_espeto"]], "dupla": [["Uma cerveja e um espeto, tchê! Esquema com dois atacante!", "bc_dupla"]]},
}
const V_FORA := {
	"genivaldo": ["Vou ali no Severino e já volto.", "_n01"], "tonhao": ["Vou ali ver um cliente e volto.", "_n01"],
	"nelsinho": ["Deixa de caô, vou ali.", "_n02"], "naldo": ["Vou cantar na porta de outro.", "_n02"], "beto": ["Vou levar no Juvenal.", "_n02"],
	"jurandir": ["A rua me chama.", "_n03"], "padre": ["Vou rezar por esse atendimento.", "_n02"], "bira": ["Pausa artística.", "_n02"],
	"zuleide": ["Devagar eu vim, devagar eu vou.", "_n02"], "uelinton": ["Tô atrasado, tio!", "_n02"], "expedito": ["Vou cobrir outro plantão.", "_n02"],
	"firmino": ["Vou beber onde me respeitam, sô! Se eu lembrar onde é.", "bc_fora"], "gumercindo": ["Que demora, tchê! Meu cavalo já foi embora sozinho!", "bc_fora"], "lourival": ["Perna de pau até no balcão! Tô fora, tchê!", "bc_fora"],
}
const V_BEM := {
	"genivaldo": ["Mais uma e eu vou embora!", "maisuma"], "naldo": ["Ai, ai, ai... coração!", "coracao"],
	"gumercindo": ["Bah, mas tá macanudo, tchê. Nem parece que foi tu.", "bc_bom"],
	"firmino": ["Trem bão demais da conta, sô! Já posso morrer. Mas só amanhã.", "bc_bom"],
	"nelsinho": ["Aí sim, mermão. Tu é brabo no balcão, rapá.", "bc_bom"],
	"tonhao": ["Oxe, ficou nos trinque! Melhor que serviço meu, meu rei!", "bc_bom"],
	"beto": ["Ôrra, meu! Isso aqui eu revendia pelo triplo!", "bc_bom"],
	"jurandir": ["Ô coisa boa, patrão! Dá até dó de engolir!", "bc_bom"],
	"padre": ["Milagre, meu filho! O Osvaldo acertou o pedido!", "bc_bom"],
	"bira": ["Sucesso absoluto! Essa vai pro topo da parada, Osvaldo!", "bc_bom"],
	"zuleide": ["Axé, meu filho! Essa mão é abençoada!", "bc_bom"],
	"uelinton": ["Cinco estrelas, tio! Vou até avaliar no aplicativo!", "bc_bom"],
	"expedito": ["Exclusivo! Osvaldo serve direito, e o bairro entra em choque!", "bc_bom"],
	"lourival": ["Golaço, tchê! Contigo no meio de campo, nós era campeão!", "bc_bom"],
}
## veio errado, malfeito ou tarde demais
const V_RUIM := {
	"genivaldo": ["Tá ruim, hein, piá... e ó que eu gosto de coisa ruim.", "bc_ruim"],
	"gumercindo": ["Barbaridade, vivente! Meu cavalo recusava isso aqui!", "bc_ruim"],
	"firmino": ["Uai, em setenta e dois ano eu nunca vi trem tão ruim, sô!", "bc_ruim"],
	"naldo": ["Nó, Osvaldo! Isso aqui me traiu mais que a Creusa, sô!", "bc_ruim"],
	"nelsinho": ["Ih, rapá... esse caô aqui eu não engulo não, mermão.", "bc_ruim"],
	"tonhao": ["Oxente, véi! Tá pior que freio do Del Rey, isso aqui!", "bc_ruim"],
	"beto": ["Cê tá doido, véio? Isso aqui nem eu consigo passar pra frente!", "bc_ruim"],
	"jurandir": ["Vixe, patrão... coisa melhor que essa eu acho na rua.", "bc_ruim"],
	"padre": ["Meu filho, isso aqui é penitência. E olha que hoje eu nem pequei.", "bc_ruim"],
	"bira": ["Caiu o sinal, Osvaldo! Isso aqui saiu do ar faz tempo!", "bc_ruim"],
	"zuleide": ["Ih, meu filho... isso aqui tá carregado. Precisa de sal grosso.", "bc_ruim"],
	"uelinton": ["Uma estrela, tio! E olha que eu fui bonzinho!", "bc_ruim"],
	"expedito": ["Denúncia! Isso aqui vai virar manchete, Osvaldo!", "bc_ruim"],
	"lourival": ["Cartão vermelho! Isso aí é jogada de várzea, guri!", "bc_ruim"],
}
## pedido duplo que cada um sabe falar
const DUPLA := {"genivaldo": ["cerveja", "pinga"], "gumercindo": ["cerveja", "espeto"], "firmino": ["cerveja", "coxinha"], "naldo": ["cerveja", "pinga"], "nelsinho": ["cerveja", "coxinha"], "tonhao": ["cerveja", "espeto"], "beto": ["cerveja", "espeto"],
	"jurandir": ["coxinha", "pinga"], "padre": ["coxinha", "pinga"], "bira": ["cerveja", "pinga"], "zuleide": ["pinga", "coxinha"], "uelinton": ["cerveja", "coxinha"], "expedito": ["pinga", "coxinha"], "lourival": ["cerveja", "espeto"]}
const V_FIADO := {
	"genivaldo": ["Eu não tô bêbado... tô reflexivo. E reflexivo não tem dinheiro.", "f_reflexivo"], "tonhao": ["Semana que vem. Sem falta, meu rei.", "semana"],
	"naldo": ["Essa aqui é pra quem ama escondido! E bebe fiado!", "escondido"],
	"nelsinho": ["Marca aí, Osvaldo. Amanhã eu acerto, rapá. Amanhã de qual ano eu não falei.", "bc_fiado"], "beto": ["Pendura essa, véio, que sexta eu recebo. De quem, eu inda não sei.", "bc_fiado"], "firmino": ["Anota aí no caderninho, sô. Se eu morrer, tá perdoado.", "bc_fiado"],
}
const V_CHA := {"tonhao": ["Meu rei, isso aqui é chá?", "_n02"], "naldo": ["Essa cerveja tá sofrendo mais que eu.", "_n01"], "bira": ["Deu pane na cerveja? Não deu, não!", "_n01"]}
const RES_TXT := {
	"colarinho": ["COLARINHO PERFEITO!", 1], "careca": ["Sem colarinho: cerveja careca", 0], "espuma": ["SÓ ESPUMA!", -1], "meia": ["Copo pela metade...", 0], "transbordou": ["MOLHOU O BALCÃO!", -1],
	"certa": ["DOSE CERTA!", 1], "curta": ["Dose de criança...", 0], "longa": ["Dose de patrão!", 1],
	"ok": ["PEGOU A MELHOR!", 1], "amassada": ["Pegou de lado, amassou", 0], "ontem": ["ESSA É DE ONTEM!", -1], "ponto": ["NO PONTO!", 1],
}
const CORES := {1: Color("7ee07e"), 0: Color("f2c14e"), -1: Color("ff8a6a")}

# ---- o lugar de cada coisa no cenário
const LUGARES := [92.0, 258.0, 424.0, 598.0]
const PE_BALCAO := 307.0                       # pé de quem encosta: atrás da madeira
const CAM_ESQ := [Vector2(311, 231), Vector2(309, 243), Vector2(250, 279), Vector2(240, 301)]
const CAM_DIR := [Vector2(392, 231), Vector2(396, 243), Vector2(429, 279), Vector2(446, 301)]
const FILA_PORTA := [Vector2(283, 231), Vector2(415, 231)]     # na calçada, atrás das cadeiras do fundo
const EST_RECT := {"cerveja": Rect2(10, 262, 140, 88), "espeto": Rect2(168, 268, 106, 82), "coxinha": Rect2(318, 276, 102, 74), "pinga": Rect2(432, 252, 126, 98)}
const EST_TOPO := {"cerveja": Vector2(64, 262), "espeto": Vector2(220, 280), "coxinha": Vector2(370, 278), "pinga": Vector2(494, 252)}
const PRONTO_X := {"cerveja": [50.0, 96.0], "espeto": [198.0, 244.0], "coxinha": [346.0, 392.0], "pinga": [470.0, 516.0]}
const PRONTO_Y := 358.0
const BRASA := [Vector2(203, 300), Vector2(238, 300)]
## recorte útil de cada ícone (o mesmo desenho no balão, no balcão, na mão do freguês) e altura no cenário
const ICONE := {"cerveja": ["copo_cerveja", Rect2(14, 4, 36, 55), 34.0], "pinga": ["cachaca", Rect2(37, 40, 18, 23), 22.0],
	"coxinha": ["coxinha", Rect2(4, 17, 55, 45), 27.0], "espeto": ["espeto_pronto", Rect2(3, 4, 59, 58), 34.0]}

var paciencia := 3
var total := 6
var rush := false
var chato := ""
var autoplay := false
var liberados: Array = ORDEM_EST.duplicate()   # curva gradual: no primeiro dia só bebida

var clientes: Array = []        # cada freguês é um dicionário (ver _novo)
var plano: Array = []           # quem ainda vem: [pid, [itens]]
var prontos: Array = []         # itens prontos em cima do balcão
var brasa: Array = [{}, {}]     # espetos assando
var gesto: Dictionary = {}      # garrafa ou pinça na mão
var arr: Dictionary = {}        # item sendo arrastado
var pops: Array = []            # textos que sobem
var gotas: Array = []           # pingos, migalhas, fumaça, comida voando
var cao := {"p": Vector2(311, 231), "alvo": Vector2(300, 304.5), "t": 0.0, "esp": 4.0, "row": 0, "corre": false, "come": 0.0}

var chegaram := 0
var servidos := 0               # já foram embora (bem ou mal)
var ok := 0
var perfeitos := 0
var money := 0.0
var caixinha := 0.0
var fiado_total := 0.0
var fiados := 0
var embalo := 0
var embalo_t := 9.0
var spawn_t := 0.6
var msg := ""
var msg_t := 0.0
var msg_quem := ""
var _t := 0.0
var _shake := 0.0
var _hc := 0.0
var _fim := false
var _dedo := -1                 # dedo que manda agora (o último que encostou)
var _so_toque := false
var _onde := Vector2(-1, -1)
var _onde_t := -9.0
var _voz_ate := 0.0
var _tex := {}
var _font: Font
var _tit: Font
var _k := 1.0
var _off := Vector2.ZERO
var _auto_t := 0.0
var _auto_dir := {}

func _init(p_pac: int, p_total := 6, p_rush := false, p_chato := "", p_itens: Array = []) -> void:
	paciencia = p_pac; total = maxi(1, p_total); rush = p_rush; chato = p_chato
	if not p_itens.is_empty(): liberados = p_itens.duplicate()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/balcao/salao.png"), "salao")
	_font = ThemeDB.fallback_font
	_tit = UiTheme.title_font() if UiTheme.title_font() != null else _font
	_hc = float(GS.f("mg_handicap", 0.0))
	for n in ["salao", "frente", "mesas", "cachaca", "cachaca_garrafa", "copo_cerveja", "coxinha", "espeto_cru", "espeto_pronto", "espeto_queimado", "garrafa_gelada", "caderneta", "dinheiro",
			"mao_cerveja_0", "mao_cerveja_1", "mao_cerveja_2", "mao_pinga_0", "mao_pinga_1", "mao_pinga_2", "mao_pinca_0", "mao_pinca_1", "mao_copo", "mao_estufa", "mao_fundo", "mao_bandeja", "mao_aponta"]:
		_tex[n] = load(DIR + String(n) + ".png")
	_tex["fiado"] = load("res://assets/chars/fiado.png")
	_monta_plano()
	_layout()
	_diz_msg((titulo + "! Lá vem a manada!") if rush else "Abriu. Lá vem o primeiro freguês.", 3.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED: _layout()

func _layout() -> void:
	if size.x <= 0.0: return
	_k = size.x / 688.0                          # o balcão inteiro sempre aparece
	_off = Vector2(0, size.y - 374.0 * _k)       # colado embaixo; o que sobra corta no teto
	if _off.y > 0.0: _off.y = maxf(0.0, size.y - 384.0 * _k)

func _p(v: Vector2) -> Vector2: return _off + v * _k
func _inv(p: Vector2) -> Vector2: return (p - _off) / _k

func onde_onomato() -> Vector2:
	if not gesto.is_empty() or _t - _onde_t > 0.6: return Vector2(-1, -1)
	return _onde

# ------------------------------------------------------------------ quem vem e o que pede
## Uma coisa por vez: os primeiros pedem um item só, cada um um item novo; depois mistura e aparece pedido duplo.
func _monta_plano() -> void:
	var usados: Array = []
	var licoes := mini(liberados.size(), maxi(1, total - 2)) if not rush else 0
	for i in total:
		var item: String = liberados[i] if i < licoes else liberados[randi() % liberados.size()]
		var duplo: bool = i >= maxi(licoes, 2) and liberados.size() > 1 and (i == total - 1 or i % 2 == 0)
		var pid := ""
		if chato != "" and i == mini(2, total - 1) and V_PEDE.has(chato): pid = chato
		else:
			var L: Array = []; var resto: Array = []; var D: Array = []
			for g: String in V_PEDE:
				if usados.has(g) or g == chato: continue
				if g == "tonhao" and total <= 4: continue      # na história o Tonhão tá sentado esperando
				if _sabe(g).is_empty(): continue
				resto.append(g)
				if _sabe(g).has(item): L.append(g)
				if _sabe_dupla(g): D.append(g)
			if duplo and not D.is_empty(): L = D
			if L.is_empty(): L = resto
			if L.is_empty(): L = V_PEDE.keys().filter(func(g: String) -> bool: return not _sabe(g).is_empty())
			pid = L[randi() % L.size()]
		usados.append(pid)
		var sei := _sabe(pid)
		if not sei.has(item) and not sei.is_empty(): item = sei[randi() % sei.size()]
		plano.append([pid, (DUPLA[pid] as Array).duplicate() if duplo and _sabe_dupla(pid) else [item]])

## o que a pessoa sabe pedir (tem fala gravada) entre os itens do turno
func _sabe(g: String) -> Array: return liberados.filter(func(it: String) -> bool: return (V_PEDE[g] as Dictionary).has(it))
func _sabe_dupla(g: String) -> bool: return (DUPLA[g] as Array).all(func(it: String) -> bool: return liberados.has(it))

func _novo(pid: String, itens: Array) -> Dictionary:
	if not _tex.has(pid): _tex[pid] = load("res://assets/chars/%s.png" % pid)
	var pm := 27.0 + 1.2 * paciencia - 4.5 * _hc + (9.0 if itens.size() > 1 else 0.0)
	pm *= float((GENTE[pid] as Array)[1]) if GENTE.has(pid) else 1.0
	if rush: pm *= 0.88
	if pid == chato: pm *= 0.8
	if chegaram < 2 and not rush: pm *= 1.5
	pm = clampf(pm, 14.0, 70.0)
	chegaram += 1
	return {"pid": pid, "p": Vector2(345, 208), "cam": [], "est": "entra", "lug": -1, "pedido": itens, "n": itens.size(), "pat": pm, "max": pm,
		"hop": 0.0, "t": randf() * 5.0, "row": 0, "come": [], "come_t": 0.0, "pago": 0.0, "cap": 0, "fala": "", "fala_t": 0.0, "fala_0": 0.0,
		"bravo": false, "mudou": false, "esp": 0.0, "toc": 0.0, "nasce": _t}

func _livre() -> int:
	var L: Array = []
	for i in LUGARES.size():
		var tem := false
		for c: Dictionary in clientes: if int(c["lug"]) == i: tem = true
		if not tem: L.append(i)
	if L.is_empty(): return -1
	if chegaram == 0 and L.has(1): return 1       # o primeiro para bem no meio da tela
	return L[randi() % L.size()]

func _senta(c: Dictionary, lug: int, da_fila := false) -> void:
	c["lug"] = lug
	var cam: Array = (CAM_ESQ if lug <= 1 else CAM_DIR).duplicate()
	if not da_fila: c["p"] = cam[0]
	cam.append(Vector2(LUGARES[lug], PE_BALCAO))
	c["cam"] = cam; c["est"] = "entra"

func _chegadas(d: float) -> void:
	# quem estava na porta entra quando vaga lugar
	var no_balcao := 0
	for c: Dictionary in clientes: if int(c["lug"]) >= 0: no_balcao += 1
	var cabe := 3
	if rush: cabe = 2 if servidos == 0 else 4
	elif servidos < 1: cabe = 1
	elif servidos < 2: cabe = 2
	spawn_t -= d
	if spawn_t > 0.0: return
	if no_balcao < cabe:
		var l := _livre()
		if l >= 0:
			for c: Dictionary in clientes:
				if c["est"] == "fila":
					_senta(c, l, true); spawn_t = 1.2; return
			if not plano.is_empty():
				var q: Array = plano.pop_front()
				var n := _novo(q[0], q[1]); _senta(n, l); clientes.append(n)
				Sfx.play("porta", -14)
				if n["pid"] == chato: _diz_msg("Chegou o chato do dia: %s" % _nome(n), 2.6)
				spawn_t = (1.8 if rush else 2.6) + randf() * 1.4
				return
	# balcão cheio: até dois esperam na porta
	if (rush or total >= 7) and servidos >= 1 and not plano.is_empty():
		var nf := 0
		var ocup := [false, false]
		for c: Dictionary in clientes:
			if c["est"] == "fila" or c.get("vai_fila", false): nf += 1; ocup[int(c["vaga"])] = true
		if nf < 2:
			var v := 0 if not ocup[0] else 1
			var q2: Array = plano.pop_front()
			var n2 := _novo(q2[0], q2[1]); n2["vaga"] = v; n2["est"] = "fila"
			n2["p"] = FILA_PORTA[v] + Vector2(42 if v == 0 else -42, -4); n2["cam"] = [FILA_PORTA[v]]
			clientes.append(n2)
	spawn_t = 0.8

func _nome(c: Dictionary) -> String: return String(GS.NAMES.get(c["pid"], c["pid"]))

# ------------------------------------------------------------------ falas
## Balão de freguês é sempre falado: sem gravação não tem balão. Uma voz por vez; quem chega junto espera a vez.
var _fila_voz: Array = []      # {c, txt, chave, ate, vez, quer}
## Fila de vozes: uma por vez, sem cortar ninguém. Vez: fiado (0) e resposta do Osvaldo, depois pedido (1), depois elogio e bronca (2).
func _fala(c: Dictionary, txt: String, chave := "", espera := 2.0, vez := 2) -> void:
	if chave == "": return
	if vez == 2 and not _fila_voz.is_empty(): return      # tem gente esperando pra pedir: comentário não fura
	_tira_fila(c)
	_fila_voz.append({"c": c, "txt": txt, "chave": chave, "ate": _t + espera, "vez": vez, "quer": (c["pedido"] as Array).duplicate()})
	_tick_vozes()

func _tira_fila(c: Dictionary) -> void:
	_fila_voz = _fila_voz.filter(func(f: Dictionary) -> bool: return not is_same(f["c"], c))

func _solta_fala(c: Dictionary, txt: String, chave: String) -> void:
	for o: Dictionary in clientes: o["fala_t"] = 0.0
	var dur := _voz(String(c["pid"]), chave)
	c["fala"] = txt; c["fala_0"] = _t; c["fala_t"] = maxf(dur + 0.35, 1.2 + txt.length() * 0.03)
	_voz_ate = _t + maxf(dur + 0.15, 0.9)

func _tick_vozes() -> void:
	if _t < _voz_ate: return
	while not _fila_voz.is_empty():
		var k := 0
		for n in _fila_voz.size(): if int(_fila_voz[n]["vez"]) < int(_fila_voz[k]["vez"]): k = n
		var f: Dictionary = _fila_voz.pop_at(k); var c: Dictionary = f["c"]
		if c.is_empty():      # o Osvaldo respondendo
			_diz_msg(f["txt"], 4.0, "osvaldo"); _voz_ate = _t + _voz("osvaldo", f["chave"]) + 0.2; return
		if _t > float(f["ate"]) or not clientes.any(func(o: Dictionary) -> bool: return is_same(o, c)): continue
		if int(f["vez"]) == 1 and (c["est"] != "espera" or c["pedido"] != f["quer"]): continue      # já foi servido: não pede de novo
		_solta_fala(c, f["txt"], f["chave"])
		if int(f["vez"]) == 0: c["fala_t"] = 0.0; c["fia_ok"] = true; _diz_msg("%s: \"%s\"" % [_nome(c), f["txt"]], 6.0, String(c["pid"]))      # a fala fica na barra de cima, os botões no lugar do balão
		return

## Toca a gravação do texto do balão e devolve quanto dura.
func _voz(pid: String, chave: String) -> float:
	var cam := "%svox/%s%s.ogg" % [DIR, pid, chave] if chave.begins_with("_") else "res://assets/audio/vox/%s/%s.ogg" % [pid, chave]
	if not ResourceLoader.exists(cam): return 0.0
	var s: AudioStream = load(cam)
	if (autoplay and not GS.demo) or not Sfx.voices_on: return s.get_length()
	if chave.begins_with("_"):
		Sfx.voice.stream = s; Sfx.voice.volume_db = -2.0 + Sfx.g("Vozes"); Sfx.voice.play()
	else: Sfx.say(pid, chave)
	return s.get_length()

func _diz_msg(t: String, dur := 2.4, quem := "") -> void: msg = t; msg_t = dur; msg_quem = quem

func _pede(c: Dictionary) -> void:
	var itens: Array = c["pedido"]
	if itens.is_empty() or not V_PEDE.has(c["pid"]): return
	var V: Dictionary = V_PEDE[c["pid"]]
	var ops: Array = V.get("dupla" if itens.size() > 1 else itens[0], [])
	if total <= 4 or int(GS.f("turno", 0)) != 2: ops = ops.filter(func(x: Array) -> bool: return not String(x[0]).to_lower().contains("boa noite"))      # cinco da tarde não é "boa noite"
	if ops.is_empty(): return
	var f: Array = ops[randi() % ops.size()]
	if String(f[0]).contains("anota"): c["pendura"] = true
	_fala(c, f[0], f[1], 14.0, 1)

## Reclama uma vez só por visita (depois disso é só careta e barulho).
func _reclama(c: Dictionary) -> void:
	if c.get("reclamou", false) or not V_RUIM.has(c["pid"]): return
	c["reclamou"] = true; _fala(c, V_RUIM[c["pid"]][0], V_RUIM[c["pid"]][1], 2.5)

func _maiusc(s: String) -> String: return s.substr(0, 1).to_upper() + s.substr(1)

# ------------------------------------------------------------------ ritmo
func _process(d: float) -> void:
	_t += d; msg_t -= d; embalo_t += d
	_tick_vozes()
	_shake = maxf(0.0, _shake - d * 3.0)
	for f: Dictionary in pops: f["t"] += d
	pops = pops.filter(func(f: Dictionary) -> bool: return float(f["t"]) < 1.5)
	for g: Dictionary in gotas:
		g["t"] += d; g["p"] += Vector2(g["v"]) * d; g["v"] += Vector2(0, float(g["g"])) * d
	gotas = gotas.filter(func(g: Dictionary) -> bool: return float(g["t"]) < float(g["dur"]))
	_caes(d)
	_andam(d)
	if not _fim:
		_chegadas(d)
		_esperam(d)
		_assa(d * (0.5 if not gesto.is_empty() else 1.0))
		_gesto_tick(d)
		if autoplay: _auto(d)
		if plano.is_empty() and clientes.is_empty(): _termina()
	queue_redraw()

func _anda(c: Dictionary, vel: float, d: float) -> bool:
	var cam: Array = c["cam"]
	if cam.is_empty(): return true
	var a: Vector2 = cam[0]; var p: Vector2 = c["p"]
	var dv := a - p
	c["row"] = (1 if dv.x > 0 else 3) if absf(dv.x) > absf(dv.y) * 1.1 else (0 if dv.y > 0 else 2)
	vel *= lerpf(0.62, 1.0, clampf((p.y - 208.0) / 96.0, 0, 1))      # longe anda menos na tela
	if dv.length() <= vel * d:
		c["p"] = a; cam.pop_front(); return cam.is_empty()
	c["p"] = p + dv.normalized() * vel * d
	return false

func _andam(d: float) -> void:
	for c: Dictionary in clientes:
		c["t"] += d; c["hop"] = maxf(0.0, float(c["hop"]) - d); c["fala_t"] = float(c["fala_t"]) - d
		match String(c["est"]):
			"entra":
				if _anda(c, 118.0, d):
					c["est"] = "espera"; c["row"] = 0; c["hop"] = 0.4; _pede(c)
			"fila": _anda(c, 60.0, d); if (c["cam"] as Array).is_empty(): c["row"] = 0
			"sai":
				if float(c["esp"]) > 0.0: c["esp"] = float(c["esp"]) - d; c["row"] = 0
				elif _anda(c, 150.0 if c["bravo"] else 120.0, d): c["est"] = "foi"
	clientes = clientes.filter(func(c: Dictionary) -> bool: return c["est"] != "foi")

func _esperam(d: float) -> void:
	var tem_chato := false
	for c: Dictionary in clientes: if c["pid"] == chato and c["est"] == "espera": tem_chato = true
	for c: Dictionary in clientes:
		# comendo e bebendo (um item por vez)
		if not (c["come"] as Array).is_empty():
			var antes: float = c["come_t"]
			c["come_t"] = antes + d
			var it: String = c["come"][0]
			var gole := int(float(c["come_t"]) / 0.62)
			if gole != int(antes / 0.62) and gole <= 3:
				_pop("GLUB" if it in ["cerveja", "pinga"] else "NHAC", Vector2(c["p"]) + Vector2(24, -92), Color("fff0c0"), 14, 0.7)
				for n in 4: _gota(Vector2(c["p"]) + Vector2(randf_range(-6, 6), -98), Vector2(randf_range(-26, 26), -20), Color("e2a24a") if it != "pinga" else Color("f0e2aa"), 0.5)
			if float(c["come_t"]) > 2.3:
				(c["come"] as Array).pop_front(); c["come_t"] = 0.0
				if (c["come"] as Array).is_empty() and (c["pedido"] as Array).is_empty(): _conta(c)
			continue
		if c["est"] == "fiado":
			if gesto.is_empty() and c.get("fia_ok", false): c["fia_t"] = float(c["fia_t"]) - d      # não corre enquanto a mão tá ocupada
			if float(c["fia_t"]) <= 0.0: _fiado(c, true, true)
			continue
		if c["est"] != "espera": continue
		var vel := 1.0
		if tem_chato and c["pid"] != chato: vel = 1.2
		if not gesto.is_empty(): vel *= 0.65       # vendo o Osvaldo trabalhar, eles esperam melhor
		if _t > 210.0: vel = 8.0                   # trava de segurança: o turno sempre acaba
		c["pat"] = float(c["pat"]) - d * vel
		var f := float(c["pat"]) / float(c["max"])
		if c["pid"] == chato and not c["mudou"] and f < 0.62 and liberados.size() > 1 and not (c["pedido"] as Array).is_empty():
			c["mudou"] = true
			var L: Array = liberados.duplicate()
			for x: String in c["pedido"]: L.erase(x)
			L = L.filter(func(x: String) -> bool: return (V_PEDE[chato] as Dictionary).has(x)) if V_PEDE.has(chato) else []
			if not L.is_empty():
				c["pedido"][0] = L[randi() % L.size()]
				c["hop"] = 0.6
				_diz_msg("%s MUDOU DE IDEIA! Agora quer %s." % [_nome(c), NOME_ART[c["pedido"][0]]], 3.0)
				if (c["pedido"] as Array).size() == 1: _pede(c)
				_marca(c); Sfx.play("meme_boing", -8)
		if f < 0.3:
			c["toc"] = float(c["toc"]) - d
			if float(c["toc"]) <= 0.0:
				c["toc"] = 1.5; c["hop"] = 0.3
				_pop("TOC TOC", Vector2(c["p"]) + Vector2(30, -44), Color("ffb09a"), 14, 0.8)
				Sfx.play("clique", -14)
				for s in [-1, 1]: _gota(Vector2(c["p"]) + Vector2(s * 14, -122), Vector2(s * 26, -20), Color(1, 1, 1, 0.75), 0.7, -20.0, 4.0)
		if float(c["pat"]) <= 0.0: _desiste(c)

func _marca(c: Dictionary) -> void: _onde = _p(Vector2(c["p"]) + Vector2(0, -150)).clamp(Vector2(70, 80), size - Vector2(70, 120)); _onde_t = _t

func _vai(c: Dictionary, bravo: bool, espera := 0.0) -> void:
	c["est"] = "sai"; c["bravo"] = bravo; c["esp"] = espera; c["hop"] = 0.4
	var cam: Array = (CAM_ESQ if int(c["lug"]) <= 1 else CAM_DIR).duplicate(); cam.reverse()
	c["cam"] = cam; c["lug"] = -1; c["come"] = []
	servidos += 1

func _desiste(c: Dictionary) -> void:
	var V: Array = V_FORA.get(c["pid"], ["", ""])
	_marca(c); Sfx.play("soco_mesa", -4); _shake = 0.8
	_pop("DESISTIU!", Vector2(c["p"]) + Vector2(0, -62), Color("ff8a6a"), 20)
	embalo = 0
	_vai(c, true, 0.7)
	_fala(c, V[0], V[1], 2.5)

func _termina() -> void:
	if _fim: return
	_fim = true; gesto = {}; arr = {}
	Sfx.play("vitoria" if ok >= total - 1 else ("meme_tada" if ok * 2 >= total else "fracasso"), -6)
	await get_tree().create_timer(2.4).timeout
	if is_inside_tree():
		finished.emit({"ok": ok, "total": total, "money": money, "perfeitos": perfeitos, "fiado": fiado_total})

# ------------------------------------------------------------------ entrega
func _conta_prontos(it: String) -> int:
	var n := 0
	for q: Dictionary in prontos: if q["item"] == it: n += 1
	return n

func _bota_pronto(it: String, res: String) -> void:
	var usados: Array = []
	for q: Dictionary in prontos: if q["item"] == it: usados.append(int(q["vaga"]))
	var v := 0 if not usados.has(0) else 1
	prontos.append({"item": it, "res": res, "vaga": v, "p": Vector2(PRONTO_X[it][v], PRONTO_Y), "t": _t})
	Sfx.play("garrafa" if it in ["cerveja", "pinga"] else "clique", -8)

func _alvo_em(p: Vector2) -> Dictionary:
	var q := _inv(p)
	if q.y > 330.0: return {}
	var melhor := {}; var dist := 74.0
	for c: Dictionary in clientes:
		if int(c["lug"]) < 0 or not c["est"] in ["espera", "entra"]: continue
		var dx := absf(q.x - Vector2(c["p"]).x)
		if dx < dist: dist = dx; melhor = c
	return melhor

func _serve(c: Dictionary, q: Dictionary) -> void:
	var it: String = q["item"]; var res: String = q["res"]
	if c["est"] == "entra": _diz_msg("%s ainda tá chegando." % _nome(c), 1.6); return
	var pos: Vector2 = c["p"]
	if not (c["pedido"] as Array).has(it):
		c["hop"] = 0.5; embalo = 0; c["pat"] = float(c["pat"]) - 2.0
		_pop("NÃO PEDI ISSO!", pos + Vector2(0, -62), Color("ff8a6a"), 18); _reclama(c); _marca(c); Sfx.play("meme_boing", -8)
		return
	prontos.erase(q)
	if res == "ontem":
		c["pat"] = float(c["pat"]) - float(c["max"]) * 0.22; embalo = 0; c["hop"] = 0.5
		_reclama(c)
		_pop("DE ONTEM!", pos + Vector2(0, -62), Color("ff8a6a"), 20); _marca(c); Sfx.play("meme_boing", -6)
		_pro_cachorro("coxinha", pos + Vector2(0, -60))
		return
	c["fala_t"] = 0.0
	(c["pedido"] as Array).erase(it)
	(c["come"] as Array).append(it)
	c["hop"] = 0.45
	var preco: float = ITENS[it][1]
	match res:
		"colarinho", "certa", "longa", "ok", "ponto": c["cap"] = int(c["cap"]) + 1
		"espuma": c["pat"] = float(c["pat"]) - float(c["max"]) * 0.12; _reclama(c)
		"transbordou": preco *= 0.7; _reclama(c)
		"meia": preco *= 0.7; _reclama(c)
		"curta": preco *= 0.6; _reclama(c)
		"careca":
			var V: Array = V_CHA.get(c["pid"], ["", ""])
			_fala(c, V[0], V[1])
	if it == "pinga" and res in ["certa", "longa"] and randf() < 0.35:
		_pop("PRO SANTO!", pos + Vector2(26, -40), Color("f0e2aa"), 15)
		for n in 9: _gota(pos + Vector2(22, -66), Vector2(randf_range(4, 22), randf_range(-20, 10)), Color("f0e2aa"), 0.9)
	c["pago"] = float(c["pago"]) + snappedf(preco, 0.5)
	c["pat"] = minf(float(c["max"]), float(c["pat"]) + float(c["max"]) * 0.25)
	Sfx.play("combo", -10)

func _conta(c: Dictionary) -> void:
	var nota := 1 + (1 if float(c["pat"]) >= float(c["max"]) * 0.5 else 0) + (1 if int(c["cap"]) >= int(c["n"]) else 0)
	c["nota"] = nota
	ok += 1; embalo += 1; embalo_t = 0.0
	if nota == 3: perfeitos += 1
	if fiados < 2 and servidos >= 2 and total > 4 and V_FIADO.has(c["pid"]) and randf() < (0.95 if c.has("pendura") else 0.4):
		fiados += 1
		c["est"] = "fiado"; c["fia_t"] = 8.0
		var V: Array = V_FIADO[c["pid"]]
		_fala(c, V[0], V[1], 60.0, 0)
		Sfx.play("carta", -6)
		return
	_paga(c, float(c["pago"]), nota)

func _paga(c: Dictionary, v: float, nota: int) -> void:
	var g := float(nota - 1) + floorf(mini(embalo, 9) / 3.0)
	money += v + g; caixinha += g
	var p := Vector2(c["p"]) + Vector2(0, -56)
	_pop("+%s" % GS.brl(v), p, Color("8dff6a"), 20, 1.5, nota)
	if g > 0.0: _pop("+%s de caixinha" % GS.brl(g), p + Vector2(0, 20), Color("ffe07a"), 14, 1.5)
	for n in 6: _gota(Vector2(c["p"]) + Vector2(randf_range(-14, 14), -50), Vector2(randf_range(-40, 40), randf_range(-120, -60)), Color("ffd24a"), 0.8, 320.0, 3.0)
	Sfx.play("moedas", -6)
	if embalo >= 2: Sfx.play("combo", -8)
	_vai(c, false, 1.0)
	if c.has("fia_t"): return
	if nota >= 2 and V_BEM.has(c["pid"]): _fala(c, V_BEM[c["pid"]][0], V_BEM[c["pid"]][1], 1.5)
	elif nota == 1: _reclama(c)

## Fiado: ANOTA = deixa metade e pendura o resto; NEGA = paga tudo ou sai sem pagar.
func _fiado(c: Dictionary, anota: bool, sozinho := false) -> void:
	if c["est"] != "fiado": return
	var v: float = c["pago"]
	_tira_fila(c)
	if anota:
		var m := ceilf(v / 2.0)
		fiado_total += v - m
		_paga(c, m, 1)
		_pop("PENDUROU SOZINHO!" if sozinho else "PENDURADO!", Vector2(c["p"]) + Vector2(0, -92), Color("ffe07a"), 18)
		if not sozinho:
			_fila_voz.append({"c": {}, "txt": "Osvaldo: \"Anotei. Tua conta tá ficando mais comprida que a novela das oito.\"", "chave": "v19_04", "ate": 0.0, "vez": 0, "quer": []})
	elif randf() < 0.65:
		_paga(c, v, 1); _pop("PAGOU BUFANDO!", Vector2(c["p"]) + Vector2(0, -92), Color("ffb09a"), 18)
	else:
		_pop("SAIU SEM PAGAR", Vector2(c["p"]) + Vector2(0, -62), Color("ff8a6a"), 20)
		Sfx.play("fracasso", -10); _vai(c, true, 0.6); if V_FORA.has(c["pid"]): _fala(c, V_FORA[c["pid"]][0], V_FORA[c["pid"]][1])

func _pro_cachorro(it: String, de: Vector2) -> void:
	gotas.append({"p": de, "v": Vector2(randf_range(-30, 30), -150), "g": 420.0, "t": 0.0, "dur": 0.95, "c": Color.WHITE, "r": 0.0, "ic": it})
	cao["alvo"] = Vector2(clampf(de.x, 120, 640), 304.5); cao["corre"] = true; cao["esp"] = 0.0; cao["come"] = 1.6

func _caes(d: float) -> void:
	cao["t"] = float(cao["t"]) + d
	if float(cao["esp"]) > 0.0: cao["esp"] = float(cao["esp"]) - d; cao["anda"] = false; return
	var p: Vector2 = cao["p"]; var a: Vector2 = cao["alvo"]; var dv := a - p
	var vel := 190.0 if cao["corre"] else 62.0
	cao["anda"] = true
	if dv.length() <= vel * d:
		cao["p"] = a; cao["row"] = 0
		if cao["corre"]:
			cao["corre"] = false; cao["esp"] = 2.2
			_onde = _p(a + Vector2(0, -70)); _onde_t = _t; Sfx.play("latido", -10)
		else: cao["esp"] = randf_range(2.0, 6.0)
		# passeia só onde tem chão livre: na frente das mesas
		cao["alvo"] = Vector2([165.0, 250.0, 300.0, 440.0, 500.0, 640.0][randi() % 6], 304.5)
		return
	cao["p"] = p + dv.normalized() * vel * d
	cao["row"] = (1 if dv.x > 0 else 3) if absf(dv.x) > absf(dv.y) else (0 if dv.y > 0 else 2)

# ------------------------------------------------------------------ churrasqueira (assa sozinha enquanto você serve)
func _seg_lado() -> float: return 2.6
func _janela() -> float: return clampf(4.2 - 0.7 * _hc, 2.2, 5.0)

func _st_espeto(e: Dictionary) -> String:
	if e.is_empty(): return ""
	var s: float = e["seg"]
	if int(e["lados"]) < 2:
		return "assa" if s < _seg_lado() else ("vira" if s < _seg_lado() + _janela() else "torrou")
	return "pronto" if s < _janela() + 3.0 else "torrou"

func _assa(d: float) -> void:
	for i in 2:
		var e: Dictionary = brasa[i]
		if e.is_empty(): continue
		e["seg"] = float(e["seg"]) + d; e["vt"] = float(e["vt"]) + d
		if randf() < d * 4.0: _gota(BRASA[i] + Vector2(randf_range(-8, 8), -10), Vector2(randf_range(-4, 4), -26), Color(0.85, 0.85, 0.85, 0.35), 1.2, -8.0, 4.0)
		if _st_espeto(e) == "torrou":
			if not e.has("cinza"):
				e["cinza"] = 0.0
				_pop("TORROU!", BRASA[i] + Vector2(0, -50), Color("ff8a6a"), 18); Sfx.play("chiado", -6); embalo = 0
			e["cinza"] = float(e["cinza"]) + d
			if float(e["cinza"]) > 1.3:
				brasa[i] = {}; _pro_cachorro("queimado", BRASA[i] + Vector2(0, -14)); _diz_msg("Queimou. Foi pro Fiado.", 2.0)

func _toca_brasa(p: Vector2) -> void:
	var x := _inv(p).x
	var ordem: Array = [0, 1] if x < 220.0 else [1, 0]
	for st: String in ["vira", "pronto"]:
		for i: int in ordem:
			var e: Dictionary = brasa[i]
			if _st_espeto(e) != st: continue
			if st == "vira":
				e["lados"] = int(e["lados"]) + 1; e["seg"] = 0.0; e["vt"] = 0.0
				if int(e["lados"]) == 1: _pop("VIROU!", BRASA[i] + Vector2(0, -46), Color("ffe07a"), 16, 0.8)
				else: _pop("NO PONTO!", BRASA[i] + Vector2(0, -46), CORES[1], 18, 1.0)
				Sfx.play("chiado", -8)
				for n in 6: _gota(BRASA[i] + Vector2(randf_range(-10, 10), -8), Vector2(randf_range(-30, 30), randf_range(-70, -30)), Color("ffb040"), 0.4, 200.0)
				return
			if _conta_prontos("espeto") >= 2: _diz_msg("Já tem dois espetos no balcão. Entrega primeiro!"); return
			brasa[i] = {}; _bota_pronto("espeto", "ponto"); return
	for i: int in ordem:
		if (brasa[i] as Dictionary).is_empty():
			brasa[i] = {"seg": 0.0, "lados": 0, "vt": 9.0}; Sfx.play("chiado", -6)
			_diz_msg(Pc.t("Tá assando. Quando gritar VIRA, toca nele. Enquanto isso, faz o resto!"), 3.0); return
	_diz_msg("Ainda tá assando esse lado. Espera gritar VIRA.", 1.8)

# ------------------------------------------------------------------ entrada
func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _so_toque = true
	elif _so_toque and (e is InputEventMouse): accept_event(); return     # o toque também chega como mouse: vale um só
	if e is InputEventScreenTouch or (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		var id: int = (e as InputEventScreenTouch).index if e is InputEventScreenTouch else 0
		var pos: Vector2 = e.position
		accept_event()
		if e.is_pressed():
			if _dedo >= 0: _larga()          # dedo esquecido na tela não segura o jogo: manda o que acabou de encostar
			_dedo = id; _desce(pos)
		elif id == _dedo:
			_dedo = -1; _sobe(pos)
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id2: int = (e as InputEventScreenDrag).index if e is InputEventScreenDrag else 0
		accept_event()
		if id2 == _dedo: _move(e.position)

## solta o que estava na mão sem entregar nem servir errado
func _larga() -> void:
	arr = {}
	if not gesto.is_empty(): _gesto_sobe()

func _desce(p: Vector2) -> void:
	if _fim: return
	if not gesto.is_empty(): _gesto_desce(p); return
	for c: Dictionary in clientes:
		if c["est"] == "fiado":
			var B := _botoes_fiado(c)
			for j in 2:
				if (B[j] as Rect2).grow(5).has_point(p): _fiado(c, j == 0); return
	var q := _inv(p)
	# item pronto: o mais perto do dedo
	var perto := {}; var dist := 30.0 * maxf(1.0, _k)
	for pr: Dictionary in prontos:
		var dd := p.distance_to(_p(Vector2(pr["p"]) + Vector2(0, -14)))
		if dd < dist: dist = dd; perto = pr
	if not perto.is_empty():
		arr = {"q": perto, "p": p, "p0": p, "moveu": false, "pts": [[p, _t]]}
		return
	for it: String in EST_RECT:
		if (EST_RECT[it] as Rect2).has_point(q): _estacao(it, p); return
	var c2 := _alvo_em(p)
	if not c2.is_empty(): _toca_fregues(c2)

func _estacao(it: String, p: Vector2) -> void:
	if not liberados.has(it): _diz_msg("Hoje é só %s." % " e ".join(liberados.map(func(x: String) -> String: return String(ITENS[x][0]).to_lower()))); return
	if it == "espeto": _toca_brasa(p); return
	if _conta_prontos(it) >= 2: _diz_msg("Já tem dois prontos no balcão. Arrasta pro freguês!"); return
	Sfx.play("clique", -6)
	_abre_gesto(it)

func _toca_fregues(c: Dictionary) -> void:
	if c["est"] != "espera": return
	var fez := false
	for pr: Dictionary in prontos.duplicate():
		if (c["pedido"] as Array).has(pr["item"]): _serve(c, pr); fez = true
	if fez: return
	if (c["pedido"] as Array).is_empty(): return
	c["hop"] = 0.3
	var it: String = c["pedido"][0]
	_diz_msg("%s quer %s: toca %s." % [_nome(c), NOME_ART[it], ONDE_TEM[it]], 2.6)

func _move(p: Vector2) -> void:
	if not gesto.is_empty(): _gesto_move(p); return
	if arr.is_empty(): return
	arr["p"] = p
	var pts: Array = arr["pts"]; pts.append([p, _t])
	if pts.size() > 6: pts.pop_front()
	if p.distance_to(arr["p0"]) > 12.0: arr["moveu"] = true

func _sobe(p: Vector2) -> void:
	if not gesto.is_empty(): _gesto_sobe(); return
	if arr.is_empty(): return
	var a := arr; arr = {}
	var q: Dictionary = a["q"]
	if not prontos.has(q): return
	if not a["moveu"]: _diz_msg("Arrasta até o freguês que pediu.", 1.8); return
	var c := _alvo_em(p)
	if c.is_empty(): return                       # volta pro lugar no balcão
	var p0: Array = (a["pts"] as Array)[0]
	var vel := p.distance_to(p0[0]) / maxf(0.016, _t - float(p0[1]))
	if vel > 2600.0 and servidos >= 2 and randf() < 0.6:
		prontos.erase(q); embalo = 0; _shake = 1.0; c["hop"] = 0.5
		_marca(c); Sfx.play("derrama" if q["item"] in ["cerveja", "pinga"] else "meme_bonk", -4)
		_pop("FORTE DEMAIS!", Vector2(c["p"]) + Vector2(0, -62), Color("ff8a6a"), 20)
		_diz_msg("Passou direto! Mais devagar, que isso não é boliche.")
		_pro_cachorro(q["item"], Vector2(c["p"]) + Vector2(0, -70)); return
	Sfx.play("desliza", -10)
	_serve(c, q)

# ------------------------------------------------------------------ gestos (painel com a mão do Osvaldo), iguais aos do Fiado
func _painel() -> Rect2:
	var h := size.y - 54.0
	var w := minf(h / 0.76, size.x * 0.72)
	return Rect2((size.x - w) / 2.0, 46.0, w, h)

func _abre_gesto(it: String) -> void:
	var r := _painel(); var W := r.size.x; var H := r.size.y
	gesto = {"modo": it, "t": 0.0, "seg": false, "ang": 0.0, "liq": 0.0, "esp": 0.0, "der": 0.0, "fim": -1.0, "res": "", "fluxo": 0.0, "som": false, "gotas": []}
	var x0 := (0.44 if it == "pinga" else 0.40) - 0.04 * clampf(_hc, 0.0, 2.0)
	var m := Vector2(W * x0, W * 0.52 - _sobe_painel(W, H))
	if it == "coxinha":
		var cx: Array = []
		for i in 5: cx.append(randf() < 0.3 + 0.06 * maxf(0.0, _hc))
		while cx.count(true) > 3: cx[randi() % 5] = false
		m = Vector2(W * 0.5, H * 0.2)
		gesto["cox"] = cx; gesto["feche"] = 0.0; gesto["vx"] = 0.0; gesto["pego"] = -1; gesto["subir"] = 0.0
	gesto["mao"] = m; gesto["alvo"] = m

func _gesto_desce(p: Vector2) -> void:
	if float(gesto["fim"]) >= 0.0: return
	gesto["seg"] = true; gesto["p0"] = p; gesto["m0"] = gesto["mao"]; gesto["ult"] = p; gesto["ult_t"] = _t; gesto["d_t"] = _t; gesto["mexeu"] = false

func _gesto_move(p: Vector2) -> void:
	if not gesto["seg"] or float(gesto["fim"]) >= 0.0: return
	var r := _painel(); var W := r.size.x; var H := r.size.y
	var p0: Vector2 = gesto["p0"]; var m0: Vector2 = gesto["m0"]; var al: Vector2 = gesto["alvo"]
	if gesto["modo"] == "coxinha":
		al.x = clampf(m0.x + p.x - p0.x, W * 0.12, W * 0.88)
		if absf(p.x - p0.x) > 6.0: gesto["mexeu"] = true
		gesto["vx"] = absf(p.x - Vector2(gesto["ult"]).x) / maxf(0.008, _t - float(gesto["ult_t"]))
	else:
		al.x = clampf(m0.x + p.x - p0.x, W * 0.14, W * 0.66)
		gesto["ang"] = clampf((p.y - p0.y) / (H * 0.42), 0.0, 1.0)
	gesto["alvo"] = al; gesto["ult"] = p; gesto["ult_t"] = _t

func _gesto_sobe() -> void:
	if gesto.is_empty() or not gesto["seg"]: return
	gesto["seg"] = false
	if gesto["modo"] == "coxinha":
		if int(gesto["pego"]) < 0: gesto["feche"] = 0.0
		return
	if float(gesto["fim"]) < 0.0 and (float(gesto["liq"]) + float(gesto["esp"]) > 0.05 or float(gesto["der"]) > 0.05): gesto["fim"] = 0.0

## geometria do copo e da garrafa: a mesma pro desenho e pra física
## três desenhos do braço: ângulo da garrafa, ponto da mão e boca da garrafa (px da imagem). Entre um e outro o braço gira junto.
const POSES := [[0.0, Vector2(370, 150), Vector2(372, 37)], [0.541, Vector2(377, 150), Vector2(441, 58)], [1.047, Vector2(377, 158), Vector2(474, 100)]]
func _sobe_painel(W: float, H: float) -> float: return maxf(0.0, (0.92 - H / W) * 0.5 * W)
func _geo() -> Dictionary:
	var r := _painel(); var W := r.size.x; var H := r.size.y
	var pg: bool = gesto["modo"] == "pinga"; var oy := _sobe_painel(W, H)
	var gw := W * (0.125 if pg else 0.185); var gh := W * (0.17 if pg else 0.27)
	var rot := float(gesto["ang"]) * 2.15; var esc := W * 0.0023
	var k := 0
	for n in 3: if absf(float(POSES[n][0]) - rot) < absf(float(POSES[k][0]) - rot): k = n
	var g: Vector2 = POSES[k][1]; var giro := rot - float(POSES[k][0])
	var tip: Vector2 = Vector2(gesto["mao"]) + ((POSES[k][2] as Vector2) - g).rotated(giro) * esc
	return {"W": W, "H": H, "pg": pg, "gw": gw * 0.92, "gh": gh, "base": Vector2(W * 0.69, W * 0.745 - oy), "rot": rot, "tip": tip, "botw": gw * 0.74, "k": k, "pega": g, "giro": giro, "esc": esc, "oy": oy}

func _gesto_tick(d: float) -> void:
	if gesto.is_empty(): return
	var g := gesto
	d = minf(d, 0.05)
	g["t"] = float(g["t"]) + d
	g["mao"] = Vector2(g["mao"]).lerp(g["alvo"], minf(1.0, d * 14.0))
	# largou o gesto (ou esqueceu o dedo parado): serve do jeito que estiver
	if float(g["t"]) > 14.0 and float(g["fim"]) < 0.0:
		if g["modo"] == "coxinha": g["feche"] = 1.0; g["seg"] = true; g["vx"] = 0.0; g["mexeu"] = true
		elif float(g["liq"]) + float(g["esp"]) + float(g["der"]) < 0.02: gesto = {}; return
		else: g["fim"] = 0.0; g["seg"] = false
	if g["modo"] == "coxinha": _tick_pinca(g, d)
	else: _tick_copo(g, d)
	for x: Array in g["gotas"]: x[1] = float(x[1]) + d
	g["gotas"] = (g["gotas"] as Array).filter(func(x: Array) -> bool: return float(x[1]) < 1.0)
	if float(g["fim"]) >= 0.0:
		g["fim"] = float(g["fim"]) + d
		if String(g["res"]) == "" and float(g["fim"]) > 0.3:
			g["res"] = _avalia(g)
			var n: int = RES_TXT[g["res"]][1]
			Sfx.play("combo" if n > 0 else ("derrama" if g["res"] == "transbordou" else "clique"), -6)
		if float(g["fim"]) > 1.05:
			gesto = {}
			_bota_pronto(g["modo"], g["res"])

func _tick_copo(g: Dictionary, d: float) -> void:
	if float(g["fim"]) >= 0.0 or not g["seg"]: g["ang"] = maxf(0.0, float(g["ang"]) - d * 3.4)
	var G := _geo(); var pg: bool = G["pg"]
	g["alvo"] = Vector2(Vector2(g["alvo"]).x, float(G["W"]) * (0.52 - 0.24 * float(g["ang"])) - float(G["oy"]))      # vira subindo a mão, como quem serve
	var base: Vector2 = G["base"]; var tip: Vector2 = G["tip"]; var gh: float = G["gh"]
	var fx := maxf(0.0, (float(G["rot"]) - 1.5) / 0.65)
	g["fluxo"] = fx
	if fx > 0.0:
		if not g["som"]: g["som"] = true; Sfx.play("despeja", -6)
		var vaz := fx * (0.55 if pg else 0.36) * d * (1.0 + 0.1 * _hc)
		var nivel := base.y - gh * minf(float(g["liq"]) + float(g["esp"]), 1.0)
		if absf(tip.x + fx * 6.0 - base.x) < float(G["gw"]) / 2.0 - 2.0 and tip.y < nivel:
			var queda := maxf(0.0, nivel - tip.y) / (float(G["H"]) * 0.3)
			g["liq"] = float(g["liq"]) + vaz
			if not pg: g["esp"] = float(g["esp"]) + vaz * (0.06 + 0.42 * fx * fx) * (1.0 + queda)
		else:
			g["der"] = float(g["der"]) + vaz * 1.4
			if randf() < d * 12.0: (g["gotas"] as Array).append([Vector2(tip.x + fx * 6.0, float(G["base"].y)), 0.0, randf() * 9.0])
	else: g["som"] = false
	if not pg and float(g["esp"]) > 0.0:       # a espuma assenta devagar
		var a := minf(float(g["esp"]), d * 0.015)
		g["esp"] = float(g["esp"]) - a; g["liq"] = float(g["liq"]) + a * 0.6
	if (float(g["liq"]) + float(g["esp"]) > 1.1 or float(g["der"]) > 0.45) and float(g["fim"]) < 0.0: g["seg"] = false; g["fim"] = 0.0

func _avalia(g: Dictionary) -> String:
	var tot := float(g["liq"]) + float(g["esp"]); var esp: float = g["esp"]
	if float(g["der"]) > 0.3 or tot > 1.06: return "transbordou"
	if g["modo"] == "pinga": return "curta" if tot < 0.6 else ("certa" if tot <= 0.94 else "longa")
	if esp > 0.36: return "espuma"
	if tot >= 0.8: return "colarinho" if esp >= 0.05 else "careca"
	return "meia"

const COX0 := 0.16
const COXP := 0.17      # lugar das cinco coxinhas dentro da estufa
func _tick_pinca(g: Dictionary, d: float) -> void:
	var W := _painel().size.x; var H := _painel().size.y
	var ex := W * 0.04; var ew := W * 0.92
	if int(g["pego"]) >= 0:
		g["subir"] = float(g["subir"]) + d
		return
	g["vx"] = float(g["vx"]) * exp(-d * 12.0)
	var parado: bool = g["seg"] and float(g["vx"]) < 90.0 and (g.get("mexeu", false) or _t - float(g.get("d_t", _t)) > 0.7)      # encostar e pensar não fecha a pinça
	g["feche"] = clampf(float(g["feche"]) + (d * 2.6 if parado else -d * 6.0), 0.0, 1.0)
	if float(g["feche"]) >= 1.0 and float(g["fim"]) < 0.0:
		var mx: float = Vector2(g["mao"]).x
		var i := clampi(roundi(((mx - ex) / ew - COX0) / COXP), 0, 4)
		g["pego"] = i; g["fim"] = 0.0
		var centro := absf(mx - (ex + ew * (COX0 + COXP * i))) < ew * 0.06
		g["res"] = "ontem" if g["cox"][i] else ("ok" if centro else "amassada")
		Sfx.play("combo" if g["res"] == "ok" else "clique", -6)

# ------------------------------------------------------------------ robô de teste (usa os mesmos toques do jogador)
func _auto(d: float) -> void:
	_auto_t -= d
	if not gesto.is_empty(): _auto_gesto(); return
	if _auto_t > 0.0: return
	_auto_t = 0.55 if GS.demo else 0.3
	for c: Dictionary in clientes:
		if c["est"] == "fiado" and float(c["fia_t"]) < 6.0:
			_desce((_botoes_fiado(c)[randi() % 2] as Rect2).get_center()); _sobe(Vector2.ZERO); return
	# leva um item pronto: pega, arrasta e solta
	if not _auto_dir.is_empty():
		var c0: Dictionary = _auto_dir["c"]
		_auto_dir = {}
		if not arr.is_empty():
			var fp := _p(Vector2(c0["p"]) + Vector2(0, -70))
			_move(fp); arr["pts"] = [[Vector2(arr["p0"]), _t - 0.4], [fp, _t]]; _sobe(fp)
		return
	for i in 2:
		if _st_espeto(brasa[i]) in ["vira", "pronto"] and _conta_prontos("espeto") < 2: _desce(_p(BRASA[i])); _sobe(_p(BRASA[i])); return
	var falta := {}
	for c: Dictionary in clientes:
		if c["est"] != "espera": continue
		for it: String in c["pedido"]:
			falta[it] = int(falta.get(it, 0)) + 1
			for q: Dictionary in prontos:
				if q["item"] == it:
					var p0 := _p(Vector2(q["p"]) + Vector2(0, -14))
					_desce(p0); _move(p0 + Vector2(0, -20)); _auto_dir = {"c": c}; return
	var na_brasa := 0
	for i in 2: if not (brasa[i] as Dictionary).is_empty(): na_brasa += 1
	if falta.has("espeto") and int(falta["espeto"]) > na_brasa + _conta_prontos("espeto") and na_brasa < 2: _desce(_p(BRASA[na_brasa])); _sobe(Vector2.ZERO); return
	for it: String in falta:
		if it != "espeto" and _conta_prontos(it) < 2:
			var r: Rect2 = EST_RECT[it]; var pc := _p(Vector2(r.get_center().x, r.position.y + 26))
			_desce(pc); _sobe(pc); return

func _auto_gesto() -> void:
	var g := gesto
	if float(g["fim"]) >= 0.0 or float(g["t"]) < 0.35: return
	var r := _painel()
	if not g.has("meta"): g["meta"] = 0.88 if randf() < 0.85 else randf_range(0.4, 1.3)
	if g["modo"] == "coxinha":
		if not g["seg"]:
			var alvo := 0
			for i in 5: if not g["cox"][i]: alvo = i
			var dx := r.size.x * (0.04 + 0.92 * (COX0 + COXP * alvo)) - Vector2(g["mao"]).x
			_desce(r.get_center()); _move(r.get_center() + Vector2(dx, 0))
		return
	if not g["seg"]: _desce(r.position + r.size * Vector2(0.4, 0.3)); return
	var tot := float(g["liq"]) + float(g["esp"])
	if tot >= float(g["meta"]) * 0.97: _sobe(Vector2.ZERO); return
	var mx := float(_geo()["W"]) * 0.45 - Vector2(g["m0"]).x
	_move(Vector2(g["p0"]) + Vector2(mx, r.size.y * 0.42 * 0.86))

# ------------------------------------------------------------------ desenho
func _pop(t: String, p: Vector2, c: Color, fs := 16, dur := 1.3, estrelas := 0) -> void:
	pops.append({"txt": t, "p": p, "c": c, "fs": fs, "t": 1.5 - dur, "t0": 1.5 - dur, "e": estrelas})

func _gota(p: Vector2, v: Vector2, c: Color, dur := 0.6, grav := 260.0, r := 2.0) -> void:
	gotas.append({"p": p, "v": v, "g": grav, "t": 0.0, "dur": dur, "c": c, "r": r, "ic": ""})

## altura do sprite (célula de 64) conforme a distância: quem tá na porta é menor
func _alt(y: float) -> float: return lerpf(80.0, 134.0, clampf((y - 230.0) / 77.0, 0.0, 1.0))

var _bgv: Vivo.Fundo
func _draw() -> void:
	if size.x <= 0.0: return
	var guarda := _off
	if _shake > 0.0: _off += Vector2(randf_range(-4, 4), randf_range(-3, 3)) * _shake
	var W := size.x; var H := size.y
	_bgv.poe(_off, _k); Vivo.rua_da_porta(self, _k, _off, _t)
	# TV ligada: o jogo pisca na parede
	draw_colored_polygon(PackedVector2Array([_p(Vector2(574, 52)), _p(Vector2(624, 41)), _p(Vector2(630, 80)), _p(Vector2(580, 95))]), Color(0.5, 1.0, 0.55, 0.08 + 0.06 * sin(_t * 9.0)))
	# gente, cachorro e mesas por profundidade
	var L: Array = [[262.0, "m", 1], [303.0, "m", 0], [Vector2(cao["p"]).y, "d", 0]]
	for c: Dictionary in clientes: L.append([Vector2(c["p"]).y, "c", c])
	L.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for q: Array in L:
		match String(q[1]):
			"m": draw_texture_rect_region(_tex["mesas"], Rect2(_p(Vector2(0, 204)), Vector2(688, 100) * _k), Rect2(0, 100 * int(q[2]), 688, 100))
			"d": _des_cao()
			"c": _des_cliente(q[2])
	draw_texture_rect_region(_tex["frente"], Rect2(_p(Vector2(0, 248)), Vector2(688, 136) * _k), Rect2(0, 0, 688, 136))
	_des_brasa()
	for q: Dictionary in prontos:
		if not arr.is_empty() and arr["q"] == q and arr["moveu"]: continue
		var sq := 1.0 + 0.25 * maxf(0.0, 1.0 - (_t - float(q["t"])) * 5.0)
		_icone(q["item"], _p(q["p"]), sq * _k, q["res"], true)
	for c: Dictionary in clientes: _des_come(c)
	for g: Dictionary in gotas:
		var a := 1.0 - float(g["t"]) / float(g["dur"])
		var gp := _p(g["p"])
		if String(g["ic"]) != "":
			if g["ic"] == "queimado": draw_texture_rect(_tex["espeto_queimado"], Rect2(gp - Vector2(16, 16) * _k, Vector2(32, 32) * _k), false)
			else: _icone(g["ic"], gp + Vector2(0, 14) * _k, _k, "", false)
		else: draw_circle(gp, float(g["r"]) * (1.0 if float(g["g"]) >= 0.0 else 1.0 + float(g["t"])), Color(g["c"], Color(g["c"]).a * a))
	_des_chamadas()
	for c: Dictionary in clientes: if c["est"] == "sai": _des_balao(c)
	for c: Dictionary in clientes: if c["est"] != "sai" and float(c["fala_t"]) > 0.0: _des_balao(c)
	for c: Dictionary in clientes: if c["est"] != "sai" and float(c["fala_t"]) <= 0.0: _des_balao(c)
	for f: Dictionary in pops: _des_pop(f)
	_off = guarda
	_des_hud(W)
	if not gesto.is_empty(): _des_gesto()
	if not arr.is_empty() and arr["moveu"]: _des_arrasto()
	if _fim: _des_fim(W, H)

func _des_sprite(pid: String, pe: Vector2, alt: float, row: int, col: int, mod := Color.WHITE, rot := 0.0, sobe := 0.0) -> void:
	var tx: Texture2D = _tex.get(pid)
	if tx == null: return
	var h := alt * _k; var p := _p(pe)
	draw_set_transform(p + Vector2(0, -sobe * _k), rot, Vector2.ONE)
	draw_texture_rect_region(tx, Rect2(-h / 2.0, -h * 62.0 / 64.0, h, h), Rect2(col * 64, row * 64, 64, 64), mod)
	draw_set_transform(Vector2.ZERO)

func _sombra(pe: Vector2, r: float) -> void:
	draw_set_transform(_p(pe), 0.0, Vector2(1.0, 0.3)); draw_circle(Vector2.ZERO, r * _k, Color(0, 0, 0, 0.32)); draw_set_transform(Vector2.ZERO)

func _des_cliente(c: Dictionary) -> void:
	var tx: Texture2D = _tex.get(c["pid"])
	if tx == null: return
	var p: Vector2 = c["p"]; var t: float = c["t"]
	var ncol := maxi(1, tx.get_width() / 64)
	var col := 0; var row: int = c["row"]
	var sobe := absf(sin(float(c["hop"]) * 14.0)) * 7.0 * minf(1.0, float(c["hop"]) * 3.0)
	var rot := 0.0; var mod := Color.WHITE
	var andando: bool = not (c["cam"] as Array).is_empty() and not (c["est"] == "sai" and float(c["esp"]) > 0.0)
	if andando:
		col = 1 + int(t * (11.0 if c["bravo"] else 8.0)) % (ncol - 1) if ncol > 1 else 0
	else:
		sobe += 0.9 + 0.9 * sin(t * 2.6)      # respira
		var f := float(c["pat"]) / float(c["max"])
		if not (c["come"] as Array).is_empty():
			var u := fmod(float(c["come_t"]), 0.62) / 0.62
			rot = -0.05 * sin(u * PI)          # joga a cabeça pra trás no gole
		elif c["est"] == "espera" and f < 0.3:
			p.x += sin(t * 34.0) * 1.1         # tremendo de raiva
			mod = Color.WHITE.lerp(Color(1.0, 0.62, 0.55), 0.6 + 0.4 * sin(t * 8.0))
			if fmod(t, 0.5) < 0.25 and ncol > 1: col = 1
		elif c["est"] in ["espera", "fila"]:
			# distrai: olha pro lado, coça, volta
			var z := fmod(t, 7.0)
			if z > 4.2 and z < 5.0: row = 1
			elif z > 5.6 and z < 6.3: row = 3
			elif z > 2.0 and z < 2.5 and ncol > 1: col = 1 + int(z * 8.0) % (ncol - 1)
	if c["bravo"]: mod = Color(1.0, 0.72, 0.66)
	var a := clampf((_t - float(c["nasce"])) * 4.0, 0.0, 1.0)
	if c["est"] == "sai" and (c["cam"] as Array).size() <= 1 and float(c["esp"]) <= 0.0:
		a = clampf((p.y - 231.0) / 8.0, 0.0, 1.0)
	mod.a = a
	if p.y < 304.0: _sombra(p + Vector2(0, -1), _alt(p.y) * 0.17)
	_des_sprite(c["pid"], p, _alt(p.y), row, mini(col, ncol - 1), mod, rot, sobe)

func _des_cao() -> void:
	var p: Vector2 = cao["p"]; var tx: Texture2D = _tex["fiado"]
	if tx == null: return
	var h := 66.0 * lerpf(0.6, 1.0, clampf((p.y - 210.0) / 90.0, 0, 1)) * _k
	var col := 1 + int(float(cao["t"]) * 10.0) % 4 if cao.get("anda", false) else 0
	_sombra(p + Vector2(0, -2), 14.0)
	var y := 0.0 if col > 0 else absf(sin(float(cao["t"]) * 3.0)) * 1.2 * _k
	draw_texture_rect_region(tx, Rect2(_p(p) - Vector2(h / 2.0, h * 43.0 / 48.0 + y), Vector2(h, h)), Rect2(col * 48, int(cao["row"]) * 48, 48, 48))

## o copo (ou o salgado) na mão do freguês: sobe até a boca, desce, e vai acabando
func _des_come(c: Dictionary) -> void:
	if (c["come"] as Array).is_empty(): return
	var it: String = c["come"][0]
	var t: float = c["come_t"]; var p: Vector2 = c["p"]
	var u := fmod(t, 0.62) / 0.62
	var boca := sin(clampf(u, 0, 1) * PI) if t < 1.86 else 0.0
	var pos := p + Vector2(lerpf(26.0, 9.0, boca), lerpf(-56.0, -102.0, boca))
	if t < 0.18: pos = Vector2(p.x + 26, lerpf(-20.0, -52.0, t / 0.18) + p.y)
	var resta := clampf(1.0 - t / 1.9, 0.0, 1.0)
	_icone(it, _p(pos + Vector2(0, 14)), _k, "", false, resta, -0.6 * boca if it in ["cerveja", "pinga"] else 0.0)

## Desenho único de cada coisa. pe = base do objeto. resta < 1: já bebeu/mordeu.
func _icone(it: String, pe: Vector2, esc: float, res := "", sombra := false, resta := 1.0, rot := 0.0) -> void:
	var D: Array = ICONE[it]
	var tx: Texture2D = _tex[D[0]]; var src: Rect2 = D[1]
	var h: float = float(D[2]) * esc; var w := h * src.size.x / src.size.y
	if sombra:
		draw_set_transform(pe + Vector2(0, -1), 0.0, Vector2(1.0, 0.28)); draw_circle(Vector2.ZERO, w * 0.55, Color(0, 0, 0, 0.4)); draw_set_transform(Vector2.ZERO)
	var mod := Color.WHITE
	if res == "ontem": mod = Color(0.62, 0.85, 0.5)
	draw_set_transform(pe, rot, Vector2(1.0, 0.86) if res == "amassada" else Vector2.ONE)
	if resta >= 1.0:
		draw_texture_rect_region(tx, Rect2(-w / 2, -h, w, h), src, mod)
	elif it in ["cerveja", "pinga"]:
		var f := (1.0 - resta) * 0.85
		draw_texture_rect_region(tx, Rect2(-w / 2, -h, w, h * f), Rect2(src.position, Vector2(src.size.x, src.size.y * f)), Color(1, 1, 1, 0.3))
		draw_texture_rect_region(tx, Rect2(-w / 2, -h + h * f, w, h * (1.0 - f)), Rect2(src.position + Vector2(0, src.size.y * f), Vector2(src.size.x, src.size.y * (1.0 - f))))
	else:
		var f2 := ceilf((1.0 - resta) * 3.0) / 3.0 * 0.75        # três mordidas
		if it == "espeto": draw_texture_rect_region(tx, Rect2(-w / 2, -h, w * (1.0 - f2), h), Rect2(src.position, Vector2(src.size.x * (1.0 - f2), src.size.y)))
		else: draw_texture_rect_region(tx, Rect2(-w / 2, -h + h * f2, w, h * (1.0 - f2)), Rect2(src.position + Vector2(0, src.size.y * f2), Vector2(src.size.x, src.size.y * (1.0 - f2))))
	draw_set_transform(Vector2.ZERO)
	if res in ["espuma", "transbordou"]:      # escorrendo pelo copo
		for n in 4: draw_circle(pe + Vector2((n - 1.5) * w * 0.3, -h * (0.92 - 0.12 * (n % 2))), 3.2 * esc * 0.8, Color("fff8e8"))
	if res == "ontem":
		draw_circle(pe + Vector2(sin(_t * 9.0) * 11, -h - 5 + cos(_t * 7.0) * 5), 1.8, Color.BLACK)

func _des_brasa() -> void:
	var viva := 0
	for i in 2:
		var e: Dictionary = brasa[i]
		if e.is_empty(): continue
		viva += 1
		var st := _st_espeto(e); var p := _p(BRASA[i])
		var vt: float = e["vt"]
		var gira := cos(clampf(vt / 0.35, 0.0, 1.0) * PI) if vt < 0.35 else 1.0
		var pula := sin(clampf(vt / 0.35, 0.0, 1.0) * PI) * 16.0 * _k
		var nome := "espeto_queimado" if st == "torrou" else ("espeto_cru" if int(e["lados"]) == 0 else "espeto_pronto")
		var tom := 1.0 - 0.35 * clampf(float(e["seg"]) / _seg_lado(), 0.0, 1.0) if int(e["lados"]) == 0 else (0.86 + 0.14 * clampf(float(e["seg"]) / _seg_lado(), 0, 1))
		var s := 34.0 * _k
		draw_set_transform(p + Vector2(0, -13.0 * _k - pula), 0.0, Vector2(1.0, maxf(0.15, absf(gira))))
		draw_texture_rect(_tex[nome], Rect2(-s / 2, -s / 2, s, s), false, Color(tom, tom, tom))
		draw_set_transform(Vector2.ZERO)
		var topo := p + Vector2(0, -36.0 * _k)
		if st == "assa":
			var br := Rect2(topo + Vector2(-16, 0), Vector2(32, 6))
			draw_rect(br.grow(1), Color(0, 0, 0, 0.75)); draw_rect(Rect2(br.position, Vector2(32.0 * float(e["seg"]) / _seg_lado(), 6)), Color("ff9a3c"))
		elif st in ["vira", "pronto"]:
			var pul := 1.0 + 0.12 * sin(_t * 14.0)
			_texto("VIRA!" if st == "vira" else "TIRA!", topo + Vector2(-8 if i == 0 else 8, -2), int(17 * pul), UiTheme.YELLOW if st == "vira" else CORES[1], _tit)
	if viva > 0:
		draw_set_transform(_p(Vector2(220, 296)), 0.0, Vector2(1.0, 0.2)); draw_circle(Vector2.ZERO, 40.0 * _k, Color(1.0, 0.45, 0.1, 0.16 + 0.08 * sin(_t * 11.0))); draw_set_transform(Vector2.ZERO)

## seta quicando em cima da estação que alguém está pedindo e ainda não foi feita
func _des_chamadas() -> void:
	if not gesto.is_empty() or _fim: return
	var falta := {}
	for c: Dictionary in clientes:
		if c["est"] == "espera":
			for it: String in c["pedido"]: falta[it] = int(falta.get(it, 0)) + 1
	for it: String in falta:
		var feito := _conta_prontos(it)
		if it == "espeto": for e: Dictionary in brasa: if not e.is_empty(): feito += 1
		if feito >= int(falta[it]): continue
		var tp: Vector2 = EST_TOPO[it]
		if it == "espeto" and not ((brasa[0] as Dictionary).is_empty() and (brasa[1] as Dictionary).is_empty()): tp = Vector2(BRASA[0 if (brasa[0] as Dictionary).is_empty() else 1].x, tp.y)
		var p := _p(tp) + Vector2(0, -8.0 - 6.0 * absf(sin(_t * 5.0)))
		var s := PackedVector2Array([p, p + Vector2(-13, -14), p + Vector2(-5, -14), p + Vector2(-5, -26), p + Vector2(5, -26), p + Vector2(5, -14), p + Vector2(13, -14)])
		var fecha := s.duplicate(); fecha.append(s[0])
		draw_polyline(fecha, Color("2a130a"), 5.0, true)
		draw_colored_polygon(s, UiTheme.YELLOW)
	# primeiro pedido pronto: ensina a arrastar
	if ok == 0 and arr.is_empty() and prontos.size() > 0:
		var q: Dictionary = prontos[0]
		for c: Dictionary in clientes:
			if c["est"] == "espera" and (c["pedido"] as Array).has(q["item"]):
				var u := fmod(_t * 0.8, 1.0)
				var a := _p(Vector2(q["p"]) + Vector2(0, -20)); var b := _p(Vector2(c["p"]) + Vector2(0, -60))
				for n in 5: draw_circle(a.lerp(b, n / 5.0), 3.0, Color(UiTheme.YELLOW, 0.45))
				var hp := a.lerp(b, u)
				draw_arc(hp, 9.0 + 12.0 * u, 0, TAU, 24, Color(UiTheme.YELLOW, 1.0 - u), 3.0)
				draw_set_transform(hp, 0.0, Vector2.ONE * 0.55 * _k); draw_texture(_tex["mao_aponta"], Vector2(-71, -8)); draw_set_transform(Vector2.ZERO)
				break

func _topo(c: Dictionary) -> Vector2:
	var p: Vector2 = c["p"]
	return _p(p + Vector2(0, -_alt(p.y) * 0.96))

func _caixa(r: Rect2, ponta: Vector2, papel: Color, borda: Color) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = papel; st.border_color = borda; st.set_border_width_all(3); st.set_corner_radius_all(10)
	st.shadow_color = Color(0, 0, 0, 0.35); st.shadow_size = 2; st.shadow_offset = Vector2(0, 3)
	draw_style_box(st, r)
	var x := clampf(ponta.x, r.position.x + 18, r.end.x - 18)
	var rb := PackedVector2Array([Vector2(ponta.x, r.end.y + 9), Vector2(x - 8, r.end.y - 2), Vector2(x + 8, r.end.y - 2)])
	draw_colored_polygon(rb, papel)
	draw_line(rb[1], rb[0], borda, 3.0); draw_line(rb[2], rb[0], borda, 3.0)
	draw_line(rb[1] + Vector2(2, -1), rb[2] + Vector2(-2, -1), papel, 4.0)

func _des_balao(c: Dictionary) -> void:
	var tp := _topo(c)
	var falando := float(c["fala_t"]) > 0.0
	var pop := clampf((_t - float(c["fala_0"])) / 0.18, 0.05, 1.0)
	if c["est"] == "fiado": _des_fiado(c); return
	if c["est"] != "espera" or (c["pedido"] as Array).is_empty():
		if falando and c["est"] in ["espera", "sai"]: _des_fala(c["fala"], tp + Vector2(0, -2), pop)
		return
	var f := clampf(float(c["pat"]) / float(c["max"]), 0.0, 1.0)
	var trem := Vector2(sin(_t * 40.0) * 2.0, 0) if f < 0.3 else Vector2.ZERO
	var P: Array = c["pedido"]
	var bw := maxf(66.0, 42.0 * P.size() + 20.0); var bh := 60.0
	var linhas: Array = []
	if falando:
		var perto := clientes.any(func(o: Dictionary) -> bool: return not is_same(o, c) and o["est"] in ["espera", "fiado"] and absf(Vector2(o["p"]).x - Vector2(c["p"]).x) < 200.0)
		linhas = _quebra(String(c["fala"]), 176.0 if String(c["fala"]).length() < 52 else (194.0 if perto else 290.0), 14)      # com vizinho, fica estreito pra não tapar o pedido dele
		var lw := 0.0
		for l: String in linhas: lw = maxf(lw, _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
		bw = maxf(bw, lw + 22.0); bh += linhas.size() * 17.0
	var alvo: bool = not arr.is_empty() and arr["moveu"] and _alvo_em(arr["p"]) == c
	var r := Rect2(tp + Vector2(-bw / 2, -bh - 10) + trem, Vector2(bw, bh))
	r.position.x = clampf(r.position.x, 5, size.x - bw - 5); r.position.y = maxf(r.position.y, 43.0)
	_caixa(r, tp, Color("fff8e6").lerp(Color("ffb3a3"), 0.0 if f > 0.3 else 0.8), UiTheme.YELLOW if alvo else Color("3a2012"))
	var y := r.position.y + 18.0
	for l: String in linhas:
		draw_string(_font, Vector2(r.get_center().x - _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / 2, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("3a2012")); y += 17.0
	var by := r.end.y - 16.0
	for i in P.size():
		var it: String = P[i]
		var pe := Vector2(r.get_center().x + (i - (P.size() - 1) / 2.0) * 42.0, by)
		_icone(it, pe, {"cerveja": 1.08, "pinga": 1.5, "coxinha": 1.25, "espeto": 1.1}[it])
	var pb := Rect2(r.position.x + 8, r.end.y - 13, bw - 16, 7)
	draw_rect(pb.grow(1), Color("3a2012"))
	draw_rect(Rect2(pb.position, Vector2(pb.size.x * f, 7)), Color("e02a2a") if f < 0.3 else (Color("e8a020") if f < 0.55 else Color("3fbf3f")))
	if c["pid"] == chato: _texto("CHATO DO DIA", Vector2(r.get_center().x, r.position.y - 3), 13, UiTheme.YELLOW)

func _des_fala(txt: String, ponta: Vector2, pop: float) -> void:
	ponta.y = maxf(ponta.y, 100.0)
	MgUi.balao(self, ponta, txt, 190.0, 14, 0, pop)

func _botoes_fiado(c: Dictionary) -> Array:
	var tp := _topo(c)
	var x := clampf(tp.x, 92, size.x - 92); var y := maxf(tp.y - 62.0, 90.0)
	return [Rect2(x - 84, y, 80, 48), Rect2(x + 4, y, 80, 48)]

func _des_fiado(c: Dictionary) -> void:
	var B := _botoes_fiado(c); var a: Rect2 = B[0]; var b: Rect2 = B[1]
	var r := Rect2(a.position + Vector2(-7, -44), Vector2(182, 100))
	_caixa(r, _topo(c), Color("fff8e6"), Color("3a2012"))
	draw_texture_rect(_tex["caderneta"], Rect2(r.position + Vector2(8, 3), Vector2(36, 36)), false)
	draw_string(_font, r.position + Vector2(48, 18), "Quer fiado:", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("3a2012"))
	draw_string(_tit, r.position + Vector2(48, 36), GS.brl(c["pago"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("3a2012"))
	draw_rect(Rect2(r.position + Vector2(8, 40), Vector2(166.0 * clampf(float(c["fia_t"]) / 8.0, 0, 1), 4)), Color("e8a020"))
	for j in 2:      # os dois iguais: o botão não entrega qual é o melhor
		var q: Rect2 = B[j]
		var st := UiTheme.btn_box(Color("8a5a2c"), Color("3a2012"), 6)
		draw_style_box(st, q)
		_texto("ANOTA" if j == 0 else "NEGA", q.get_center() + Vector2(0, 4), 18, UiTheme.CREAM, _tit)

func _des_pop(f: Dictionary) -> void:
	var u: float = float(f["t"]) - float(f["t0"])
	var esc := minf(1.0, u / 0.12) * (1.0 + 0.3 * maxf(0.0, 1.0 - u * 6.0))
	var a := clampf((1.5 - float(f["t"])) * 4.0, 0.0, 1.0)
	var p := _p(f["p"]) + Vector2(0, -26.0 * u)
	p.y = maxf(p.y, 62.0)
	var fs := maxi(13, int(float(f["fs"]) * esc))
	var w := _tit.get_string_size(f["txt"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	p.x = clampf(p.x, w / 2 + 6, size.x - w / 2 - 6)
	_texto(f["txt"], p, fs, Color(f["c"], a), _tit)
	for i in int(f["e"]): _estrela(p + Vector2((i - (int(f["e"]) - 1) / 2.0) * 22.0, -30.0), 10.0 * esc, a)

func _estrela(c: Vector2, r: float, a := 1.0, cor := Color("ffd24a")) -> void:
	var pts := PackedVector2Array()
	for i in 10: pts.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * 0.45))
	var l := pts.duplicate(); l.append(pts[0])
	draw_polyline(l, Color(Color("2a130a"), a), 5.0, true); draw_colored_polygon(pts, Color(cor, a))

func _des_hud(W: float) -> void:
	MgUi.faixa(self, 0, 40, W, 0.78)
	var tx := "CAIXA %s" % GS.brl(money)
	var w := _tit.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_texture_rect(_tex["dinheiro"], Rect2(W - w - 48, 3, 32, 32), false)
	_texto_esq(tx, Vector2(W - w - 12, 26), 18, Color("8dff6a"))
	if gesto.is_empty(): MgUi.combo(self, _p(Vector2(511, 196)), embalo, embalo_t)
	if msg_t > 0.0 and msg != "" and not _fim:      # o recado entra no lugar do título, sem tapar balão nenhum
		var ex := 10.0
		if msg_quem != "":
			if not _tex.has("r_" + msg_quem): _tex["r_" + msg_quem] = load("res://assets/portraits/%s.png" % msg_quem) if ResourceLoader.exists("res://assets/portraits/%s.png" % msg_quem) else null
			if _tex["r_" + msg_quem] != null: draw_texture_rect(_tex["r_" + msg_quem], Rect2(6, 2, 34, 34), false); ex = 46.0
		var larg := W - w - 58.0 - ex
		var fs := MgUi.cabe(msg, larg, 16)
		if fs >= 14: _texto_esq(msg, Vector2(ex, 25), fs, UiTheme.CREAM, _font)
		else:
			var L := _quebra(msg, larg, 14)
			for i in mini(2, L.size()): _texto_esq(L[i], Vector2(ex, 16 + i * 17), 14, UiTheme.CREAM, _font)
		return
	_texto_esq(titulo if rush else "BALCÃO DO OSVALDO", Vector2(12, 26), 18, UiTheme.YELLOW)
	_texto("ATENDIDOS %d DE %d" % [ok, total], Vector2(W / 2, 25), 16, UiTheme.CREAM, _tit)

func _des_fim(W: float, H: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.5))
	var r := Rect2(W / 2 - 190, H / 2 - 82, 380, 164)
	draw_style_box(UiTheme.btn_box(Color("3a2414"), Color("c99a5b"), 6), r)
	_texto("FECHOU O MOVIMENTO!", Vector2(W / 2, r.position.y + 34), 26, UiTheme.YELLOW, _tit)
	_texto("%d de %d atendidos" % [ok, total], Vector2(W / 2, r.position.y + 62), 18, UiTheme.CREAM, _tit)
	_texto("Caixa %s  (caixinha %s)" % [GS.brl(money), GS.brl(caixinha)], Vector2(W / 2, r.position.y + 86), 16, Color("8dff6a"))
	if fiado_total > 0.0: _texto("Pendurado na caderneta: %s" % GS.brl(fiado_total), Vector2(W / 2, r.position.y + 107), 15, Color("ffb09a"))
	var n := 1 if ok * 2 >= total else 0
	if ok >= total - 1: n = 2
	if ok == total and perfeitos * 2 >= total: n = 3
	for i in 3: _estrela(Vector2(W / 2 + (i - 1) * 36, r.end.y - 28), 14.0, 1.0, Color("ffd24a") if i < n else Color("5a4a3c"))

# ---------- mão do Osvaldo (braço desenhado no PixelLab), copo e estufa
## imagem de braço: gira em volta do ponto que segura
func _pose(im: String, onde: Vector2, pega: Vector2, esc: float, giro := 0.0, corte := Rect2()) -> void:
	var tx: Texture2D = _tex[im]
	if not corte.has_area():
		draw_set_transform(onde, giro, Vector2(esc, esc)); draw_texture(tx, -pega); draw_set_transform(Vector2.ZERO); return
	# recorta na moldura: o braço não vaza da janelinha
	var T := Transform2D(giro, Vector2(esc, esc), 0.0, onde); var sz := tx.get_size()
	var q := PackedVector2Array([T * -pega, T * (Vector2(sz.x, 0) - pega), T * (sz - pega), T * (Vector2(0, sz.y) - pega)])
	var c := PackedVector2Array([corte.position, Vector2(corte.end.x, corte.position.y), corte.end, Vector2(corte.position.x, corte.end.y)])
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(q, c):
		var uv := PackedVector2Array(); var I := T.affine_inverse()
		for v in poly: uv.append((I * v + pega) / sz)
		draw_colored_polygon(poly, Color.WHITE, uv, tx)

func _elipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24: pts.append(c + Vector2(cos(TAU * i / 24.0) * rx, sin(TAU * i / 24.0) * ry))
	draw_colored_polygon(pts, col)

func _des_arrasto() -> void:
	var p: Vector2 = arr["p"]; var q: Dictionary = arr["q"]
	var m := p + Vector2(0, 20)
	_pose("mao_bandeja", m, Vector2(367, 90), 0.56 * _k)      # leva na bandeja
	_icone(q["item"], m + Vector2(0, 3), 1.35 * _k, q["res"], true)

func _des_gesto() -> void:
	var r := _painel(); var W := r.size.x; var H := r.size.y; var g := gesto
	draw_rect(Rect2(0, 40, size.x, size.y - 40), Color(0, 0, 0, 0.42))
	draw_rect(Rect2(r.position + Vector2(5, 6), r.size), Color(0, 0, 0, 0.5))
	draw_rect(r, Color("2b1a10"))
	var ft: Texture2D = _tex["mao_fundo"]; var fs := ft.get_size(); var fk := maxf(W / fs.x, H / fs.y)
	draw_texture_rect_region(ft, r, Rect2((fs - r.size / fk) / 2.0, r.size / fk), Color(0.72, 0.68, 0.66))
	if g["modo"] == "coxinha": _des_estufa(r)
	else: _des_copo(r)
	# moldura
	draw_rect(r, Color("c99a5b"), false, 4.0); draw_rect(r.grow(3), Color("3a2012"), false, 2.0)
	var tit: String = {"cerveja": "CERVEJA", "pinga": "PINGA", "coxinha": "COXINHA"}[g["modo"]]
	var cx := r.get_center().x
	if String(g["res"]) != "":
		var R: Array = RES_TXT[g["res"]]
		var u := float(g["fim"]) - (0.3 if g["modo"] != "coxinha" else 0.0)
		_texto(R[0], Vector2(cx, r.end.y - 14), int(lerpf(36, 27, clampf(u * 5.0, 0, 1))), CORES[R[1]], _tit)
	else:
		# título do lado que a mão não está
		var tx := r.position.x + W * (0.77 if g["modo"] != "coxinha" or Vector2(g["mao"]).x < W * 0.5 else 0.23)
		_texto(tit, Vector2(tx, r.position.y + 28), 22, UiTheme.YELLOW, _tit)
		var D: Array = {"cerveja": ["virou demais: espuma", "solta na linha verde"], "pinga": ["mira no copinho", "solta na linha verde"], "coxinha": ["a esverdeada", "é de ontem"]}[g["modo"]]
		for i in 2: _texto(D[i], Vector2(tx, r.position.y + 48 + i * 18), 14, UiTheme.CREAM)
	if float(g["fim"]) < 0.0 and not g["seg"] and float(g["liq"]) + float(g["esp"]) < 0.02:
		_texto("ARRASTA ATÉ A BOA E SEGURA" if g["modo"] == "coxinha" else "ARRASTA PRA BAIXO PRA VIRAR", Vector2(cx, r.end.y - 12), int(18 + sin(_t * 8.0)), UiTheme.YELLOW, _tit)

func _des_copo(r: Rect2) -> void:
	var g := gesto; var G := _geo(); var o := r.position
	var W: float = G["W"]; var H: float = G["H"]; var pg: bool = G["pg"]
	var base: Vector2 = o + Vector2(G["base"]); var gh: float = G["gh"]; var tw: float = G["gw"]; var bw: float = G["botw"]
	var tip: Vector2 = o + Vector2(G["tip"])
	var liq := minf(float(g["liq"]), 1.0); var esp := minf(float(g["esp"]), 1.2); var tot := float(g["liq"]) + float(g["esp"])
	var cor := Color(0.94, 0.86, 0.55, 0.9) if pg else Color("f0a818")
	var der: float = g["der"]
	if der > 0.02: _elipse(o + Vector2(W * 0.55, H * 0.86), W * 0.08 + der * W * 0.4, H * 0.025 + der * H * 0.04, Color(cor, 0.55))
	_elipse(base + Vector2(0, 1), bw * 0.62, 5, Color(0, 0, 0, 0.35))
	_enche(base, bw, tw, gh, 0.0, liq, cor)
	if not pg: _enche(base, bw, tw, gh, liq, minf(liq + esp, 1.0), Color("fff8e8"))
	if not pg and liq > 0.05:
		for n in 7: draw_rect(Rect2(base + Vector2(-bw * 0.3 + fmod(n * 13.7, bw * 0.6), -fmod(_t * 40.0 + n * 17.0, gh * liq + 1.0)), Vector2(2, 2)), Color(1, 1, 1, 0.65))
	draw_texture_rect(_tex["mao_copo"], Rect2(base.x - tw / 0.92 / 2.0, base.y - gh * 1.04, tw / 0.92, gh * 1.07), false)
	var ly := base.y - gh * 0.86
	draw_line(Vector2(base.x - tw / 2 - 10, ly), Vector2(base.x + tw / 2 + 10, ly), Color("4fd35a"), 3.0)
	_texto_esq("ponto", Vector2(base.x + tw / 2 + 14, ly + 5), 15, Color("4fd35a"))
	if tot > 1.0:
		for n in 5: draw_rect(Rect2(base + Vector2(tw / 2 + 1, -gh + n * 12 + fmod(_t * 60.0, 12.0)), Vector2(4, 6)), Color("fff8e8") if not pg else cor)
	var fx: float = g["fluxo"]
	if fx > 0.0:      # o fio sai da ponta do gargalo e cai no copo (ou no balcão)
		var nivel := base.y - gh * minf(tot, 1.0)
		var dentro := absf(tip.x + fx * 6.0 - base.x) < tw / 2 - 2.0 and tip.y < nivel
		var ate := nivel if dentro else base.y + 4.0
		var pts := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			pts.append(tip.lerp(tip + Vector2(fx * 10, 8), u).lerp((tip + Vector2(fx * 10, 8)).lerp(Vector2(tip.x + fx * 6, ate), u), u))
		draw_polyline(pts, cor, (2.0 if pg else 3.0) + fx * (1.5 if pg else 3.0))
		for n in 4:
			var a := _t * 20.0 + n * 1.6
			draw_rect(Rect2(tip.x + fx * 6 + cos(a) * (4 + n * 2), ate - absf(sin(a)) * (5 + n * 2), 3, 3), Color("fff8e8") if dentro and not pg else cor)
	for x: Array in g["gotas"]:
		var gt: float = x[1]
		draw_rect(Rect2(o + Vector2(x[0]) + Vector2(sin(float(x[2])) * 22.0 * gt, -sin(gt * 3.1) * 16.0), Vector2(3, 3)), Color(cor, 1.0 - gt))
	# o braço do Osvaldo com a garrafa na mão
	_pose(("mao_pinga_" if pg else "mao_cerveja_") + str(G["k"]), o + Vector2(g["mao"]), G["pega"], G["esc"], G["giro"], _painel())

func _des_estufa(r: Rect2) -> void:
	var g := gesto; var o := r.position; var W := r.size.x; var H := r.size.y; var oy := _sobe_painel(W, H)
	var ex := W * 0.04; var ew := W * 0.92; var eh := ew * 0.583; var ey := W * 0.775 - oy - eh
	var chao := ey + eh * 0.8; var cs := W * 0.150
	_elipse(o + Vector2(W / 2, W * 0.775 - oy), ew * 0.48, W * 0.03, Color(0, 0, 0, 0.4))
	draw_colored_polygon(PackedVector2Array([o + Vector2(ex + ew * 0.13, ey + eh * 0.16), o + Vector2(ex + ew * 0.87, ey + eh * 0.16), o + Vector2(ex + ew * 0.91, ey + eh * 0.7), o + Vector2(ex + ew * 0.09, ey + eh * 0.7)]), Color("d9a660"))
	draw_texture_rect_region(_tex["mao_estufa"], Rect2(o + Vector2(ex, ey), Vector2(ew, eh)), Rect2(19, 13, 307, 179))
	for i in 5:
		if int(g["pego"]) == i: continue
		var cx := ex + ew * (COX0 + COXP * i); var velha: bool = g["cox"][i]
		_coxinha(o + Vector2(cx, chao), cs, velha)
		if velha:
			for n in 2: draw_circle(o + Vector2(cx + sin(_t * 9.0 + i + n * 2.0) * 14, chao - cs + cos(_t * 7.0 + i + n) * 7), 2.4, Color.BLACK)
			_texto("ontem", o + Vector2(cx, chao + 17), 14, Color("c6f08f"))
	# a mão com a pinça: desce quando o dedo para em cima, fecha e sobe com a coxinha
	var m: Vector2 = g["mao"]; var pg := int(g["pego"]) >= 0; var esc := W * 0.0022
	var desce: float = float(g["feche"]) if not pg else 1.0 - minf(1.0, float(g["subir"]) * 2.2)
	var alt := 123.0 * esc; var alto := W * 0.13 - oy
	var my := alto + desce * (chao - cs * 0.6 - alt - alto)
	if not pg: _elipse(o + Vector2(m.x, chao + 3), cs * 0.4, 4, Color(1, 1, 0.6, 0.45))      # em cima de qual está
	else: _coxinha(o + Vector2(m.x, my + alt + cs * 0.62), cs, g["cox"][int(g["pego"])])
	_pose("mao_pinca_1" if pg or float(g["feche"]) > 0.8 else "mao_pinca_0", o + Vector2(m.x, my), Vector2(125, 165), esc, -0.42, r)

func _coxinha(pe: Vector2, s: float, velha: bool) -> void:
	var src: Rect2 = ICONE["coxinha"][1]
	var h := s * src.size.y / src.size.x
	draw_texture_rect_region(_tex["coxinha"], Rect2(pe.x - s / 2, pe.y - h, s, h), src, Color(0.62, 0.85, 0.5) if velha else Color.WHITE)

func _enche(base: Vector2, botw: float, topw: float, gh: float, a: float, b: float, col: Color) -> void:
	if b - a < 0.005: return
	var wa := lerpf(botw, topw, a) / 2 - 2; var wb := lerpf(botw, topw, b) / 2 - 2
	draw_colored_polygon(PackedVector2Array([base + Vector2(-wa, -gh * a), base + Vector2(wa, -gh * a), base + Vector2(wb, -gh * b), base + Vector2(-wb, -gh * b)]), col)

# ---------- letras (mínimo 13, sempre com contorno fora do balão)
func _texto(s: String, c: Vector2, fs: int, col: Color, f: Font = null) -> void:
	if f == null: f = _font
	_texto_esq(s, c - Vector2(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(fs, 13)).x / 2, 0), fs, col, f)

func _texto_esq(s: String, p: Vector2, fs: int, col: Color, f: Font = null) -> void:
	if f == null: f = _tit
	fs = maxi(fs, 13)
	draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.12, 0.05, 0.02, col.a))
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _quebra(s: String, larg: float, fs: int) -> Array:
	var L: Array = []; var cur := ""
	for w in s.split(" "):
		var t := (cur + " " + w).strip_edges()
		if _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > larg and cur != "": L.append(cur); cur = w
		else: cur = t
	if cur != "": L.append(cur)
	return L
