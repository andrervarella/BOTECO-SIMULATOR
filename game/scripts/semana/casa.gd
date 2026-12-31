extends RefCounted
## A CASA DO ADILSON (22/12/2026, pedido do André): o objetivo grande do Adilson no jogo.
## A ex mandou ele embora; ele dorme num terreno com barraco de lona do lado do bar e vai levantando a casa.
## SISTEMA DE UPGRADE SIMPLES, em 6 níveis que se veem no mapa (assets/props/casa_adilson_N.png):
##   0 barraco de lona -> 1 paredes de bloco -> 2 telhado -> 3 porta e janela -> 4 reboco e pintura -> 5 caprichada
## Para subir de nível precisa de DUAS coisas:
##   1) o material do nível, comprado na vendinha do Zizico com o dinheiro do ADILSON (torneira x ralo do post de economia);
##      o telhado também sai de graça num rolo com o Prefeito, em troca de uma placa dele na sua casa;
##   2) a obra do Vardeci chegar no ponto daquele nível (bico de servente, prensa, adiantamento: o sistema que já existia).
## Tonhão e Osvaldo NÃO pagam material: ajudam trabalhando na obra (decisão do Claude a pedido do André, 22/12).
## O Adilson dorme na casa sempre, do jeito que ela estiver. Valores = hipótese de balanceamento (1 a 2 dias por nível).

const NIVEIS := [
	{"nome": "Barraco de lona", "dorme": "no colchão do barraco de lona, com a goteira pingando no pé"},
	{"nome": "Paredes de bloco", "kit": "blocos e cimento", "preco": 15.0, "limiar": 45,
		"zizico": "Égua, macho! Bloco eu tenho. Cimento também. Esse aqui venceu em março, mas cimento vencido é cimento maturado. Segura mais.",
		"dorme": "entre quatro paredes de bloco cru e nenhum teto, olhando as estrelas por obrigação"},
	{"nome": "Telhado", "kit": "telhas de fibrocimento", "preco": 25.0, "limiar": 60,
		"zizico": "Telha? Tenho seis. As outras eu vendo amanhã, que o caminhão traz. O caminhão é o meu cunhado de carrinho de mão.",
		"dorme": "debaixo de telhado, finalmente seco (menos no canto da goteira, que é tradição)"},
	{"nome": "Porta e janela", "kit": "porta, janela e grade", "preco": 25.0, "limiar": 75,
		"zizico": "A porta é de demolição, macho. Veio de uma igreja. Se ouvir um sino à noite, é normal.",
		"dorme": "com porta e janela, trancado pela primeira vez desde o divórcio"},
	{"nome": "Reboco e pintura", "kit": "massa, tinta e rolo", "preco": 30.0, "limiar": 90,
		"zizico": "A tinta é verde-esperança, macho. Era pra ser branco-gelo, mas misturaram errado na fábrica. Fábrica é minha cozinha.",
		"dorme": "na casa rebocada e pintada, com cheiro de tinta e vitória"},
	{"nome": "Casa caprichada", "kit": "portão, churrasqueira e planta", "preco": 40.0, "limiar": 100,
		"zizico": "Churrasqueira de tambor, portão de grade e duas samambaias. Com isso aí tu vira o Prefeito da rua, macho.",
		"dorme": "na casa caprichada, com portão, samambaia, luzinha de festa e churrasqueira de tambor na porta"},
]

## O que a ex manda no zap a cada nível (só escrito: ela nunca aparece).
const ZAP_EX := [
	"",
	"Tá fazendo parede pra quê, Adilson? Pra chorar encostado?",
	"Telhado é? Pena que não tem telhado pra tua cara de pau.",
	"Porta nova. Que bom. Agora você tem porta pra bater na cara de alguém que não seja eu.",
	"Verde-esperança... Você sempre teve péssimo gosto. Por isso casou comigo.",
	"Vi a churrasqueira no grupo da família. Sábado eu levo o instrutor da autoescola. Brincadeira. Ou não.",
]

const LINHA_VARDECI_FALTA := "Pra mim continuá as obra, patrão, tá fartano %s. Sem os materiar nóis só pode fazê as parte mais difícir: discansá. Nas venda do Zizico tem."

static func nivel() -> int: return int(GS.f("casa_nivel", 0))
static func max_nivel() -> int: return NIVEIS.size() - 1
static func prox() -> Dictionary: return NIVEIS[nivel() + 1] if nivel() < max_nivel() else {}
static func kit_ok() -> bool: return nivel() < max_nivel() and GS.f("casa_kit_%d" % (nivel() + 1), false)
static func textura() -> String: return "res://assets/props/casa_adilson_%d.png" % nivel()
static func onde_dorme() -> String: return String(NIVEIS[nivel()]["dorme"])

## A obra do Vardeci não passa do ponto do próximo nível enquanto não tiver o material dele.
static func teto_obra() -> int:
	if nivel() >= max_nivel(): return 100
	return int(prox()["limiar"]) if not kit_ok() else 100

static func linha_hud() -> String:
	if nivel() >= max_nivel(): return "Casa do Adilson: PRONTA (nível 5)!"
	var p: Dictionary = prox()
	return "Casa do Adilson: nível %d/5. Próximo: %s (%s no Zizico)." % [nivel(), p["nome"], "material ok" if kit_ok() else GS.brl(float(p["preco"]))]

## Atualiza o desenho da casa no mapa da rua (se estiver nele).
static func atualiza_mapa(M) -> void:
	if M.map_data.is_empty() or M.map_id != "rua": return
	var s = M.map_data["ysort"].get_node_or_null("casa_adilson")
	if s and ResourceLoader.exists(textura()):
		s.texture = load(textura())
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	if s: poe_placa(s)

## Placa do rolo da telha com o Prefeito ("ZÉ PROMESSA") fincada na frente da casa.
static func poe_placa(s: Node) -> void:
	if not GS.f("casa_placa_prefeito", false) or s.get_node_or_null("placa_prefeito") != null: return
	var pl := Sprite2D.new(); pl.name = "placa_prefeito"
	pl.texture = load("res://assets/props/placa_prefeito.png")
	pl.centered = false; pl.offset = Vector2(-32, -62); pl.position = Vector2(84, 4); pl.scale = Vector2(0.75, 0.75)
	s.add_child(pl)

# ------------------------------------------------------------------ VENDINHA DO ZIZICO
static func opcao_vendinha() -> Dictionary:
	if GS.current != "adilson" or nivel() >= max_nivel() or kit_ok(): return {}
	var p: Dictionary = prox()
	return {"t": "Material da casa: %s (%s)" % [p["kit"], GS.brl(float(p["preco"]))], "id": "casa_kit", "tag": "CASA",
		"disabled": GS.c("adilson")["money"] < float(p["preco"])}

## Na própria obra: o Adilson paga e um dos trigêmeos busca no Zizico (que só abre a prosa na quinta).
static func compra_na_obra(S, M) -> void:
	var p: Dictionary = prox()
	if not await S._pagar("adilson", float(p["preco"]), "", "material da casa: " + String(p["kit"])): return
	GS.setf("casa_kit_%d" % (nivel() + 1), true)
	Sfx.play("moedas", -4)
	await M.narrate(["Um dos trigêmeos do Tonhão foi buscar no Zizico. Voltou com %s, uma bala e sem o troco.",
		"Outro trigêmeo foi buscar no Zizico. Ou foi o mesmo. Trouxe %s num carrinho de feira. O carrinho era da Dona Cotinha.",
		"Chegou %s. Veio na bicicleta do Uélinton, com o Uélinton correndo atrás da bicicleta."][Variado.sorteia("kit_vem", 3)] % String(p["kit"]))
	GS.toast.emit("Material comprado: %s. Agora é a obra chegar em %d%% (tá em %d%%)." % [p["kit"], int(p["limiar"]), int(GS.f("obra_pct", 35))], "xp")

static func compra_kit(S, M) -> void:
	var p: Dictionary = prox()
	if not await S._pagar("adilson", float(p["preco"]), "", "material da casa: " + String(p["kit"])): return
	GS.setf("casa_kit_%d" % (nivel() + 1), true)
	await M.say("dico", String(p["zizico"]))
	await M.say("adilson", ["Bota na sacola, Zizico. E a nota?", "Isso aqui tem garantia?", "Zizico, eu vou construir uma casa ou um processo?"][randi() % 3])
	await M.say("dico", "Nota eu não tenho, macho. Tenho bala. (Balas: %d)" % (int(GS.f("balas", 0)) + 1))
	GS.setf("balas", int(GS.f("balas", 0)) + 1)
	GS.toast.emit("Material comprado: %s. Agora o Vardeci precisa trabalhar (obra em %d%%, precisa de %d%%)." % [p["kit"], int(GS.f("obra_pct", 35)), int(p["limiar"])], "xp")

# ------------------------------------------------------------------ ROLO COM O PREFEITO (telhado de graça)
static func opcao_prefeito() -> Dictionary:
	if nivel() != 1 or kit_ok() or GS.f("casa_pref_tentou", false): return {}
	return {"t": "Pedir telha 'da prefeitura' pra casa do Adilson", "id": "casa_telha", "tag": "ROLO"}

static func rolo_telha(S, M) -> void:
	var me: String = GS.current
	GS.setf("casa_pref_tentou", true)
	await M.say(me, "Prefeito, a casa do Adilson tá sem telhado. É um caso social, prefeito. É foto boa pra campanha.")
	await M.say("prefeito", "FOTO, maninho? Falou a minha língua! Programa 'Minha Telha, Minha Vida'! Só tem uma condiçãozinha...")
	if await S._check(me, S._asp_papo(me), 0.4, 0.1, "Telha da prefeitura"):
		GS.setf("casa_kit_2", true); GS.setf("casa_placa_prefeito", true)
		await M.desfecho("Minha Telha, Minha Vida", "O caminhão da prefeitura descarregou as telhas na porta. Junto veio uma placa: 'OBRA DA GESTÃO ZÉ PROMESSA'. O Prefeito tirou foto em cima do monte de areia. A telha é sua. A casa, segundo a placa, é dele.", {"moral": 6, S._asp_papo(me): 10}, "", me)
	else:
		Sfx.play("meme_trombone", -4)
		await M.desfecho("Telha prometida", "O Prefeito prometeu as telhas 'pra semana que vem', com fita e discurso. Te deu um boné e um calendário de 2019. Vai ter que comprar a telha no Zizico mesmo.", {"moral": -2, S._asp_papo(me): 3}, "", me)

# ------------------------------------------------------------------ SUBIR DE NÍVEL (na obra, com o Vardeci)
## Chamado no começo da conversa da obra. Devolve true se subiu.
static func tenta_subir(S, M) -> bool:
	if nivel() >= max_nivel(): return false
	var p: Dictionary = prox()
	var pct := int(GS.f("obra_pct", 35))
	if pct < int(p["limiar"]): return false
	if not kit_ok():
		# aviso do material: uma vez por turno (antes ele repetia duas vezes na mesma visita)
		var tk := "%d_%d" % [int(GS.f("dia", 2)), int(GS.f("turno", 0))]
		if String(GS.f("casa_aviso", "")) == tk: return false
		GS.setf("casa_aviso", tk)
		var fr: Array = [LINHA_VARDECI_FALTA, "Acabô os materiar, patrão. Farta %s. Nóis até trabaiava, mas cum quê? Cum sintimento?",
			"Farta %s, e quem compra é o Adirso. Nóis só entra cum os talento.", "Sem %s num tem casa, e sem casa nóis fica nas rede. Tá tudo interligado, patrão."]
		await M.say("vardeci", String(fr[Variado.sorteia("casa_falta", fr.size())]) % String(p["kit"]))
		return false
	var novo := nivel() + 1
	GS.setf("casa_nivel", novo)
	Sfx.play("moedas", -2)
	atualiza_mapa(M)
	GS.toast.emit("A CASA DO ADILSON SUBIU PRO NÍVEL %d: %s!" % [novo, String(NIVEIS[novo]["nome"]).to_upper()], "xp")
	var txt: String = [
		"",
		"Quatro paredes de bloco cru, uma delas meio torta. O Vardeci disse que é 'arquitetura de vanguarda'. O Fiado já escolheu um canto pra ele.",
		"Telhado em cima! Choveu na mesma noite e só pingou num canto. O Vardeci botou um balde e chamou de 'fonte decorativa'.",
		"Porta e janela com grade. A porta veio de uma igreja e às vezes o Padre Quirino passa e faz o sinal da cruz pra ela.",
		"Reboco e pintura verde-esperança. Dá pra ver a casa do outro lado da rua. Dá pra ver do espaço, segundo o Zé Maria.",
		"Muro, portão, samambaia, luzinha de festa e churrasqueira de tambor na porta. O Rubão inaugurou dançando na calçada, o Naldo cantou e o Vardeci chorou. A casa está PRONTA.",
	][novo]
	await M.desfecho("Casa nível %d: %s" % [novo, NIVEIS[novo]["nome"]], txt, {"moral": 6 + novo * 2})
	if ZAP_EX[novo] != "":
		GS.toast.emit("ZAP DA EX: \"%s\"" % ZAP_EX[novo], "info")
	if novo >= max_nivel(): GS.achieve("Casa própria (do jeito dela)")
	return true

# ------------------------------------------------------------------ CAUSOS DA OBRA (histórias virais adaptadas)
## Inspirados em casos que viralizaram (escada sem saída, casa em volta da árvore, pedreiro que pintou a casa errada,
## casa no terreno do vizinho, casa-corredor de 1,80 m, placa "não piche" pichada, música feita com barulho de obra).
## Recontados com os nossos personagens; nenhuma fala ou piada copiada. Um causo por dia, no máximo, ao visitar a obra.
## Cada um tem DUAS escolhas, cada uma com seu desfecho pronto.
const CAUSOS := [
	{"id": "escada", "nivel": 1, "voz": "c_escada",
		"fala": "Patrão! Nóis fez as escada pras laje. Ficô uma beleza. Só tem um pobrema: ela acaba nos teto.",
		"narra": "A escada sobe bonita, degrau por degrau, e bate a cabeça na laje. Não tem buraco. Não tem saída. Tem só o teto e o Vardeci orgulhoso lá em cima.",
		"a": ["Mandar desmanchar e fazer direito", "Escada nova", "O Vardeci desmanchou a escada chorando, como quem enterra um filho. Fez outra. Essa termina na janela do vizinho, mas pelo menos termina.", {"moral": 3}, -4, 0.0],
		"b": ["Deixar assim e postar no grupo do bairro", "Escada pro nada", "Você postou: 'escada pro céu, só falta a fé'. Bombou. O Expedito fez matéria, o Padre Quirino benzeu e o Zé Maria sobe todo dia pra 'pensar na vida'.", {"moral": 8}, 0, 0.0]},
	{"id": "arvore", "nivel": 1, "voz": "c_arvore",
		"fala": "Patrão, as parede do fundo ficô com uma árvre dentro. Num deu tempo de cortá. Agora ela é da famía.",
		"narra": "No meio do quarto, atravessando o bloco, tem um pé de goiaba. Tem até um passarinho morando. Ele chegou antes de você, então tecnicamente o inquilino é você.",
		"a": ["Pegar a serra emprestada do Tonhão e cortar", "Serra emprestada", "A serra do Tonhão não cortava desde 2009. Você levou a tarde inteira, a goiabeira venceu duas rodadas e o Tonhão cobrou aluguel da serra.", {"moral": -1}, 3, 5.0],
		"b": ["Deixar: casa com goiabeira na sala", "Casa com goiaba", "Sombra grátis, fruta no café da manhã e um passarinho que acorda você às cinco. A Dona Zuleide disse que árvore dentro de casa atrai sorte. E formiga.", {"moral": 6}, 0, 0.0]},
	{"id": "terreno", "nivel": 2, "voz": "c_terreno",
		"fala": "Patrão, tem uma nutiça boa e uma ruim. As boa: as parede do fundo tá linda. As ruim: ela tá nos terreno do vizinho.",
		"narra": "O Vardeci mediu o terreno 'de zóio fechado, técnica nova'. A parede ficou uns dois palmos dentro do quintal do vizinho, bem em cima do canteiro de couve.",
		"a": ["Ir conversar com o vizinho e oferecer churrasco na laje", "Acordo de couve", "O vizinho aceitou deixar a parede em troca de um churrasco por mês na sua laje e a couve replantada. Você ganhou um vizinho e perdeu a picanha de todo mês.", {"moral": 6}, 0, 0.0],
		"b": ["Fingir que sempre foi assim", "Parede de fato consumado", "O vizinho chamou o fiscal da prefeitura. O fiscal era primo do Prefeito, que mandou ele 'olhar com carinho'. Custou uma cervejada e o teu nome no santinho.", {"moral": -3}, 0, 10.0]},
	{"id": "corredor", "nivel": 2, "voz": "c_corredor",
		"fala": "Patrão, nóis teve uma ideia de inconomia: e se as casa fosse um corredô? Um metro e oitenta de largura. Cabe tudo. Só num cabe o sinhô deitado.",
		"narra": "O Vardeci desenhou no saco de cimento: sala, cozinha, banheiro e quarto, tudo enfileirado como vagão de trem. 'Meu corredor, minha vida', ele chamou.",
		"a": ["Topar a casa-corredor e economizar no bloco", "Meu corredor, minha vida", "Sobrou bloco, sobrou dinheiro (o Vardeci te devolveu dez reais, pela primeira vez na história). Mas pra trocar de roupa você tem que sair na rua.", {"moral": 2}, 2, -10.0],
		"b": ["Recusar: casa é casa, corredor é de hospital", "Casa larga", "O Vardeci ficou ofendido com a rejeição do projeto. Fez a casa larga, mas a porta saiu de lado. Ele disse que é 'homenagem ao corredor'.", {"moral": 1}, 0, 0.0]},
	{"id": "placa", "nivel": 3, "voz": "c_placa",
		"fala": "Patrão, sabe aquelas praca de favô num pichá? Picharo as praca. Escrevero embaixo: pichemo, e agora?",
		"narra": "A placa 'CASA NOVA, FAVOR NÃO PICHAR' amanheceu pichada, com resposta e assinatura. A letra é a do Tico. O spray é o que ele te vendeu ontem.",
		"a": ["Pintar por cima e botar outra placa", "Placa sobre placa", "Você pintou por cima. No dia seguinte tinha outra resposta: 'a tinta tava boa, cachorro'. Você desistiu de placa. A parede virou o mural do bairro.", {"moral": 1}, 0, 5.0],
		"b": ["Deixar: virou ponto turístico", "Ponto turístico", "Gente de outro bairro vem tirar foto na tua parede. O Zizico botou um isopor de geladinho na porta e não te paga comissão.", {"moral": 6}, 0, 0.0]},
	{"id": "som", "nivel": 1, "voz": "c_som",
		"fala": "Patrão, os tiozão da bicicreta passô e fez música com as marretada minha. Agora nóis num consegue batê prego fora dos ritmo.",
		"narra": "O Rubão parou a bicicleta na frente da obra, aumentou a caixinha e o Vardeci começou a marretar no tempo da música. O bairro inteiro parou pra ver.",
		"a": ["Entrar no ritmo e marretar junto", "Passinho da obra", "Você e o Vardeci assentaram uma fiada inteira no ritmo do eurodance. Ficou a parede mais reta da obra. O Rubão disse 'tchau brigadu' e foi embora satisfeito.", {"moral": 5}, 6, 0.0],
		"b": ["Mandar desligar o som: obra é coisa séria", "Obra séria", "O Rubão desligou a caixinha e te encarou em silêncio por um minuto inteiro. O Vardeci, sem música, dormiu na rede.", {"moral": -2}, -2, 0.0]},
	{"id": "pintou", "nivel": 4, "voz": "c_pintou",
		"fala": "Patrão... nóis pintô as casa. Pintô bem pintado. Só que as casa era da Dona Cotinha.",
		"narra": "A casa da Dona Cotinha amanheceu verde-esperança, com ela dentro, de bobes, olhando pela janela sem entender. A tua continua no reboco.",
		"a": ["Ir pedir desculpa pra Dona Cotinha", "Verde-Cotinha", "A Dona Cotinha amou o verde. Disse que nunca recebeu tanta visita na janela. Em agradecimento, te contou três fofocas e mandou o Vardeci pintar o muro dela também. De graça. O teu.", {"moral": 6}, 0, 0.0],
		"b": ["Dizer que foi ela que pediu", "Ela que pediu", "A Dona Cotinha espalhou pro bairro que você invadiu a casa dela com um pedreiro e uma lata de tinta. A versão dela tem perseguição e helicóptero.", {"moral": -4}, 0, 0.0]},
]

## Um causo por dia, no máximo, quando tem algum liberado pro nível da casa. Devolve true se aconteceu.
static func causo(S, M) -> bool:
	var d := int(GS.f("dia", 2))
	if int(GS.f("casa_causo_dia", 0)) == d or randf() > 0.6: return false
	var c: Dictionary = {}
	for k in CAUSOS:
		if nivel() >= int(k["nivel"]) and not GS.f("casa_causo_" + String(k["id"]), false):
			c = k; break
	if c.is_empty(): return false
	GS.setf("casa_causo_dia", d); GS.setf("casa_causo_" + String(c["id"]), true)
	var me: String = GS.current
	await M.say("vardeci", String(c["fala"]), String(c["voz"]))
	await M.narrate(String(c["narra"]))
	var id: String = await S._menu(me, "E agora?", [{"t": String(c["a"][0]), "id": "a"}, {"t": String(c["b"][0]), "id": "b"}])
	var o: Array = c[id]
	if int(o[4]) != 0: S._obra_add(int(o[4]))
	if float(o[5]) > 0.0: await S._pagar(me, float(o[5]), "", "causo da obra")
	elif float(o[5]) < 0.0: GS.add_money(-float(o[5]), me, "troco do Vardeci (milagre)")
	await M.desfecho(String(o[1]), String(o[2]), o[3])
	return true
