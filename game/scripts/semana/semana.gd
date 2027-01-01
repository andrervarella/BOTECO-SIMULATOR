extends RefCounted
## A SEMANA NO BAIRRO (depois do primeiro dia).
## 6 dias (terça a domingo). Cada dia tem 3 turnos com ponte narrativa: manhã do Adilson, tarde do Tonhão,
## noite do Seu Osvaldo. Cada turno tem 3 AÇÕES (conversas com escolha, apostas, minigames).
## Conversa sem escolha é grátis. No domingo à noite, o final da semana depende do que o jogador farmou.
## Sistemas: amizade Adilson x Tonhão, fofoca (ouvir/espalhar/usar), apostas (sinuca e truco), Del Rey da semana,
## cliente da oficina, cobrança de fiado, chato do bar, futebol e política (prefeito fictício).
## Valores de XP, chances e preços são hipóteses de balanceamento (ver docs/SEMANA-NO-BAIRRO.md).

const Sinuca := preload("res://scripts/minigames/sinuca.gd")
const Truco := preload("res://scripts/minigames/truco.gd")
const Conserto := preload("res://scripts/minigames/conserto.gd")
const Atendimento := preload("res://scripts/minigames/atendimento.gd")

var M   # main
var S   # story (para R())

const ORDER := ["adilson", "tonhao", "osvaldo"]
const TURNO_NOME := ["Manhã", "Tarde", "Noite"]
const DIAS := {2: "Terça", 3: "Quarta", 4: "Quinta", 5: "Sexta", 6: "Sábado", 7: "Domingo"}
const ACOES_POR_TURNO := 3

# ------------------------------------------------------------------ FOFOCAS
## v = verdade? Fofoca falsa espalhada vira vexame (perde moral, mas rende risada).
const FOFOCAS := [
	{"id": "nel_bicho", "alvo": "nelsinho", "v": true, "t": "O Nelsinho sonhou com o Fiado, jogou tudo no cachorro no jogo do bicho... deu vaca."},
	{"id": "geni_tigrinho", "alvo": "genivaldo", "v": true, "t": "O Genivaldo tá devendo pro tigrinho. O tigrinho tá mais rico que o bairro inteiro."},
	{"id": "beto_galo", "r": 1, "alvo": "beto", "v": true, "t": "O Beto apostou o salário num galo que fugiu pro telhado da igreja. O galo tá lá até hoje."},
	{"id": "naldo_janela", "r": 1, "alvo": "naldo", "v": true, "t": "O Naldo fez serenata na janela errada. Era a casa do Beto. A mulher do Beto pediu bis."},
	{"id": "firmino_dentadura", "alvo": "firmino", "v": false, "t": "O Seu Firmino apostou a dentadura no truco e perdeu. Tá comendo sopa desde sábado."},
	{"id": "gumer_patroa", "alvo": "gumercindo", "v": true, "t": "O Gumercindo diz que quem manda em casa é ele. Foi a patroa que mandou ele dizer isso."},
	{"id": "tonhao_curso", "alvo": "tonhao", "v": false, "t": "O Tonhão aprendeu mecânica num curso por correspondência. A apostila nunca chegou."},
	{"id": "osvaldo_agua", "r": 1, "alvo": "osvaldo", "v": true, "t": "O Seu Osvaldo bota água na pinga. A pinga já entrou na justiça."},
	{"id": "adilson_ex", "r": 1, "alvo": "adilson", "v": true, "t": "A ex do Adilson casou com o instrutor da autoescola que reprovou ele quatro vezes."},
	{"id": "bira_ouvintes", "alvo": "bira", "v": true, "t": "A Bira FM tem três ouvintes: a mãe do Bira, o Fiado e um rádio que ninguém desliga."},
	{"id": "nel_relogio", "alvo": "nelsinho", "v": true, "t": "O relógio importado do Nelsinho foi importado da feira de Caxias. De Caxias pra Caxias."},
	{"id": "beto_ipva", "alvo": "beto", "v": false, "t": "O Beto vendeu a caminhonete pra ele mesmo pra fugir do IPVA. E ainda deu calote em si mesmo."},
	{"id": "geni_mulher", "r": 1, "alvo": "genivaldo", "v": true, "t": "O Genivaldo diz que a mulher foi pra casa da mãe. A mãe diz que ela foi pra Bahia. Com o padeiro."},
	{"id": "naldo_peruca", "alvo": "naldo", "v": false, "t": "O black power do Naldo é peruca. Desde 1998. Tem até nome: Carlinhos."},
	{"id": "tonhao_dizimo", "r": 1, "alvo": "tonhao", "v": true, "t": "O Tonhão deve a borracharia, a padaria e a igreja. Até o dízimo tá no fiado."},
	{"id": "firmino_rinha", "alvo": "firmino", "v": true, "t": "O Seu Firmino ganhou uma aposta de rinha de galo em 1974 e conta essa história toda quarta."},
	{"id": "prefeito", "alvo": "", "v": true, "t": "O Prefeito Zé Promessa prometeu asfalto pela quarta eleição. O buraco da esquina já tem título de eleitor."},
	{"id": "gumer_cavalo", "alvo": "gumercindo", "v": false, "t": "O Gumercindo nunca andou a cavalo. O galpão dele é a garagem com um pôster de cavalo."},
	{"id": "prefeito_ponte", "r": 2, "alvo": "", "v": true, "t": "O Prefeito Zé Promessa inaugurou a mesma ponte três vezes. A ponte não existe. A fita cortada ele guarda em casa."},
	{"id": "beto_socio", "r": 2, "alvo": "beto", "v": true, "t": "O sócio secreto da Casa das Primas é o Beto do Rolo. O homem cobra aluguel até do pecado."},
	{"id": "firmino_baralho", "r": 2, "alvo": "firmino", "v": true, "t": "O baralho do Seu Firmino tem cinco zaps. Ele ganha no truco desde 1970 e ninguém nunca contou as cartas."},
	{"id": "osvaldo_caderneta", "r": 2, "alvo": "osvaldo", "v": true, "t": "O Seu Osvaldo tem uma segunda caderneta. Nela, quem deve é ele. Pro bairro inteiro."},
]
const CT := preload("res://scripts/semana/catacao.gd")
const TZ := preload("res://scripts/semana/tiozada.gd")
const RL := preload("res://scripts/semana/rolos.gd")
const DD := preload("res://scripts/semana/dedos.gd")
const VN := preload("res://scripts/semana/vendinha.gd")
const MO := preload("res://scripts/semana/momentos.gd")
const TR := preload("res://scripts/semana/trilha.gd")
const AB := preload("res://scripts/semana/abertura.gd")
const FAM := preload("res://scripts/semana/familia_tonhao.gd")
const DOM := preload("res://scripts/semana/domino.gd")
const NL := preload("res://scripts/semana/noite_lata.gd")
const CARA := preload("res://scripts/semana/caramelo.gd")
const GAG := preload("res://scripts/semana/gags.gd")
const RB := preload("res://scripts/semana/rubao.gd")
const CA := preload("res://scripts/semana/casa.gd")
const MT := preload("res://scripts/semana/mutirao.gd")
const VT := preload("res://scripts/semana/vantagens.gd")
const Desculpa := preload("res://scripts/minigames/desculpa.gd")
const Balcao := preload("res://scripts/minigames/balcao.gd")
const Apartar := preload("res://scripts/minigames/apartar.gd")
func raridade(id: String) -> int: return int(_fofoca(id).get("r", 0))
func _tag_raro(id: String) -> String: return ["", "BOMBA", "LENDÁRIA"][raridade(id)]
const FOFOCA_LV := [0, 20, 50, 90, 140, 200]
const FOFOCA_TITULO := ["Surdo de Boteco", "Ouvido de Tupperware", "Leva e Traz", "Correspondente da Esquina",
	"Central de Notícias do Bairro", "Língua Mais Rápida que a Bira FM"]

const DEFEITOS := ["sem freio de mão", "com a buzina tocando sozinha", "sem marcha a ré", "com a porta abrindo na curva",
	"soltando fumaça azul", "com o rádio preso na Bira FM", "sem limpador (e chovendo)", "com o banco caindo pra trás"]
const CLIENTES := ["beto", "gumercindo", "nelsinho", "genivaldo", "firmino"]
const DEFEITO_CLIENTE := {"beto": "a caminhonete que 'só ronca um pouquinho'", "gumercindo": "a carroça motorizada do galpão",
	"nelsinho": "uma moto 'de um amigo' sem documento", "genivaldo": "uma bicicleta com motor de liquidificador",
	"firmino": "o Fusca 1974 que ele chama de 'Brigitte'"}
const DEVEDORES := {"genivaldo": "Genivaldo 51", "nelsinho": "Nelsinho Caô", "tonhao": "Tonhão", "firmino": "Seu Firmino (rodada)", "adilson": "Adilson"}

# ================================================================== UTILITÁRIOS
func _f(k: String, d = 0): return GS.f(k, d)
func _sf(k: String, v) -> void: GS.setf(k, v)
func _inc(k: String, d := 1) -> void: GS.setf(k, int(GS.f(k, 0)) + d)

# ------------------------------------------------------------------ VIDA DE PEÃO (bebida, barriga, ressaca)
## Bebida: 1-2 doses = alegrinho (trucar e chavecar fica mais fácil), 3 = calibrado,
## 4+ = chumbado (carta embaça, mulher dá fora, sinuca treme). Bebeu 3+ = ressaca no dia seguinte.
## Barriga: 2 cheia, 1 beliscando, 0 roncando (cai um nível por dia; roncando atrapalha o bico).
const NIVEL_BEBADO := ["Sóbrio", "Alegrinho", "Calibrado", "Chumbado"]
const BARRIGA := ["Roncando", "Beliscando", "Cheia"]
func doses(pid: String) -> int: return int(_f(pid + "_doses", 0))
func nivel_bebado(pid: String) -> int:
	var d := doses(pid)
	return 0 if d == 0 else (1 if d <= 2 else (2 if d == 3 else 3))
func ressaca(pid: String) -> int: return int(_f(pid + "_ressaca", 0))
func barriga(pid: String) -> int: return int(_f(pid + "_barriga", 2))
func handicap(pid: String) -> float: return 0.5 * ressaca(pid) + (0.5 if barriga(pid) == 0 else 0.0) - VT.soma(pid, "mao") + Itens.soma(pid, "mao")

func _beber(pid: String, n := 1) -> void:
	var antes := nivel_bebado(pid)
	_sf(pid + "_doses", doses(pid) + n)
	Sfx.play("garrafa", -6)
	var nv := nivel_bebado(pid)
	if nv != antes:
		GS.toast.emit("%s tá %s" % [GS.NAMES[pid], NIVEL_BEBADO[nv].to_lower()], "loss" if nv == 3 else "xp")

func _comer(pid: String, n := 2) -> void:
	_sf(pid + "_barriga", mini(2, barriga(pid) + n))
	GS.toast.emit("Barriga: %s" % BARRIGA[barriga(pid)].to_lower(), "xp")

func status_vida(pid: String) -> String:
	var t := "Barriga %s • %s" % [BARRIGA[barriga(pid)].to_lower(), NIVEL_BEBADO[nivel_bebado(pid)].to_lower()]
	if ressaca(pid) > 0: t += " • ressaca %s" % ("braba" if ressaca(pid) >= 2 else "leve")
	if pid == "adilson" and (CT.latas() > 0 or CT.n_pecas() > 0): t += " • %d latinhas • %s" % [CT.latas(), CT.titulo_dr()]
	return t

## Vira o dia: quem bebeu acorda de ressaca, a barriga esvazia. Devolve o texto da manhã.
func _virada_vida() -> String:
	var fome: Array = []
	var linhas := []
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var d := doses(pid)
		var r := 2 if d >= 4 else (1 if d == 3 else 0)
		if VT.tem(pid, "figado"): r = maxi(0, r - 1)
		_sf(pid + "_ressaca", r)
		_sf(pid + "_doses", 0)
		if pid != "osvaldo":       # o Osvaldo belisca da estufa: barriga dele nunca ronca
			_sf(pid + "_barriga", maxi(1 if VT.tem(pid, "rango") else 0, barriga(pid) - 1))
		if r == 2:
			linhas.append(["%s acordou no banco da praça, de ressaca braba, com o Fiado de travesseiro.",
				"%s acordou de ressaca braba, de um sapato só, abraçado num cone.",
				"%s acordou de ressaca braba e jura que viu dois Osvaldos no balcão."][randi() % 3] % GS.NAMES[pid])
		elif r == 1:
			linhas.append("%s acordou com ressaca leve e um gosto de arrependimento." % GS.NAMES[pid])
		if pid != "osvaldo" and barriga(pid) == 0:
			fome.append(String(GS.NAMES[pid]))
	if fome.size() == 1:
		linhas.append(["A barriga do %s tá roncando mais alto que a caixa de som do Bira.", "A barriga do %s roncou tão forte que o Fiado respondeu.",
			"O %s acordou com fome e tentou morder o próprio sonho. Era de creme."][Variado.sorteia("ronco1", 3)] % fome[0])
	elif fome.size() > 1:
		linhas.append(["As barrigas do %s e do %s tão roncando em dueto, mais alto que a caixa de som do Bira.",
			"O estômago do %s ligou pro estômago do %s. Conversaram a noite toda. Reclamando.",
			"%s e %s sonharam com o mesmo torresmo. Brigaram no sonho.",
			"O %s e o %s não jantaram de novo. A Dona Cotinha ouviu daqui da rua e achou que era trovão."][Variado.sorteia("ronco2", 4)] % [fome[0], fome[1]])
	return " ".join(linhas)

func amizade() -> int: return int(GS.f("amizade", 55))
func _amz(d: int, por := "") -> void:
	var a := clampi(amizade() + d, 10, 100)   # nunca viram inimigos: o piso é 10
	GS.setf("amizade", a)
	if d != 0:
		GS.toast.emit("Amizade Adilson & Tonhão %s%d → %s" % ["+" if d > 0 else "", d, amizade_titulo()], "rep" if d > 0 else "loss")

static func amizade_titulo_de(a: int) -> String:
	if a < 25: return "Cara Feia"
	if a < 45: return "Colegas de Fiado"
	if a < 65: return "Parceiros de Cerveja"
	if a < 85: return "Compadres"
	return "Irmãos de Graxa"
func amizade_titulo() -> String: return amizade_titulo_de(amizade())

func fofoca_pts() -> int: return int(GS.f("fofoca_pts", 0))
static func fofoca_titulo_de(p: int) -> String:
	var lv := 0
	for i in FOFOCA_LV.size():
		if p >= FOFOCA_LV[i]: lv = i
	return FOFOCA_TITULO[lv]
func _fofoca_add(d: int) -> void:
	var old := fofoca_titulo_de(fofoca_pts())
	GS.setf("fofoca_pts", max(0, fofoca_pts() + d))
	var nw := fofoca_titulo_de(fofoca_pts())
	if nw != old:
		M._banner("REI DA FOFOCA SUBIU!", nw)

func known() -> Array: return GS.f("fofocas", [])
func _curta(t: String, n := 72) -> String:
	if t.length() <= n: return t
	var cut := t.substr(0, n)
	var sp := cut.rfind(" ")
	return (cut.substr(0, sp) if sp > 20 else cut) + "…"

func _fofoca(id: String) -> Dictionary:
	for x in FOFOCAS:
		if x["id"] == id: return x
	return {}
func _sabe_de(alvo: String) -> String:
	for id in known():
		if _fofoca(id).get("alvo", "") == alvo: return id
	return ""

func _check(pid: String, attr: String, base: float, per := 0.1, label := "") -> bool:
	var lv := GS.attr(pid, attr)
	var chance := base + per * lv
	var nb := nivel_bebado(pid)
	var bonus := ""
	if attr in ["paquera", "labia", "coragem", "resenha", "marra"]:
		if nb in [1, 2]:
			chance += 0.1 if nb == 1 else 0.12; bonus = " +bebida"
		elif nb == 3:
			if attr in ["paquera", "labia"]: chance -= 0.25; bonus = " -bêbado demais"
			else: chance += 0.05; bonus = " +bebida"
	if ressaca(pid) > 0: chance -= 0.06 * ressaca(pid); bonus += " -ressaca"
	if MO.sorte() != 0: chance += 0.07 * MO.sorte(); bonus += (" +benzido" if MO.sorte() > 0 else " -olho gordo")
	if barriga(pid) == 0 and pid != "osvaldo": chance -= 0.05; bonus += " -fome"
	if VT.teste(pid, attr) > 0.0: chance += VT.teste(pid, attr); bonus += " +nível"
	var bug := Itens.teste(pid, attr)      # bugiganga: ajuda de um lado, atrapalha do outro
	if bug != 0.0: chance += bug; bonus += " +bugiganga" if bug > 0.0 else " -bugiganga"
	var azar := int(_f("azar_" + pid, 0))
	if azar > 0: chance += 0.08 * mini(azar, 3); bonus += " +maré virando"
	chance = clampf(chance, 0.05, 0.92)
	var ok := randf() < chance
	if not ok and Itens.segunda(pid):
		ok = randf() < chance
		GS.toast.emit("A CUECA DA SORTE te deu outra chance!", "level")
	_sf("azar_" + pid, 0 if ok else azar + 1)
	if not ok and nb == 3 and attr == "paquera":
		GS.toast.emit("Bêbado demais: levou um fora!", "loss")
	GS.toast.emit("%s (%s %d%s → %d%%): %s" % [label if label != "" else "Teste", GS.ATTR_NAMES.get(attr, attr), lv, bonus, int(chance * 100), "deu certo!" if ok else "não colou"], "xp" if ok else "loss")
	if not ok:
		if pid == "adilson" and await Poderes.oferece(M, pid): ok = true
		else: Poderes.enche(M, pid, 25)
	return ok


# ------------------------------------------------------------------ METE O LOUCO EM TODO MENU (uma vez por dia em cada um)
## chave -> [opção, título bom, texto bom, título ruim, texto ruim, bônus em R$ quando dá certo]
const LOUCO_MENU := {
	"bira_bomba": ["Inventar uma bomba na hora: 'o Prefeito usa peruca'", "Furo inventado", "O bairro inteiro passou a olhar pra cabeça do Prefeito. Ele apareceu de chapéu. Pra Bira FM, isso é confirmação.", "Desmentido pela peruca", "O Prefeito ligou pra rádio ao vivo e puxou o próprio cabelo no telefone. Não dá pra ver por telefone, mas o Bira acreditou.", 0.0],
	"bira_menu": ["Tomar o microfone e narrar um gol que não aconteceu", "Gol de placa imaginário", "Você narrou trinta segundos de um gol do Unidos do Fiado. Três pessoas saíram na janela pra comemorar. O Lourival quer saber quem fez.", "Fora do ar", "O Bira puxou o fio do microfone. Você narrou o gol inteiro pra ninguém. Só o Fiado ouviu, e não comemorou.", 0.0],
	"exp_menu": ["Dar entrevista se passando por secretário de obras", "Secretário por um dia", "O Expedito te entrevistou por dez minutos. Você prometeu asfalto, metrô e praia. O Prefeito viu e gostou das propostas.", "Reconhecido ao vivo", "A Dona Cotinha gritou da janela teu nome, teu apelido e quanto tu deve no bar. Foi ao ar sem corte.", 0.0],
	"exp_bomba": ["Inventar que o Fiado é herdeiro de uma fortuna", "Cachorro milionário", "O Plantão deu a notícia. Agora três famílias dizem que o Fiado é delas. Ele aceitou os três potes de ração.", "Notícia furada", "O Expedito foi checar com o próprio Fiado. O Fiado negou com a cabeça. Você tá proibido de dar entrevista até segunda.", 0.0],
	"lata": ["Botar um botão e dizer que é moeda antiga, rara", "Numismata de boteco", "O Beto avaliou o botão em vinte reais. Ele entende de rolo, não de moeda. O botão tá na lata, com etiqueta.", "Botão é botão", "O Osvaldo reconheceu o botão. Era da camisa dele. Agora ele quer saber como foi parar no teu bolso.", 0.0],
	"lata_osv": ["Passar a lata de mesa em mesa cantando o hino", "Lata cantada", "Pagaram pra ele parar. É o primeiro cachê de silêncio do Brasil.", "Desafinou a lata", "O bar inteiro cantou junto, mais alto e pior. Ninguém botou nada. O Naldo cobrou direito autoral.", 0.0],
	"vardeci": ["Subir no andaime e mostrar como se faz", "Mestre de obras por cinco minutos", "Você assentou três tijolos retos. O Vardeci ficou tão ofendido que levantou e assentou dez, só pra provar que sabe.", "Andaime de fé", "O andaime era duas latas e uma tábua. Você desceu mais rápido do que subiu. O Vardeci nem acordou.", 0.0],
	"delrey_cobra": ["Ligar o Del Rey no tranco, ladeira abaixo", "Pegou no tranco", "O Del Rey pegou na descida. O freio não. Você parou no monte de areia do Vardeci, mas chegou dirigindo.", "Ladeira abaixo", "O Del Rey desceu a ladeira sem você e parou sozinho na porta da igreja. O Padre benzeu e cobrou o estacionamento.", 0.0],
	"bar_tonhao": ["Pedir uma gelada e mandar botar na conta do Prefeito", "Por conta da prefeitura", "O Osvaldo abriu uma página nova na caderneta: 'Prefeitura'. Já tem três geladas e nenhum pagamento. Igual à obra da ponte.", "Prefeito não tem conta", "O Osvaldo disse que o Prefeito já deve mais que você. A gelada voltou pro freezer, e você pro fim da fila.", 0.0],
	"bar_adilson": ["Pedir a saideira antes de pedir a primeira", "Saideira de entrada", "O Osvaldo ficou tão confuso que serviu. Você bebeu a saideira, depois a primeira, e foi embora na ordem certa.", "Fora de ordem", "O Osvaldo disse que saideira é pra quem já bebeu e já pagou. Você não fez nenhum dos dois.", 0.0],
	"bar_tonhao2": ["Arrancar a própria página da caderneta e comer", "Dívida digerida", "Você comeu a página. O Osvaldo tem cópia, mas ficou com tanto respeito que perdoou dez reais.", "Papel não mata fome", "O Osvaldo tem três cópias, uma no cofre. A página tinha gosto de tinta e de arrependimento.", 0.0],
	"tonhao_enrola": ["Dizer que o Del Rey foi abduzido", "Arquivo X da oficina", "O Adilson olhou pro céu por dois minutos. Depois perguntou se ET troca bobina. Você ganhou mais um dia.", "ET não leva Del Rey", "O Adilson apontou pro Del Rey, que tava atrás de você com o capô aberto. Nem ET quis.", 0.0],
	"cliente": ["Consertar de olho fechado, pra mostrar serviço", "Mecânico vidente", "Você apertou três parafusos no escuro e o carro pegou. O cliente pagou e ainda pediu a bênção.", "Apertou o dedo", "De olho fechado você apertou o dedo, o boné e a antena do rádio. O cliente foi embora de ônibus.", 12.0],
	"cobrar": ["Subir na mesa e ler a caderneta em voz alta, com nome e sobrenome", "Leitura dramática", "Ninguém quis ser o próximo nome. A caderneta nunca rendeu tanto.", "Leu o próprio nome", "Você leu a tua dívida com o fornecedor. O bar aplaudiu. Ninguém pagou.", 15.0],
	"chato": ["Gritar que o bar pegou fogo", "Incêndio de mentirinha", "Voltou todo mundo, menos o chato. Ele ainda tá correndo.", "Fogo amigo", "O Genivaldo apagou você. O chato ficou pra ajudar. Agora são dois problemas.", 0.0],
	"ferro": ["Trocar a bicicleta do Nelsinho por um para-choque", "Negócio de ocasião", "O Gumercindo aceitou e depois desfez, porque gaúcho não fica com coisa dos outros. Mas te deu cinco reais pela cara de pau.", "Bicicleta com dono", "O Nelsinho tava atrás da pilha de pneu e ouviu tudo. Você ficou devendo uma explicação e um pastel.", 5.0],
	"jurandir": ["Desafiar pra corrida de saco de latinha", "Campeão da reciclagem", "Você ganhou por meio saco. O Jurandir pediu revanche, antidoping e recontagem das latas.", "Perdeu pro profissional", "O Jurandir cata lata há trinta anos. Você cata poeira há cinco minutos.", 0.0],
	"vendinha": ["Mandar pendurar um pão com mortadela no nome do Osvaldo", "Fiado terceirizado", "O Zizico anotou no nome do Osvaldo. Égua, macho: agora o Osvaldo deve na vendinha e nem sabe.", "Zizico ligou pro bar", "O Zizico ligou pro Osvaldo pra confirmar. O Osvaldo veio pessoalmente dizer que não. Trouxe a caderneta.", 0.0],
	"prefeito": ["Pedir pra ser vice na chapa dele", "Vice de palanque", "O Prefeito te deu um santinho com teu nome escrito a caneta por cima do dele. Vale tanto quanto as promessas, mas é teu.", "Vice de nada", "O Prefeito disse que a chapa já tem vice: o cunhado. E suplente: o outro cunhado. Mas agradeceu o voto adiantado.", 0.0],
}

func _louco_pode(key: String) -> bool:
	return LOUCO_MENU.has(key) and int(_f("lm_" + key, 0)) != int(_f("dia"))

## Faz a loucura do menu: teste de coragem, desfecho bom ou ruim. Devolve true se deu certo.
func _louco_faz(key: String) -> bool:
	var me := GS.current
	var L: Array = LOUCO_MENU[key]
	_sf("lm_" + key, int(_f("dia")))
	var attr: String = MO.CORAGEM[me]
	var ok := await _check(me, attr, 0.42, 0.1, "Mete o louco")
	await CenasLouco.menu(M, key, ok, String(_f("chato", "")))
	if ok: VO.agenda_louco(key, me)
	if ok:
		if float(L[5]) > 0.0: GS.add_money(float(L[5]), me, "meteu o louco e deu certo")
		await M.desfecho(String(L[1]), String(L[2]), {"moral": 5, attr: 12})
	else:
		Sfx.play("fracasso", -6)
		await M.desfecho(String(L[3]), String(L[4]), {"moral": -5, attr: 4})
	return ok

## Menu com a opção METE O LOUCO do lugar (penúltima). Se for escolhida, resolve aqui e devolve `ret`.
func _menu_l(key: String, pid: String, text: String, opts: Array, ret := "nada") -> String:
	if _louco_pode(key):
		opts = opts.duplicate()
		opts.insert(maxi(0, opts.size() - 1), {"t": String(LOUCO_MENU[key][0]), "id": "__louco", "tag": "METE O LOUCO"})
	var id := await _menu(pid, text, opts)
	if id == "__louco":
		await _louco_faz(key)
		return ret
	return id

func _menu(pid: String, text: String, opts: Array) -> String:
	var c: int = await M.choose(pid, text, opts)
	return opts[c].get("id", str(c))

func _pagar(pid: String, valor: float, para := "", motivo := "") -> bool:
	## Paga se tiver; se não tiver, pendura (fiado no bar ou dívida com quem recebeu).
	if motivo != "aposta perdida" and para == "" and VT.tem(pid, "desconto"):   # vantagem de nível (aposta não tem desconto)
		valor = snappedf(valor * (1.0 - VT.soma(pid, "desconto")), 0.5)
	if GS.c(pid)["money"] >= valor:
		GS.add_money(-valor, pid, motivo)
		if para != "": GS.add_money(valor, para)
		return true
	if pid == "osvaldo":   # o dono do bar paga do caixa, nem que fique no vermelho
		GS.add_money(-valor, pid, motivo)
		if para != "": GS.add_money(valor, para)
		return true
	if para == "tonhao" and pid == "adilson":
		_inc("adilson_deve_tonhao", int(valor))
		GS.toast.emit("Sem grana: o Adilson ficou devendo %s pro Tonhão" % GS.brl(valor), "loss")
		return false
	var nome: String = DEVEDORES.get(pid, GS.NAMES[pid])
	GS.fiado[nome] = GS.fiado.get(nome, 0.0) + valor
	GS.toast.emit("Sem grana: pendurou %s no bar" % GS.brl(valor), "loss")
	return false

# ================================================================== CICLO
func ativo() -> bool: return GS.step == "semana"

func resume() -> void:
	if GS.step == "fim_semana":
		if not CARA.zerou(): CARA.terminou()      # zerou antes desta versão: o título também vale
		await M.go_map("bar", "porta", false)
		M.fader.color.a = 0
		M.menus.open_ending(_linhas_final(), "FIM DA SEMANA")
		return
	var t: int = _f("turno")
	await M.go_map(["rua", "oficina", "bar"][t], ["inicio", "porta", "porta"][t], false)
	M.fader.color.a = 0
	M.refresh_objective()
	M.state = "busy"
	await Jornal.recap(M)   # ficou uns dias sem jogar? lembra onde parou
	M.state = "play"
	if int(_f("acoes")) <= 0:
		M.state = "busy"
		await _fim_turno()

func comecar() -> void:
	GS.step = "semana"
	if not GS.flags.has("amizade"): _sf("amizade", 55)
	_sf("dia", 2); _sf("turno", 0)
	_sf("lata_bar", 0.0)
	_sf("dr_pendente", false)
	await _comecar_turno()

func _sorteio_do_dia() -> void:
	var cl: Array = CLIENTES.duplicate(); cl.shuffle()
	_sf("cliente", cl[0]); _sf("cliente_feito", false)
	var ch: Array = ["naldo", "genivaldo", "nelsinho", "gumercindo"]; ch.shuffle()
	_sf("chato", ch[0]); _sf("chato_feito", false)
	_sf("futebol_feito", false); _sf("baile_feito", false); _sf("politica_feita", false); _sf("perdoou_hoje", false)
	var op: Array = [["Nelsinho Caô", 0.5], ["Naldo Serenata", 0.42], ["Genivaldo 51", 0.35]]
	_sf("sinuca_op", op[randi() % op.size()])
	if GS.f("dr_guinchado"):
		_sf("dr_pendente", false)
	elif GS.f("delrey_ok") and (randf() < 0.75 or _f("dia") == 2):
		_sf("dr_pendente", true)
		_sf("dr_defeito", DEFEITOS[randi() % DEFEITOS.size()])

func _comecar_turno() -> void:
	var t: int = _f("turno")
	var pid: String = ORDER[t]
	if t == 0:
		_sorteio_do_dia()
		var nd: int = _f("dia")
		M._banner("DIA %d DE 6" % (nd - 1), DIAS.get(nd, "").to_upper() + ("-FEIRA" if nd < 6 else ""))
		if nd == PR.ABRE_NO_DIA:
			GS.toast.emit("NOVO LUGAR NO MAPA: Casa das Primas!", "level")
		AB.anuncia()
	_sf("acoes", ACOES_POR_TURNO + int(VT.soma(pid, "acao")) + int(Itens.soma(pid, "acao")))
	if t == 0: MT.novo_dia()
	if t == 2: MT.noite()
	CT.na_rua()
	if t > 0:
		var levou := CT.jurandir_passa()
		if levou > 0 and t == 1: _sf("jura_aviso", levou)
	GS.minutes = [8 * 60, 13 * 60, 19 * 60][t]
	var map: String = ["rua", "oficina", "bar"][t]
	var spawn: String = ["inicio", "porta", "porta"][t]
	await M.switch_to(pid, map, spawn, _ponte(t))
	M.state = "busy"
	await _abertura(t)
	if t == 0: await MT.abre_quadro(self, M)
	GS.save_game()
	M.state = "play"
	M.refresh_objective()
	CARA.aviso()

## O narrador conta a virada pra tarde (t) e pra noite (n) de cada dia. Texto igual à gravação (vox/narrador/pt_*).
const PONTES := {"t2": "Terça à tarde. Enquanto o Adilson aprende o preço das coisas, o Tonhão ensaia a desculpa do dia. Ele tem três. Vai precisar de quatro.", "n2": "Cai a noite. Quem trabalhou bebe. Quem não trabalhou bebe fiado. O Seu Osvaldo levanta a porta do bar.", "t3": "Quarta à tarde. Na Oficina Deus Dará tem cinco carros esperando. O mais novo chegou em março. Não foi deste ano.", "n3": "Quarta à noite. O Beto passou na calçada e contou os passos da porta até o balcão. Ninguém mede o que não quer levar.", "t4": "Quinta à tarde. Sol na moleira, graxa no cotovelo. O Tonhão jura que hoje entrega um carro. Nem o carro acreditou.", "n4": "Quinta à noite. O sargento vem aí, o bar tá cheio, e todo mundo ali já deveu pensão, aluguel ou explicação.", "t5": "Sexta à tarde. Enterraram o devedor, mas o fiado ficou vivo. O Tonhão voltou pra oficina com terra na botina e sono.", "n5": "Sextou. O bairro inteiro tem sede e ninguém tem troco. O Seu Osvaldo apontou o lápis.", "t6": "Sábado à tarde. O Tonhão trabalha com um olho no motor e o outro na feijoada do bar. O motor percebeu.", "n6": "Sábado à noite. Amanhã o Beto vem buscar a chave do bar. Hoje ninguém fala nisso. Todo mundo dança olhando pra lata.", "t7": "Domingo à tarde. A lata tá com fome. O Tonhão abriu só meia porta da oficina, que é pra Deus não ver tudo.", "n7": "Domingo à noite. É agora. Uma lata, uma porta de ferro e um bairro inteiro fingindo que só veio tomar uma."}
func _ponte(t: int) -> String:
	var dia: String = DIAS.get(int(_f("dia")), "Dia")
	var ult: String = _f("ponte", "")
	match t:
		0:
			var l := "%s de manhã. Adilson acorda %s, com %s no bolso." % [dia, CA.onde_dorme(), GS.brl(GS.c("adilson")["money"])]
			if _f("dr_pendente"): l += " O Del Rey amanheceu %s." % _f("dr_defeito")
			return l
		_:
			return PONTES[("t" if t == 1 else "n") + str(clampi(int(_f("dia")), 2, 7))]

func _abertura(t: int) -> void:
	var d: int = _f("dia")
	if t == 0:
		await ARCO.abre(self, M, d)
	if t == 0 and d == 2: await Abre.terca(self, M)
	if t == 0: MO.aviso_bico()
	if d == 4 and t == 0: GS.toast.emit("Campeonato de truco aberto no bar: fale com o Seu Firmino", "info")
	if t == 2 and MO.evento_hoje() != "" and int(_f("evento_aviso", 0)) != d:
		_sf("evento_aviso", d)
		Sfx.say("bira", "ev_" + MO.evento_hoje())
		await M.narrate(String(MO.EVENTOS[MO.evento_hoje()][1]))
		GS.toast.emit("Fale com o Bira FM na rua pra entrar (inscrição R$ 5)", "info")
	if t == 1 and d == 4 and not _f("vassoura_feita", false):
		TR.abre("vassoura"); await TR.eco(M, "vassoura")
		await MO.vassoura(self, M); TR.fecha(true)
	if t == 2 and d == 3 and not _f("disjuntor_feito", false):
		TR.abre("apagao")
		await MO.disjuntor(self, M); TR.fecha(true)
	if t == 0 and d == 5 and not _f("velorio_feito", false):
		TR.abre("velorio"); await TR.eco(M, "velorio")
		await MO.velorio(self, M); TR.fecha(true)
	if t == 1 and d == 7 and _f("var_inscrito", false) and not _f("var_jogado", false):
		await MO.jogo(self, M)
	if t == 0 and d > 2: await BetoRondas.cena(M, d)   # o Beto ronda o bar, na tela (era um aviso escrito)
	if t == 0 and d == 2:
		await M.narrate("Adilson de manhã, Tonhão à tarde, Osvaldo à noite. 3 ações cada um. Conversar é de graça.")
	if t == 0 and DD.carne_pode(d): await DD.carne(self, M)
	if t == 0 and d == 7: await NL.bicicleta(self, M)
	if t == 0 and d == 7 and GS.f("aposta_delrey") and not GS.f("truco_venceu"):
		await M.narrate("Domingo. O Seu Firmino passa buzinando no Del Rey a caminho da missa, cumprindo a aposta do truco. A missa atrasou.")
	if t == 1 and DOM.pode_tarde(): await DOM.tarde(self, M)
	var teve_dom: bool = false
	if t == 2 and DOM.pode_noite(): teve_dom = true; await DOM.noite(self, M)
	if not teve_dom: await VO.cobra(self, M, t)   # a escolha de outro dia volta pra te cobrar
	if t == 2:
		var chato: String = str(_f("chato"))
		if GS.NAMES.has(chato): GS.toast.emit("Chato do dia no bar: %s" % GS.NAMES[chato], "info")
		if d == 5: GS.toast.emit("SEXTOU! Bar cheio: tudo dá mais grana e mais confusão", "level")
		if d == 4 and _f("pensao_feita") == 0:
			await _pensao()
		if d == 6 and int(_f("brutao_visto", 0)) == 0: await _fuga_brutao()      # quem não mandou dedicatória encontra ele no baile
		if d == 6 and not DP.salvo(): await _pagode_feijoada()
		if d == 5: await VO.lata_roubada(self, M)
		await _lata_osvaldo()
	_sf("ponte", "")

func _acao(ponte := "") -> void:
	if ponte != "": _sf("ponte", ponte)
	_inc("acoes", -1)
	GS.advance_time(55)
	if MT.confere(ponte):
		await M.bico_feito()
		await MT.premio(self, M)
	await M.mostra_niveis()
	if FAM.pode(self): await FAM.liga(self, M)   # a Nalva liga no meio da tarde
	if DOM.pode_manha(): await DOM.manha(self, M)   # o dominó do dia começa na manhã do Adilson
	GS.save_game()
	if int(_f("acoes")) <= 0:
		await _fim_turno()
	else:
		M.refresh_objective()

func _fim_turno() -> void:
	M.state = "busy"
	MT.fecha_turno(GS.current)
	var t: int = int(_f("turno")) + 1
	if t > 2:
		await _fim_dia()
		return
	_sf("turno", t)
	await _comecar_turno()

func _fim_dia() -> void:
	var d: int = _f("dia")
	if d >= 7:   # domingo não chega à meia-noite: às oito o Beto conta a lata
		await M.fade_out()
		await _final()
		return
	await ARCO.fecha(self, M, d)
	await NL.zap_rosi(MO, M)
	await MO.zap_tela(M)
	await Jornal.mostra(M, d)
	await Gancho.mostra(M, d)
	await M.fade_out()
	_sf("dia", d + 1); _sf("turno", 0)
	var manha := (_virada_vida() + " " + Itens.manha()).strip_edges()
	if manha != "":
		await M.narrate(manha)
	await _comecar_turno()

## Lugar da missão atual (para o "!" no mapa do bairro).
func objective_place() -> String:
	match GS.current:
		"adilson": return "oficina" if _f("dr_pendente") else "bar"
		"tonhao": return "oficina"
		"osvaldo": return "bar"
	return ""

func objective() -> String:
	var d: int = _f("dia")
	var t: int = _f("turno")
	var dica := ""
	match GS.current:
		"adilson":
			var cap := ARCO.meta_hud(d)
			if cap != "": dica = cap + " "
			dica += "Cobre o Del Rey na oficina, pendure no bar, aposte, fofoque." if _f("dr_pendente") else "Aposte, fofoque, dê uma volta de Del Rey."
			dica += " " + CA.linha_hud()
		"tonhao":
			dica = ("O cliente do dia e o Adilson estão na oficina. Enrolar ou consertar?" if _f("dr_pendente") else "O cliente do dia está na oficina. Enrolar ou consertar?")
		"osvaldo":
			dica = "Balcão, caderneta, o chato do dia (%s), futebol na TV e política." % GS.NAMES.get(str(_f("chato", "")), "ninguém")
	dica += (" BAR SALVO!" if DP.salvo() else " " + DP.barra() + " até domingo.")
	if _pauta() != "": dica += " Pauta do Expedito: fofoca do %s." % GS.NAMES.get(_pauta(), _pauta())
	var trl: String = TR.painel()
	return "%s, %s — %s. %s\n%s%s" % [DIAS.get(d, "Dia"), TURNO_NOME[t].to_lower(), _plural(int(_f("acoes")), "ação", "ações"), dica, status_vida(GS.current), ("\n" + trl) if trl != "" else ""]

# ================================================================== MUNDO
func layout(map: String) -> Array:
	var me := GS.current
	var t: int = _f("turno")
	var L := []
	if map == "rua":
		L.append({"pid": "bira", "pos": Vector2(1180, 376), "face": "s"})
		L.append({"pid": "gumercindo", "pos": Vector2(705, 662), "face": "e"})
		L.append({"pid": "fiado", "pos": Vector2(930, 604), "face": "s"})
		L.append({"pid": "expedito", "pos": Vector2(1660, 660), "face": "s"})
		L.append({"pid": "jurandir", "pos": CT.POS_JURANDIR, "face": "s"})
		L.append({"pid": "dico", "pos": VN.POS_DICO, "face": "s"})
		L.append({"pid": "lourival", "pos": MO.POS["lourival"], "face": "s"})
		L.append({"pid": "uelinton", "pos": MO.POS["uelinton"], "face": "s"})
		# bairro por horário (21/12): cada um no seu lugar conforme a hora do dia
		if int(_f("dia", 2)) >= 2 and t < 2: L.append({"pid": "dirceu", "pos": TZ.POS_DIRCEU, "face": "s"})   # de dia na calçada; de noite vai pro bar
		if t >= 1: L.append({"pid": "cicero", "pos": TZ.POS_CICERO, "face": "s"})   # espetinho é de tarde e de noite
		if t == 0: L.append({"pid": "tico", "pos": TZ.POS_TICO, "face": "w"})       # o Tico aparece num lugar diferente
		elif t == 1: L.append({"pid": "tico", "pos": TZ.POS_TICO_TARDE, "face": "e"})  # de noite ele some
		if t < 2: L.append({"pid": "padre", "pos": MO.POS["padre"], "face": "s"})
		if t == 0: L.append({"pid": "zuleide", "pos": MO.POS["zuleide"], "face": "s"})   # benzedeira só de manhã
		if t < 2: L.append({"pid": "prefeito", "pos": VN.POS_PREFEITO, "face": "s"})
		if t < 2:
			L.append({"pid": "firmino", "pos": Vector2(2300, 712), "face": "e"})
			L.append({"pid": "naldo", "pos": Vector2(2030, 650), "face": "w"})
			L.append({"pid": "nelsinho", "pos": Vector2(330, 576), "face": "e"})
			L.append({"pid": "genivaldo", "pos": Vector2(760, 374), "face": "s"})
	elif map == "bar":
		L.append({"pid": "osvaldo", "pos": S.R(96, 92), "face": "s"})
		L.append({"pid": "firmino", "pos": S.R(156, 188), "face": "e"})
		L.append({"pid": "zemaria", "pos": S.R(118, 150), "face": "s"})
		if t == 2 or me == "adilson":
			L.append({"pid": "naldo", "pos": S.R(214, 122), "face": "w"})
		if t == 2:
			if int(_f("dia", 2)) >= 2: L.append({"pid": "dirceu", "pos": S.R(232, 190), "face": "w"})   # de noite o Seu Dirceu reclama no bar
			L.append({"pid": "genivaldo", "pos": S.R(160, 128), "face": "s"})
			L.append({"pid": "nelsinho", "pos": S.R(132, 210), "face": "w"})
			L.append({"pid": "gumercindo", "pos": S.R(196, 160), "face": "s"})
			L.append({"pid": "tonhao", "pos": S.R(58, 94), "face": "s"})
	elif map == "oficina":
		L.append({"pid": "tonhao", "pos": S.R(186, 118), "face": "w"})
		L.append({"pid": "fiado", "pos": S.R(70, 204), "face": "e"})
		if me == "tonhao":
			if _f("dr_pendente") or int(_f("adilson_deve_tonhao", 0)) > 0: L.append({"pid": "adilson", "pos": S.R(150, 206), "face": "n"})
			if not _f("cliente_feito") and _f("cliente") is String: L.append({"pid": _f("cliente"), "pos": S.R(70, 150), "face": "e"})
	# sem duplicatas, sem o próprio jogador e só quem já chegou no bairro (abertura gradual)
	var out := []; var seen := {}
	for n in L:
		if n["pid"] == me or seen.has(n["pid"]) or not AB.aparece(n["pid"]): continue
		seen[n["pid"]] = true
		out.append(n)
	return out

func label_for(id: String) -> String:
	var me := GS.current
	match id:
		"balcao": return "Balcão" if me == "osvaldo" else ""
		"radio": return "Futebol na TV" if (me == "osvaldo" and int(_f("turno")) == 2) else "Rádio"
		"sinuca": return "Sinuca (aposta)"
		"delrey":
			if M.map_id == "rua" and me == "adilson" and GS.f("delrey_ok") and not GS.f("dr_guinchado"): return "Del Rey"
			return ""
		"zemaria": return "Zé Maria (cilada!)"
		"primas": return "Casa das Primas"
		"obra": return "Obra do Vardeci"
		"casa": return "Casa do Adilson (obra)"
		"expedito": return "Expedito (Plantão)"
		"jurandir": return "Jurandir Latinha"
		"dico", "mercearia": return "Vendinha do Zizico"
		"prefeito": return "Prefeito Zé Promessa"
		"padre": return "Padre Quirino (quermesse)"
		"zuleide": return "Dona Zuleide (benzedeira)"
		"lourival": return "Seu Lourival (Unidos do Fiado)"
		"uelinton": return "Uélinton (entregas)"
		"dirceu": return "Seu Dirceu (ex-sogro do Adilson)"
		"cicero": return "Cícero (espetinho diferenciado)"
		"tico": return "Tico Desapego (achados)"
		"rubao": return "Rubão do Passinho (dançando)"
		"ferrovelho": return "Ferro-velho" if me == "adilson" else ""
	if id.begins_with("lata_"): return "Catar latinha"
	return "?"   # usa o rótulo padrão da história

# ================================================================== INTERAÇÕES
## Retorna true se a semana tratou a interação.
func interact(id: String) -> bool:
	if MO.ovo_pode(self, M, id):     # o carro do ovo interrompe a conversa séria
		await MO.carro_do_ovo(self, M, id)
		return true
	Sfx.theme(id)                    # música da terra do personagem durante a conversa
	var r := await _interact(id)
	Sfx.theme("")
	return r

func _interact(id: String) -> bool:
	var me := GS.current
	if id.begins_with("lata_"):
		await _catar(int(id.substr(5))); return true
	match id:
		"sinuca": await _sinuca(); return true
		"balcao":
			if me == "osvaldo": await _balcao(); return true
		"radio":
			if me == "osvaldo" and int(_f("turno")) == 2: await _futebol(); return true
		"delrey":
			if M.map_id == "rua" and me == "adilson": await _delrey_rua(); return true
		"tonhao":
			if me == "adilson" and M.map_id == "oficina": await _adilson_cobra_delrey(); return true
			if me == "osvaldo": await _npc_bar(id); return true
		"adilson":
			if me == "tonhao": await _tonhao_enrola_adilson(); return true
		"osvaldo":
			await _falar_osvaldo(); return true
		"bira": await _bira(); return true
		"pastel": await _pastel(); return true
		"cotinha": await _cotinha(); return true
		"zemaria": await _zemaria(); return true
		"primas": await _primas(); return true
		"obra", "casa": await _obra(); return true
		"expedito": await _expedito(); return true
		"jurandir": await _jurandir(); return true
		"dico", "mercearia":
			if not AB.aparece("dico"):
				await M.narrate(AB.PLACA["dico"]); return true
			await _vendinha(); return true
		"prefeito": await _prefeito(); return true
		"padre":
			if await _trancada("padre", "O Padre Quirino"): return true
			TR.abre("padre"); await TR.eco(M, "padre"); await MO.padre(self, M); TR.fecha(); return true
		"zuleide":
			if await _trancada("zuleide", "A Dona Zuleide"): return true
			TR.abre("zuleide"); await TR.eco(M, "zuleide"); await MO.zuleide(self, M); TR.fecha(); return true
		"lourival": await MO.lourival(self, M); return true
		"uelinton": TR.abre("uelinton"); await MO.uelinton(self, M); TR.fecha(); return true
		"ferrovelho": await _ferrovelho(); return true
		"dirceu": await TZ.dirceu(self, M); return true
		"cicero": await TZ.cicero(self, M); return true
		"tico": await TZ.tico(self, M); return true
		"rubao": await RB.rubao(self, M); return true
		"fiado":
			await CARA.fala(self, M)
			return true
	if id in ["firmino", "gumercindo", "genivaldo", "naldo", "nelsinho", "beto"]:
		if me == "tonhao" and id == _f("cliente") and M.map_id == "oficina" and not _f("cliente_feito"):
			await _cliente_oficina(id); return true
		await _npc_bar(id)
		return true
	return false

# ------------------------------------------------------------------ CONVERSA GENÉRICA (fofoca, apostas, cobrança, chato, política)
func _npc_bar(pid: String) -> void:
	var me := GS.current
	var opts := []
	if me == "osvaldo" and pid == _f("chato") and not _f("chato_feito") and M.map_id == "bar":
		opts.append({"t": "Resolver o chato do dia", "id": "chato"})
	if me == "osvaldo" and DEVEDORES.has(pid) and GS.fiado.get(DEVEDORES[pid], 0.0) > 0.0:
		opts.append({"t": "Cobrar o fiado (%s)" % GS.brl(GS.fiado[DEVEDORES[pid]]), "id": "cobrar"})
	if me == "osvaldo" and pid == "gumercindo" and M.map_id == "bar" and not _f("politica_feita"):
		opts.append({"t": "Apartar a discussão sobre o Prefeito Zé Promessa", "id": "politica"})
	if pid == "firmino":
		if MO.firmino_pode():
			var ftr: bool = MO.firmino_passo() == 0 and not TR.livre("dentadura")
			opts.append({"t": String(MO.FIRMINO_MISSAO[MO.firmino_passo()]) + (TR.trava("dentadura") if ftr else ""), "id": "firmino_m", "tag": "MISSÃO", "disabled": ftr})
		opts.append({"t": "Truco valendo grana", "id": "truco"})
		if M.map_id == "bar" and int(_f("dia")) >= 3 and not DD._hoje("chorar_dia"): opts.append({"t": "Chorar a carta: três mãos sem deixar ninguém ver", "id": "chorar"})
		if MO.camp_truco_pode(): opts.append({"t": "Entrar no campeonato de truco do bar (inscrição R$ 10)" + TR.trava("camp_truco"), "id": "camp_truco", "tag": "CAMPEONATO", "disabled": not TR.livre("camp_truco")})
	if pid == "nelsinho" and me != "osvaldo":
		opts.append({"t": "Ver o 'rolo' do dia do Nelsinho", "id": "rolo"})
	if pid == "beto" and RL.bancada_pode(me):
		opts.append({"t": "Montar celular na bancada do Beto (paga por aparelho)", "id": "bancada", "tag": "BICO"})
	if pid == "gumercindo" and M.map_id == "rua":
		opts.append({"t": "Pedir um conselho de gaúcho", "id": "conselho"})
		if MO.vaneirao_pode(): opts.append({"t": "Ir no vaneirão das tias (entrada R$ 5)" + TR.trava("vaneirao"), "id": "vaneirao", "tag": "BAILE", "disabled": not TR.livre("vaneirao")})
	if _fofocas_novas(me, pid).size() > 0:
		opts.append({"t": "Puxar uma fofoca", "id": "ouvir"})
	if pid == "genivaldo" and M.map_id == "bar":
		opts.append({"t": "Botar uma sofrência pro Genivaldo chorar", "id": "sofrencia"})
	if pid == "naldo" and M.map_id == "bar" and DD.bandeja_pode(me): opts.append({"t": "Levar seis chopes até a mesa do samba", "id": "bandeja", "tag": "BICO"})
	if pid == "naldo" and M.map_id == "bar" and int(_f("turno")) == 2 and not _f("baile_feito"):
		opts.append({"t": "Ingresso do baile flashback (R$ 10) e abrir a pista", "id": "baile", "tag": "METE O LOUCO"})
	if MO.LOUCO_BAR.has(pid) and int(_f("louco_" + pid, 0)) != int(_f("dia")) and (pid != "nelsinho" or GS.fiado.get("Nelsinho Caô", 0.0) > 0.0):
		opts.append({"t": String(MO.LOUCO_BAR[pid][0]), "id": "louco", "tag": "METE O LOUCO"})
	var pst: Dictionary = NL.pista_opcao(pid, M.map_id)
	if not pst.is_empty(): opts.insert(0, pst)
	opts.append({"t": "Só passar e cumprimentar", "id": "nada"})
	var vk: String = {"firmino": "senta", "gumercindo": "tche", "genivaldo": "sentimental", "naldo": "arranhado", "nelsinho": "rolo", "beto": "qualquer"}.get(pid, "")
	var oi := _saudacao(pid)
	var saud: String = oi[0]
	if int(oi[1]) != 0: vk = Sfx.vox_do_texto(pid, Variado.OI.get(pid, ["", ""])[int(oi[1])]) if Variado.OI.has(pid) else ""   # voz = o que está escrito
	if pid == "beto" and randi() % 2 == 0:   # bordão do Beto (22/12): "bem legal, fii"
		vk = "bemlegal3"; saud = "Bem legal, fii. Faz uma proposta aí."
	if vk != "": Sfx.say(pid, vk)
	var id := await _menu(pid, saud, opts)
	if id == "pista_beto":
		await NL.pista(self, M, pid)
		return
	if id == "louco":
		await MO.louco_bar(self, M, pid)
		return
	if id == "firmino_m":
		var prim: bool = MO.firmino_passo() == 0
		if prim: TR.abre("dentadura"); await TR.eco(M, "dentadura")
		await MO.firmino(self, M)
		if prim: TR.fecha(true)
		return
	if id == "camp_truco":
		TR.abre("camp_truco"); await TR.eco(M, "camp_truco")
		await MO.camp_truco(self, M); TR.fecha(true)
		return
	if id == "vaneirao":
		TR.abre("vaneirao"); await TR.eco(M, "vaneirao")
		await MO.vaneirao(self, M); TR.fecha(true)
		return
	match id:
		"chato": await _chato(pid)
		"cobrar": await _cobrar(pid)
		"politica": await _politica()
		"truco": await _truco()
		"rolo": await _rolo()
		"bancada": await RL.bancada(self, M)
		"chorar": await DD.chorar(self, M)
		"bandeja": await DD.bandeja(self, M)
		"conselho": await _conselho()
		"ouvir": await _ouvir(pid)
		"baile": await _baile()
		"sofrencia":
			Sfx.music("sofrencia")
			Sfx.say("genivaldo", "sentimental")
			var asp2: String = {"adilson": "paquera", "tonhao": "marra", "osvaldo": "resenha"}[GS.current]
			await M.desfecho("Sofrência no talo", "Sanfona chorando. O Genivaldo ligou pra ex, a ex ligou pro Osvaldo pedindo pra abaixar o som.", {asp2: 10, "moral": 5})
			await _acao("botou sofrência no bar")
		_: pass

func _saudacao(pid: String) -> Array:
	var o := Variado.oi(pid)
	var ap := MO.apelido(GS.current)
	if ap != "" and randf() < 0.45: o[0] = "Ó quem chegou: o %s! ...%s" % [ap, o[0]]
	return o

# ------------------------------------------------------------------ FOFOCA
func _fofocas_novas(me: String, fonte := "") -> Array:
	var out := []
	for x in FOFOCAS:
		if not known().has(x["id"]) and x["alvo"] != me and (fonte == "" or x["alvo"] != fonte): out.append(x)
	return out

## A verdade de cada fofoca é SORTEADA por semana (27/12, ideia do Juan): quem joga de novo não decora qual é mentira.
## Save antigo: fofoca que já estava guardada continua com a verdade de antes.
func _verdade(id: String) -> bool:
	var d: Dictionary = GS.f("fof_v", {})
	if not d.has(id):
		var x := _fofoca(id)
		d = d.duplicate(); d[id] = bool(x["v"]) if known().has(id) else randf() < (0.8 if int(x.get("r", 0)) == 2 else 0.65)
		GS.setf("fof_v", d)
	return bool(d[id])

## Quem conta entrega um sinal (quase sempre certo, nunca garantido): dá pra desconfiar antes de espalhar.
const SINAL := {
	"v": ["Contou olhando no olho, sem piscar, e ainda disse o dia e a hora.", "Falou baixinho e mostrou a foto. Tremida, mas mostrou.", "Contou com detalhe até da cor da cueca. Ninguém inventa uma cueca daquela."],
	"m": ["Disse que ouviu do primo do cunhado de um vizinho.", "Jurou pela alma da sogra. A sogra tá viva e mora na esquina.", "Contou coçando a orelha e mudou o final duas vezes."],
	"bv": "O bilhete tem data, assinatura e mancha de café. Parece coisa séria.", "bm": "O bilhete não tem nome. E a letra é igualzinha à do Nelsinho."}
func _sinal(id: String, fonte: String) -> void:
	var v := _verdade(id)
	if randf() < 0.15: v = not v
	if fonte == "": await M.narrate(SINAL["bv" if v else "bm"])
	else: await M.narrate(SINAL["v" if v else "m"][randi() % 3])

func _ouvir(fonte: String, r := 0, gasta_acao := true) -> void:
	var todas := _fofocas_novas(GS.current, fonte)
	var novas := todas.filter(func(x): return int(x.get("r", 0)) == r)
	if novas.is_empty() and r == 0: novas = todas.filter(func(x): return int(x.get("r", 0)) <= 1)
	if novas.is_empty():
		await M.say(fonte if fonte != "" else GS.current, "Fofoca desse naipe acabou. O bairro tá chato.")
		return
	var x: Dictionary = novas[randi() % novas.size()]
	var rr: int = int(x.get("r", 0))
	if fonte == "nelsinho": Sfx.say("nelsinho", "cochicho")
	if fonte != "": await M.say(fonte, "Chega mais, que é segredo... " + x["t"])
	else: await M.narrate("Um bilhete amassado no meio do lixo: \"" + x["t"] + "\"")
	Sfx.play("ooh", -4)
	await _sinal(x["id"], fonte)
	var k: Array = known().duplicate(); k.append(x["id"]); GS.setf("fofocas", k)
	_fofoca_add(5 * CT.RARO_MULT[rr])
	if rr > 0: M._banner("FOFOCA %s!" % CT.RARO[rr], "Vale %dx na Bira FM e no Plantão" % CT.RARO_MULT[rr])
	GS.toast.emit("Fofoca %s guardada! Use pra cobrar, negociar ou espalhar." % CT.RARO[rr].to_lower(), "xp")
	var asp: String = "resenha" if GS.current == "osvaldo" else "labia"
	var tit: String = ["Ouvido de Tupperware", "Ouvido de bomba", "Ouvido de ouro"][rr]
	var txt: String = ["Você agora sabe uma coisa que não devia saber. Guarda, usa na hora certa ou espalha.",
		"Essa é das grandes. Se cair na Bira FM, alguém muda de calçada por um mês.",
		"Fofoca lendária. Dessas que o bairro vai contar pros netos. Vale ouro no Plantão do Expedito."][rr]
	await M.desfecho(tit, txt, {asp: 5 * CT.RARO_MULT[rr]})
	if gasta_acao: await _acao("ficou sabendo de uma fofoca quente")

## Prêmio da janela: quem ouviu uma conversa inteira ganha uma fofoca GARANTIDA (a verdade não é sorteada).
func _fofoca_quente() -> void:
	var L := _fofocas_novas(GS.current, "cotinha").filter(func(x): return int(x.get("r", 0)) <= 1)
	if L.is_empty(): return
	var x: Dictionary = L[randi() % L.size()]
	var d: Dictionary = GS.f("fof_v", {}).duplicate(); d[x["id"]] = true; GS.setf("fof_v", d)
	await M.say("cotinha", "Essa aqui é quente e é verdade, que eu ouvi com esses dois ouvidos.")
	await M.say("cotinha", x["t"])
	var kk: Array = known().duplicate(); kk.append(x["id"]); GS.setf("fofocas", kk)
	_fofoca_add(5 * CT.RARO_MULT[int(x.get("r", 0))])
	Sfx.play("ooh", -4)
	GS.toast.emit("Fofoca VERDADEIRA guardada! Pode espalhar na rádio sem medo.", "xp")

func _espalhar() -> void:
	var esp: Array = GS.f("fofocas_espalhadas", [])
	var opts := []
	for id in known():
		if not esp.has(id) and _fofoca(id)["alvo"] != GS.current:
			var x := _fofoca(id)
			opts.append({"t": x["t"].substr(0, 64) + ("..." if x["t"].length() > 64 else ""), "id": id, "tag": _tag_raro(id)})
	if opts.is_empty():
		await M.say("bira", "Fofoca velha não dá audiência! Traz coisa nova!")
		return
	opts = opts.slice(0, 3)
	opts.append({"t": "Melhor não. Deixa quieto.", "id": "nada"})
	var id := await _menu_l("bira_bomba", "bira", "Manda! Tô AO VIVO! Qual é a bomba?", opts)
	if id == "nada": return
	var x := _fofoca(id)
	esp.append(id); GS.setf("fofocas_espalhadas", esp)
	_inc("st_fofocas")
	await M.say("bira", "ATENÇÃO, BAIRRO! URGENTE! " + x["t"], "urgente")
	if _verdade(id):
		Sfx.play("ooh", -2)
		_fofoca_add(randi_range(20, 30) * CT.RARO_MULT[raridade(id)])
		var dd := {"moral": 5}
		dd["resenha" if GS.current == "osvaldo" else ("labia" if GS.current == "tonhao" else "malandragem")] = 15
		if x["alvo"] == "tonhao" and GS.current == "adilson": _amz(-8)
		if x["alvo"] == "adilson" and GS.current == "tonhao": _amz(-8)
		await M.desfecho("Furo de reportagem", String(["A fofoca correu o bairro antes do pão de queijo esfriar. %s já sabe que foi você. Mas a audiência... a audiência foi linda.",
			"Em dez minutos a rua inteira tava na janela. %s fechou a cortina. O varal ficou vendo.",
			"A padaria parou pra ouvir. O padeiro queimou o pão. %s mandou a conta do pão pra você."][Variado.sorteia("bira_furo", 3)]) % (GS.NAMES[x["alvo"]] if x["alvo"] != "" else "O Prefeito"), dd)
	else:
		Sfx.play("tombo", -2)
		_fofoca_add(8)
		_inc("st_mentiras")
		var dd2 := {"moral": -15}
		dd2["resenha" if GS.current == "osvaldo" else ("labia" if GS.current == "tonhao" else "malandragem")] = 5
		await M.desfecho("Desmentido ao vivo", String(["Era mentira! %s ligou na rádio, desmentiu tudo e ainda mandou um abraço pra sua mãe. O bairro riu. De você.",
			"Era mentira! %s apareceu no estúdio com três testemunhas e um comprovante de residência. Você saiu pela janela do banheiro.",
			"Era mentira! %s pediu direito de resposta e cantou. Cantou mal. Por sua culpa, o bairro ouviu até o fim."][Variado.sorteia("bira_mico", 3)]) % (GS.NAMES[x["alvo"]] if x["alvo"] != "" else "O Prefeito"), dd2)
	await _acao("espalhou fofoca na Bira FM")

func _bira() -> void:
	var me := GS.current
	var opts := [{"t": "Espalhar uma fofoca na Bira FM", "id": "espalhar"}]
	if me == "adilson": opts.append({"t": "Mandar uma dedicatória pra Sandra Furacão", "id": "dedica"})
	if _fofocas_novas(me).size() > 0: opts.append({"t": "Perguntar as notícias do bairro", "id": "ouvir"})
	var ev: String = MO.evento_hoje()
	if ev != "" and int(_f("turno")) == 2 and int(_f("evento_dia", 0)) != int(_f("dia")):
		opts.push_front({"t": "Entrar valendo o dobro: inscrição R$ 10, prêmio dobrado", "id": "evento2", "tag": "METE O LOUCO"})
		opts.push_front({"t": "%s (inscrição R$ 5)" % String(MO.EVENTOS[ev][0]), "id": "evento", "tag": "BICO"})
	opts.append({"t": "Ouvir os recados da comunidade", "id": "recados"})
	opts.append({"t": "Só dar um alô", "id": "nada"})
	var id := await _menu_l("bira_menu", "bira", "Tá no ar! Bira FM, a rádio do bairro! Fala, ouvinte!", opts)
	if id == "evento" or id == "evento2":
		if ev == "campeonato":
			if await _trancada("campeonato", "O Bira FM"): return
			TR.abre("campeonato"); await TR.eco(M, "campeonato")
		await MO.evento_bira(self, M, ev, id == "evento2")
		if ev == "campeonato": TR.fecha(true)
		return
	match id:
		"recados":
			var rc := ["Atenção, bairro: domingo tem almoço beneficente em prol da dentadura nova do Seu Firmino. Dez conto o prato. Quem não for, que não sorria pra ele.",
				"A Dona Cotinha pede oração pela vizinha da frente. Ela não falou o motivo, mas falou o endereço, o nome e o que a vizinha comprou ontem.",
				"Rodeio no sábado, ingresso a partir de vinte conto! Quem levar o próprio touro não paga.",
				"Um alô pra galera do sofá! Pra galera da laje! E pro Seu Dirceu, que me ligou só pra dizer que no tempo dele rádio não falava tanto.",
				"Achados e perdidos: sumiu um aspirador, um som de carro e um cachorro de raça. Quem souber, não fala pro Tico."]
			await M.say("bira", rc[randi() % rc.size()])
		"espalhar": await _espalhar()
		"ouvir": await _ouvir("bira")
		"dedica":
			var ok := await _check("adilson", "paquera", 0.25, 0.1, "Paquera")
			if ok:
				Sfx.play("risada", -4)
				await M.desfecho("A Sandra ligou na rádio", "Ao vivo: 'Adilson, eu ouvi. Passa aqui às oito.' O bairro inteiro gritou. O Del Rey buzinou sozinho de emoção.", {"paquera": 25, "coragem": 10})
				_inc("st_paqueras")
				await _fuga_brutao()
			else:
				Sfx.play("fracasso", -2)
				await M.desfecho("Toco ao vivo", "A Sandra ligou: 'Quem é Adilson?'. O Bira tocou um brega de corno por três minutos em sua homenagem.", {"paquera": 5, "moral": -5})
			await _acao("mandou dedicatória na rádio")
		_: pass

## Zé Maria: a cilada de duplo sentido do turno (ver zemaria.gd).
const ZM := preload("res://scripts/semana/zemaria.gd")
func _zemaria() -> void:
	var me := GS.current
	var chave := "%d_%d" % [int(_f("dia", 1)), int(_f("turno"))]
	if _f("ze_turno", "") == chave:
		var t := ["Mais tarde eu te pego, meu fíi... mais tarde.", "Tô só observando... o Zé Maria nunca dorme.", "Hoje tu escapou. Amanhã tem mais."]
		await M.say("zemaria", t[randi() % t.size()])
		return
	_sf("ze_turno", chave)
	# o Zé lembra de quem caiu num dia anterior
	var caiu_dia: int = int(_f("ze_caiu_" + me, 0))
	if caiu_dia > 0 and caiu_dia == int(_f("dia", 2)) - 1 and not _f("ze_zoou_" + me, false):
		_sf("ze_zoou_" + me, true)
		Sfx.say("zemaria", "zoa")
		await M.say("zemaria", "Ô, olha quem voltou! O que caiu ontem! Hoje tu tá mais esperto, é, meu fíi?")
		Sfx.plateia_depois()
	var vistas: Array = _f("ze_vistas", [])
	var pool := []
	for c in ZM.CILADAS:
		if not (c["id"] in vistas): pool.append(c)
	if pool.is_empty(): pool = ZM.CILADAS.duplicate()
	var c: Dictionary = pool[randi() % pool.size()]
	if M.demo_cilada != "":
		for cz in ZM.CILADAS:
			if cz["id"] == M.demo_cilada: c = cz
	var opts := [{"t": c["cair"], "id": "cair"}, {"t": c["empate"], "id": "empate"},
		{"t": c["sacar"], "id": "sacar"}, {"t": c["quebrar"], "id": "quebrar"}]
	opts.shuffle()
	Sfx.say("zemaria", c["id"] + "_s")
	var r := await _menu("zemaria", c["s"], opts)
	if r == "quebrar": Sfx.plateia_depois(0.4)   # o bar ri da volta que você deu no Zé
	await M.say(me, c[r])
	var asp := ZM.asp_de(me)
	match r:
		"cair":
			Sfx.say("zemaria", c["id"] + "_p")
			Sfx.plateia_depois()
			await M.say("zemaria", c["p"])
			if not (c["id"] in vistas):
				vistas.append(c["id"]); _sf("ze_vistas", vistas)
			_inc("st_ze_caiu")
			_sf("ze_caiu_" + me, int(_f("dia", 2)))
			await M.desfecho("Caiu na do Zé Maria!", ZM.BAR_CAIU[randi() % ZM.BAR_CAIU.size()], {"moral": -8, asp: -3})
		"empate":
			Sfx.say("zemaria", "r_empate")
			await M.say("zemaria", ZM.ZE_EMPATE)
			await M.desfecho("Empate técnico", "Ninguém riu, ninguém chorou. O Zé Maria guardou a piada pra próxima.", {"moral": 1})
		"sacar":
			Sfx.say("zemaria", "r_sacar")
			await M.say("zemaria", ZM.ZE_ESCAPOU)
			await M.desfecho("Sacou a cilada", "Você viu a malícia de longe e saiu de lado. O bar respeitou.", {asp: 6, "moral": 3})
		"quebrar":
			Sfx.say("zemaria", "r_quebrar")
			await M.say("zemaria", ZM.ZE_QUEBROU)
			_inc("st_ze_quebrou")
			await M.desfecho("Quebrou o Zé Maria!", ZM.BAR_QUEBROU[randi() % ZM.BAR_QUEBROU.size()], {asp: 15, "moral": 8})
	if r in ["cair", "quebrar"] and not M.auto:
		var z := await _menu(me, "Essa merece ir pro grupo...", [
			{"t": "Manda no zap!", "id": "zap", "tag": "ZAP"}, {"t": "Deixa quieto", "id": "nao"}])
		if z == "zap": await M.menus.manda_zap(c, me, r)
	await _acao("encarou o Zé Maria")

## Expedito, o repórter do bairro (ver expedito.gd).
const EX := preload("res://scripts/semana/expedito.gd")
func _pauta() -> String: return str(_f("ex_pauta", ""))
func _nova_pauta() -> void:
	var alvos := []
	for x in FOFOCAS:
		if x["alvo"] != "" and x["alvo"] != GS.current and not (x["id"] in known()) and not (x["alvo"] in alvos): alvos.append(x["alvo"])
	_sf("ex_pauta", alvos[randi() % alvos.size()] if not alvos.is_empty() else "")

func _expedito() -> void:
	var me := GS.current
	Sfx.say("expedito", "oi_" + me)
	await M.say("expedito", EX.OI.get(me, EX.OI["adilson"]))
	var bi := randi() % EX.BORDAO.size()
	Sfx.say("expedito", "bordao%d" % (bi + 1))
	await M.say("expedito", EX.BORDAO[bi])
	var vend: Array = _f("ex_vendidas", [])
	var tem_venda := false
	for id in known():
		if not (id in vend) and _fofoca(id)["alvo"] != me: tem_venda = true
	var opts := []
	if tem_venda: opts.append({"t": "Vender uma fofoca pro Plantão (cachê %s)" % GS.brl(EX.CACHE), "id": "vender"})
	if _f("viu_fusca") and not _f("ex_fusca"):
		opts.append({"t": "Contar de quem é o Fusca parado na Casa das Primas", "id": "fusca", "tag": "FURO"})
	if _pauta() == "": opts.append({"t": "Pegar a pauta do dia", "id": "pauta"})
	else: opts.append({"t": "Perguntar a pauta do dia (%s)" % GS.NAMES.get(_pauta(), _pauta()), "id": "pauta"})
	opts.append({"t": "Só passar e acenar pra câmera", "id": "nada"})
	Sfx.say("expedito", "menu")
	var id := await _menu_l("exp_menu", "expedito", "E aí? Tem novidade pro Plantão ou veio só aparecer na televisão?", opts)
	match id:
		"pauta":
			if _pauta() == "": _nova_pauta()
			if _pauta() == "":
				Sfx.say("expedito", "parado")
				await M.say("expedito", "Rapaz, o bairro tá tão parado que hoje eu vou entrevistar o Fiado.")
				return
			Sfx.say("expedito", "pauta")
			await M.say("expedito", "A pauta de hoje é o %s! Descobre o que tá acontecendo com ele e me traz. Furo da pauta eu pago o dobro: %s!" % [GS.NAMES.get(_pauta(), _pauta()), GS.brl(EX.CACHE_PAUTA)])
		"vender":
			var o2 := []
			for fid in known():
				if not (fid in vend) and _fofoca(fid)["alvo"] != me:
					var fx := _fofoca(fid)
					o2.append({"t": _curta(fx["t"], 60), "id": fid, "tag": "PAUTA" if fx["alvo"] == _pauta() else _tag_raro(fid)})
			o2 = o2.slice(0, 3)
			o2.append({"t": "Deixa pra lá.", "id": "nada"})
			Sfx.say("expedito", "manda")
			var fid2 := await _menu_l("exp_bomba", "expedito", "Manda! Tô gravando! Qual é a bomba?", o2)
			if fid2 == "nada": return
			var x := _fofoca(fid2)
			vend.append(fid2); _sf("ex_vendidas", vend)
			Sfx.say("expedito", "atencao")
			await M.say("expedito", "ATENÇÃO, BAIRRO! " + x["t"] + " ...É verdade?")
			var nome: String = GS.NAMES.get(x["alvo"], "O Prefeito") if x["alvo"] != "" else "O Prefeito"
			if _verdade(fid2):
				var na_pauta: bool = x["alvo"] == _pauta()
				var valor: float = (EX.CACHE_PAUTA if na_pauta else EX.CACHE) * CT.RARO_MULT[raridade(fid2)]
				GS.add_money(valor, me, "cachê do Plantão do Expedito")
				Sfx.play("moedas", -4)
				_fofoca_add((15 if not na_pauta else 25) * CT.RARO_MULT[raridade(fid2)])
				_inc("st_fofocas")
				if na_pauta: _sf("ex_pauta", "")
				var pi := randi() % EX.PAGA.size()
				Sfx.say("expedito", "paga%d" % (pi + 1))
				await M.say("expedito", EX.PAGA[pi])
				var dd := {"moral": 2}
				dd["resenha" if me == "osvaldo" else ("labia" if me == "tonhao" else "malandragem")] = 12 if na_pauta else 8
				await M.desfecho("Furo da pauta!" if na_pauta else "Fofoca vendida", "%s entrou no Plantão do Expedito. Cachê de %s no bolso e o bairro inteiro sabendo antes da novela." % [nome, GS.brl(valor)], dd)
			else:
				Sfx.play("tombo", -2)
				_inc("st_mentiras")
				Sfx.say("expedito", "desmente")
				await M.say("expedito", EX.DESMENTE % nome)
				await M.desfecho("Desmentido ao vivo", "Era mentira. O Expedito passou a reprise do desmentido três vezes, em câmera lenta, com música de suspense.", {"moral": -10})
			await _acao("vendeu fofoca pro Expedito")
		"fusca":
			_sf("ex_fusca", true)
			await M.say(me, "Aquele Fusca na porta da Casa das Primas? É do Zé Maria. Toda noite.")
			Sfx.say("expedito", "fusca")
			await M.say("expedito", "PARA TUDO! O Zé Maria?! O homem que zoa o bairro inteiro?! Atenção, bairro... o feitiço virou contra o feiticeiro! Toma, cachê de furo!")
			GS.add_money(EX.CACHE_FUSCA, me, "furo do Fusca")
			Sfx.play("moedas", -4)
			_fofoca_add(30)
			await M.desfecho("O furo do Fusca", "O Expedito fez plantão na porta da Casa das Primas a noite inteira. O Zé Maria saiu de capacete, pra ninguém reconhecer. Todo mundo reconheceu.", {"moral": 4, ("resenha" if me == "osvaldo" else ("labia" if me == "tonhao" else "malandragem")): 15})
			await _acao("deu o furo do Fusca pro Expedito")
		_: pass


## ------------------------------------------------------------------ SALVE O BAR (ver despejo.gd)
func _lata_add(me: String, v: float) -> void:
	GS.add_money(-v, me, "lata do bar")
	_sf("lata_bar", DP.lata() + v)
	Sfx.play("moedas", -3)
	GS.toast.emit(DP.barra() if not DP.salvo() else "A LATA ENCHEU! O bar tá salvo!", "xp")

## Adilson ou Tonhão bota dinheiro na lata (não gasta ação: dinheiro é a escolha).
func _lata_deposito(me: String) -> void:
	var din: float = GS.c(me)["money"]
	if din < 5.0:
		await M.say("osvaldo", "Com esse bolso aí tu ajuda mais rezando. Vai fazer um bico e volta.", "v19_01")
		return
	var opts := []
	for v in [10.0, 20.0, 50.0]:
		if din >= v: opts.append({"t": "Botar %s" % GS.brl(v), "id": str(v)})
	opts.append({"t": "Botar tudo que tem (%s)" % GS.brl(din), "id": str(din), "tag": "CORAÇÃO DE OURO"})
	opts.append({"t": "Deixa pra depois", "id": "nao"})
	var r := await _menu_l("lata", "osvaldo", "%s. Falta %s pro Beto não botar capinha aqui." % [DP.barra(), GS.brl(DP.falta())], opts, "nao")
	if r == "nao": return
	var v := minf(float(r), din)
	await M.say(me, DP.DEPOSITO[me][randi() % DP.DEPOSITO[me].size()])
	_lata_add(me, v)
	var asp := "moral"
	if v >= din and din >= 20.0:
		await M.desfecho("Coração de ouro", "Você esvaziou o bolso na lata. O Osvaldo fingiu que tinha cisco no olho. O Genivaldo puxou um aplauso. Errou o tempo, aplaudiu sozinho.", {asp: 6})
	elif v >= 20.0:
		await M.desfecho("Pelo bar!", "A lata fez um barulho bonito. O Fiado abanou o rabo. O bairro viu e comentou.", {asp: 3})

## Sábado à noite: "Pagode com Feijoada pra Salvar o Bar". O que entrar no balcão vai direto pra lata.
## Missão de trilha ainda trancada: o personagem te despacha e diz o que falta.
func _trancada(id: String, quem: String) -> bool:
	if TR.feito(id) or TR.livre(id): return false
	await M.narrate("%s te olha de cima a baixo: 'Agora não. Primeiro vem aquilo: %s.' E te deixa falando sozinho. O Fiado ficou com pena e sentou do seu lado." % [quem, TR.nome(TR.falta_pre(id))])
	return true

func _pagode_feijoada() -> void:
	await TR.eco(M, "pagode_bar")
	if TR.res("camp_truco") == "bem" and not _f("tr_pagode_bonus", false):
		_sf("tr_pagode_bonus", true); _sf("lata_bar", DP.lata() + 15.0)
		GS.toast.emit("Casa cheia por causa do campeão: +R$ 15 na lata", "xp")
	await M.narrate("SÁBADO, FIM DE TARDE. O esquenta do baile flashback é no bar: cavaquinho do Naldo, pandeiro roubado do Gumercindo e feijoada do Osvaldo. Cartaz: 'PAGODE PRA SALVAR O BAR. Prato R$ 15. Fiado NÃO.'")
	var r0 := await _menu("osvaldo", "%s. Abre o pagode e manda tudo pra lata?" % DP.barra(), [
		{"t": "Abre o pagode! Tudo que vender vai pra lata", "id": "sim", "tag": "SALVE O BAR"},
		{"t": "Pagode? Aqui é bar sério. (Não abrir)", "id": "nao"}])
	if r0 == "nao":
		await M.say("osvaldo", "Feijoada no sábado e pagode? Aqui não é casamento. ...Mas que o cheiro tá bom, tá.", "v19_02")
		return
	Sfx.theme("zemaria")   # pagode
	if ResourceLoader.exists("res://assets/ui/cenas/pagode_feijoada.png"): _fundo_cena("res://assets/ui/cenas/pagode_feijoada.png")
	await M.say("naldo", "Boa noite, minha gente! Hoje o pagode é beneficente: cada garfada salva um copo americano!")
	_fundo_fora()
	var bp := Balcao.new(GS.attr("osvaldo", "paciencia"), 7, true); bp.titulo = "PAGODE BENEFICENTE"
	var res: Dictionary = await M.run_minigame(bp)
	var v: float = snappedf(float(res["money"]) * 2.5 + 15.0, 0.5)
	_sf("lata_bar", DP.lata() + v)
	Sfx.play("moedas", -2)
	GS.toast.emit(DP.barra() if not DP.salvo() else "A LATA ENCHEU! O bar tá salvo!", "xp")
	if res["ok"] >= 4:
		await M.desfecho("Pagode histórico", "Feijoada esgotada. O Genivaldo errou a letra inteira do pagode e o Beto saiu com um prato. Foram %s pra lata." % GS.brl(v), {"resenha": 15, "paciencia": 10, "moral": 6})
	else:
		await M.desfecho("Feijoada de emergência", "O feijão queimou, a linguiça acabou cedo e serviram arroz com farofa e esperança. Mesmo assim, o povo pagou rindo: %s pra lata." % GS.brl(v), {"resenha": 8, "moral": 2})
	Sfx.theme("")
	_inc("st_pagodes")

## Toda noite o Osvaldo decide quanto do caixa vai pra lata.
func _lata_osvaldo() -> void:
	if DP.salvo(): return
	var bol := DP.boleto(float(GS.c("osvaldo")["money"]))
	if bol > 0.0:   # quem tem bar tem boleto: sem isso o caixa salvava o bar sozinho
		GS.add_money(-bol, "osvaldo", "boleto da cervejaria")
		GS.toast.emit("%s: -%s" % [DP.BOLETO[int(_f("dia")) % DP.BOLETO.size()], GS.brl(bol)], "loss")
	var din: float = GS.c("osvaldo")["money"]
	if din < 10.0:
		await M.narrate("O Osvaldo olha pra lata, olha pro caixa vazio e suspira. Hoje não dá. %s." % DP.barra())
		return
	var opts := [{"t": "Nada hoje: o caixa tá magro", "id": "0"}]
	for v in [20.0, 50.0]:
		if din >= v: opts.append({"t": "Tirar %s do caixa pra lata" % GS.brl(v), "id": str(v)})
	opts.append({"t": "Metade do caixa (%s)" % GS.brl(snappedf(din / 2.0, 0.5)), "id": str(snappedf(din / 2.0, 0.5)), "tag": "PELO BAR"})
	var dias := maxi(0, 7 - int(_f("dia")))
	var quando := "É HOJE que o Beto conta a lata" if dias == 0 else ("Falta 1 dia" if dias == 1 else "Faltam %d dias" % dias)
	if _louco_pode("lata_osv"): opts.append({"t": String(LOUCO_MENU["lata_osv"][0]), "id": "__louco", "tag": "METE O LOUCO"})
	var r := await _menu("osvaldo", "%s. %s. %s" % [DP.barra(), quando, ["Quanto do caixa vai pra lata?", "A lata tá te olhando. Quanto vai?", "O Firmino fingiu que não tá contando junto. Quanto vai?", "Abre o caixa devagar, que ele range. Quanto vai?"][Variado.sorteia("lata_q", 4)]], opts)
	if r == "__louco":
		if await _louco_faz("lata_osv"):
			_sf("lata_bar", DP.lata() + 6.0)
			GS.toast.emit("+R$ 6,00 na lata. " + DP.barra(), "xp")
		return
	var v := float(r)
	if v <= 0.0:
		await M.say("osvaldo", "Amanhã eu boto. Amanhã é um dia lindo pra botar dinheiro na lata.", "v19_03")
		return
	await M.say("osvaldo", DP.DEPOSITO["osvaldo"][randi() % DP.DEPOSITO["osvaldo"].size()])
	_lata_add("osvaldo", v)

## Obra do Vardeci "Meia-Colher" (ver vardeci.gd): casa do Adilson, que nunca termina.
const DP := preload("res://scripts/semana/despejo.gd")
const VO := preload("res://scripts/semana/volta.gd")
const ARCO := preload("res://scripts/semana/arco.gd")
const VD := preload("res://scripts/semana/vardeci.gd")
const Tijolo := preload("res://scripts/minigames/tijolo.gd")
func _obra_add(n: int) -> void:
	var antes := VD.pct()
	_sf("obra_pct", clampi(antes + n, 0, maxi(antes, CA.teto_obra())))   # sem o material do próximo nível, a obra para no ponto dele
	if n != 0: GS.toast.emit("Obra da casa do Adilson: %d%%" % VD.pct(), "xp" if n > 0 else "loss")

func _obra() -> void:
	var me := GS.current
	M.state = "busy"
	Sfx.theme("obra")
	_fundo_vivo(VardeciRede.Cena.new())
	if VD.pronta() and CA.nivel() >= CA.max_nivel():
		Sfx.say("vardeci", "pronta")
		await M.say("vardeci", "As obra já foi entregada, patrão. Agora é só manutenção. Já cumeçô a caí os reboco, mas é normar, é as casa respirano.")
		_fundo_fora(); Sfx.theme(""); M.state = "play"
		return
	var chave := "%d_%d" % [int(_f("dia", 1)), int(_f("turno"))]
	if _f("obra_turno", "") == chave:
		var zi := randi() % 2
		Sfx.say("vardeci", ["almoco", "rede"][zi])
		await M.say("vardeci", ["Agora num dá, que nóis tá no horáro do armoço. Cumeçô às nove.", "Zzz... nóis tá conferino os prumo da rede, patrão... zzz."][zi])
		_fundo_fora(); Sfx.theme(""); M.state = "play"
		return
	Sfx.say("vardeci", "oi_" + me)
	await M.say("vardeci", VD.OI.get(me, VD.OI["adilson"]))
	await CA.tenta_subir(self, M)   # casa do Adilson: sobe de nível se tiver material e a obra chegou no ponto
	if await CA.causo(self, M):     # causo da obra (histórias virais adaptadas), um por dia no máximo
		_sf("obra_turno", chave)
		_fundo_fora(); Sfx.theme("")
		await _acao("viveu um causo na obra")
		return
	var pagou: String = str(_f("obra_material_quem", ""))
	if _f("obra_material", false) and (me == pagou or me == "adilson"):
		_sf("obra_material", false)
		var mi := int(_f("obra_mat_i", 0)) % VD.MATERIAL_ERRADO.size()
		if mi == 0 and me != "adilson":   # a fala do azulejo diz "teu banheiro": só serve pro dono da casa
			_inc("obra_mat_i"); mi = 1
		Sfx.say("vardeci", "mat%d" % mi)
		await M.say("vardeci", VD.MATERIAL_ERRADO[mi])
		_inc("obra_mat_i")
		var broncas: Array = ["Isso aí não é material, é piada pronta.", "Tu comprou isso onde? Na feira do rolo?"]
		if me == pagou: broncas.append("...Vardeci. Eu te dei dinheiro pra comprar a coisa CERTA.")
		await M.say(me, broncas[randi() % broncas.size()])
		Sfx.say("vardeci", "intencao")
		await M.say("vardeci", "Materiar é materiar, patrão. O que vale é as intenção.")
	var opts := [
		{"t": "Pegar um bico de servente: jogar massa na parede" if DD.massa_hoje() else "Pegar um bico de servente: assentar tijolo", "id": "massa" if DD.massa_hoje() else "bico"},
		{"t": "Cobrar: quando é que essa obra termina?", "id": "cobrar", "tag": "PRESSÃO"},
		{"t": "Dar adiantamento pro material (%s)" % GS.brl(VD.ADIANTAMENTO), "id": "adiant", "disabled": GS.c(me)["money"] < VD.ADIANTAMENTO and me != "osvaldo"},
		{"t": "Deixar o homem descansar na rede", "id": "nada"}]
	var ok_kit := CA.opcao_vendinha()
	if not ok_kit.is_empty():
		ok_kit["t"] = "Mandar buscar %s no Zizico (%s, não gasta ação)" % [CA.prox()["kit"], GS.brl(float(CA.prox()["preco"]))]
		opts.insert(0, ok_kit)
	var id := await _menu_l("vardeci", "vardeci", ("Obra em %d%%. %s %s" % [VD.pct(), CA.linha_hud(), ["E aí, vai ajudá ou vai fiscolizá?", "O sinhô manda, nóis cuchila.", "Diga lá, que nóis já tá quaje acordado.",
		"Fala ligero, que os cimento seca. Mintira, nóis nem fez cimento.", "Hoje nóis tá animado. Aproveita, que passa."][Variado.sorteia("obra_q", 5)]]), opts, "__louco")
	if id == "casa_kit":
		await CA.compra_na_obra(self, M)
		await CA.tenta_subir(self, M)
		_fundo_fora(); Sfx.theme(""); M.state = "play"
		return
	match id:
		"nada":
			await M.say(me, ["Vou deixar. Se eu acordar ele, ele cobra hora extra.", "Bom descanso, Vardeci. Tu merece. De algum jeito."][randi() % 2])
			_fundo_fora(); Sfx.theme(""); M.state = "play"
			return
		"massa":
			_sf("obra_turno", chave)
			var tm: int = await DD.massa(self, M, VD.asp(VD.ASP_BICO, me))
			_obra_add(tm)
		"bico":
			_sf("obra_turno", chave)
			Sfx.say("vardeci", "supervisiono")
			await M.say("vardeci", "Pega as cuié e assenta aí. Nóis supervéisiona daqui da rede, que é onde os mestre fica.")
			var asp := VD.asp(VD.ASP_BICO, me)
			var r: Dictionary = await M.run_minigame(Tijolo.new("Assentar tijolo no prumo", GS.attr(me, asp)))
			var n: int = r.get("score", 0)
			var bons: int = r.get("bons", 0)
			var bruto: float = (n + bons) * VD.PAGA_TIJOLO
			var paga: float = snappedf(bruto * (1.0 - VD.COMISSAO), 0.5)
			_obra_add(n * 2 + bons * 2)
			if paga > 0:
				GS.add_money(paga, me, "bico na obra do Vardeci")
				Sfx.play("moedas", -4)
			Sfx.say("vardeci", "comissao")
			await M.say("vardeci", "Bão sirviço! As outra metade é as comissão do mestre. O mestre é eu.")
			if paga > 0: GS.toast.emit("Você ganhou %s (metade foi de 'comissão')" % GS.brl(paga), "money")
			if r.get("caidos", 0) >= 3:
				await M.desfecho("Desabou", "A fiada caiu inteira no pé do Vardeci. Ele disse que foi o vento. Não ventava. O Fiado latiu pra parede, em protesto.", {asp: 2, "moral": -3})
			else:
				await M.desfecho("Servente de luxo", "Você assentou %d tijolos (%d no prumo). O Vardeci tirou foto da parede e mandou no grupo da família como se fosse dele." % [n, bons], {asp: 6 + bons * 2, "moral": 2})
		"cobrar":
			_sf("obra_turno", chave)
			var di := int(_f("obra_desc_i", randi() % VD.DESCULPAS.size()))
			_sf("obra_desc_i", di + 1)
			Sfx.say("vardeci", "desc%d" % (di % VD.DESCULPAS.size()))
			await M.say("vardeci", VD.DESCULPAS[di % VD.DESCULPAS.size()])
			var r2 := await _menu(me, "E aí?", [
				{"t": "Aceitar a desculpa. Faz sentido... de algum jeito.", "id": "aceita"},
				{"t": "Dar uma prensa: ou trabalha, ou não tem mais café!", "id": "prensa", "tag": "PRENSA"}])
			if r2 == "aceita":
				await M.say(me, "Tá certo, Vardeci. Respeita o tempo do rejunte.")
				await M.desfecho("Patrão compreensivo", "O Vardeci te deu um abraço de cimento. A camisa nunca mais foi a mesma. A obra também não andou.", {"moral": 1})
			else:
				var asp2 := VD.asp(VD.ASP_PRENSA, me)
				if await _check(me, asp2, 0.35, 0.09, "Prensa no pedreiro"):
					var pk := randi() % VD.PRENSA_OK.size()
					Sfx.say("vardeci", "pok%d" % pk)
					await M.say("vardeci", VD.PRENSA_OK[pk])
					_obra_add(12)
					await M.desfecho("A obra andou!", "O Vardeci trabalhou duas horas seguidas. O bairro saiu na janela pra ver. O Expedito quis fazer matéria.", {asp2: 10, "moral": 2})
				else:
					var pf := randi() % VD.PRENSA_FALHA.size()
					Sfx.say("vardeci", "pfa%d" % pf)
					await M.say("vardeci", VD.PRENSA_FALHA[pf])
					_obra_add(-3)
					await M.desfecho("Ofendeu o profissional", "O Vardeci largou a colher e foi pro bar. Pendurou a cerveja no teu nome, com a justificativa: 'trauma de obra'.", {asp2: 3, "moral": -4})
					GS.fiado[GS.NAMES[me]] = GS.fiado.get(GS.NAMES[me], 0.0) + 6.0
		"adiant":
			_sf("obra_turno", chave)
			_pagar(me, VD.ADIANTAMENTO, "", "adiantamento pro Vardeci")
			_sf("obra_material", true); _sf("obra_material_quem", me)
			_obra_add(10)
			Sfx.say("vardeci", "loja")
			await M.say("vardeci", "Brigado, patrão! Nóis vai nas loja agora. Pó dexá que nóis sabe certim o que é pra mim comprá. Mais ou menas.")
			await M.desfecho("Adiantamento", "O Vardeci saiu de bicicleta com o teu dinheiro e uma lista escrita no papel do pão. Volta 'já já'. Ninguém sabe quando é já já.", {"moral": 1})
	await CA.tenta_subir(self, M)
	if VD.pronta() and CA.nivel() >= CA.max_nivel() and not _f("obra_entregue", false):
		_sf("obra_entregue", true)
		Sfx.say("vardeci", "entrega")
		await M.say("vardeci", VD.ENTREGA)
		GS.achieve("A obra acabou (mais ou menos)")
		await M.desfecho("A OBRA ACABOU!", "A casa do Adilson ficou pronta. O Vardeci chorou. O Fiado mijou na parede nova pra inaugurar.", {"moral": 15})
	_fundo_fora(); Sfx.theme("")
	await _acao("ajudou na obra do Vardeci")

## Casa das Primas (ver primas.gd): visita com fundo próprio, sem andar pelo mapa.
const PR := preload("res://scripts/semana/primas.gd")
var _fundo: TextureRect
func _fundo_cena(path: String) -> void:
	if _fundo == null or not is_instance_valid(_fundo):
		_fundo = TextureRect.new()
		_fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_fundo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		M._root_ui.add_child(_fundo)
		_fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		M._root_ui.move_child(_fundo, M.dlg.get_index())   # por baixo do diálogo, por cima do mundo e do HUD
	_fundo.texture = load(path)
	_fundo.material = Vivo.tinta(_fundo.texture, path.get_file().get_basename())      # a cena respira: gente, roupa no varal, luz
	_fundo.modulate.a = 0.0
	M.create_tween().tween_property(_fundo, "modulate:a", 1.0, 0.3)

## Cena desenhada na hora (em vez de imagem) atrás do diálogo.
func _fundo_vivo(c: Control) -> void:
	_fundo_fora(); var f := TextureRect.new(); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fundo = f; M._root_ui.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); M._root_ui.move_child(f, M.dlg.get_index())
	f.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	f.modulate.a = 0.0; M.create_tween().tween_property(f, "modulate:a", 1.0, 0.3)

func _fundo_fora() -> void:
	if _fundo and is_instance_valid(_fundo):
		_fundo.queue_free()
	_fundo = null

func _barrar(dias: int) -> void:
	_sf("primas_barrado_ate_" + GS.current, int(_f("dia")) + dias - 1)
	GS.toast.emit("BARRADO na Casa das Primas por %d dia%s" % [dias, "s" if dias > 1 else ""], "loss")
	_inc("st_primas_barrado")

func _primas() -> void:
	var me := GS.current
	if PR.trava() != "":
		await M.say("paredao", PR.trava(), PR.trava_vox())
		return
	M.state = "busy"
	Sfx.theme("primas")
	_fundo_cena("res://assets/ui/cenas/primas_fachada.png")
	if not _f("viu_fusca"):
		_sf("viu_fusca", true)
		GS.toast.emit("Tem um Fusca velho parado na porta... de quem será?", "xp")
	await M.say("paredao", PR.PAREDAO_OI.get(me, PR.PAREDAO_OI["adilson"]), "oi_" + (me if PR.PAREDAO_OI.has(me) else "adilson"))
	var asp_f: String = PR.ASP_FUGA[me]
	var asp_c: String = PR.ASP_CONQUISTA[me]
	Sfx.say("paredao", "porta")
	var porta := await _menu("paredao", "E aí? Vai entrar ou vai ficar de enfeite na calçada?", [
		{"t": "Pagar a entrada (%s)" % GS.brl(PR.ENTRADA), "id": "pagar", "disabled": GS.c(me)["money"] < PR.ENTRADA},
		{"t": "Entrar de penetra enquanto ele cochila", "id": "penetra", "tag": "METE O LOUCO"},
		{"t": "Melhor não. Vou embora antes que alguém veja.", "id": "fora"}])
	match porta:
		"fora":
			await M.say(me, ["Só vim ver se o Fusca do Zé Maria tava aí mesmo... tava.", "Passei só pra olhar a fachada. É arquitetura, sabe?"][randi() % 2])
			_fundo_fora(); Sfx.theme(""); M.state = "play"
			return
		"pagar":
			_pagar(me, PR.ENTRADA, "", "entrada da Casa das Primas")
			await M.say("paredao", "Pode passar. E limpa o pé, que a Tia Neide encerou o chão.", "passa")
		"penetra":
			if await _check(me, asp_f, 0.35, 0.09, "Penetra"):
				await M.say("paredao", "Zzzz... hã? ...zzzz.", "cochila")
				GS.toast.emit("Passou de penetra! Economizou %s" % GS.brl(PR.ENTRADA), "xp")
			else:
				await M.say("paredao", "Opa, opa! Entrada é dez conto. Tu é sócio, por acaso? Sócio paga o dobro.", "socio")
				_barrar(1)
				await M.desfecho("Barrado na porta", "O Paredão te levantou pela gola e te pôs de volta na calçada, com carinho. O Fiado viu tudo.", {"moral": -6, asp_f: 2})
				_fundo_fora(); Sfx.theme("")
				await _acao("foi barrado na porta da Casa das Primas")
				return
	# --- lá dentro
	_fundo_cena("res://assets/ui/cenas/primas_salao.png")
	var ino := randi() % PR.NEIDE_OI.size()
	await M.say("neide", PR.NEIDE_OI[ino], "oi%d" % ino)
	var iko := randi() % 2
	await M.say("katia", ["Oi, sumido! Ou é a primeira vez? Todo mundo diz que é a primeira vez.", "Ih, chegou o galã do bairro. Paga um refrigerante pra prima?"][iko], "oi%d" % iko)
	var din: float = GS.c(me)["money"]
	Sfx.say("neide", "menu")
	var o := await _menu("neide", "E aí, meu bem? Aqui quem não consome, consome a paciência da Tia Neide.", [
		{"t": "Pagar uma rodada pras primas (%s)" % GS.brl(PR.RODADA), "id": "rodada", "disabled": din < PR.RODADA},
		{"t": "Conquistar a Kátia no papo, sem gastar", "id": "papo"},
		{"t": "Tomar umas e sair à francesa sem pagar", "id": "fuga", "tag": "METE O LOUCO"},
		{"t": "Pedir pra Tia Neide anotar no fiado", "id": "fiado"}])
	match o:
		"rodada":
			_pagar(me, PR.RODADA, "", "rodada na Casa das Primas")
			_beber(me, 1)
			_inc("st_primas")
			await M.say("katia", "Ê, patrão! Tia Neide, solta o brega aí que hoje o moço tá pagando!", "patrao")
			await M.desfecho("Rei da noite (e da conta)", "As primas cantaram parabéns pra você. Não era teu aniversário. A Tia Neide te chamou de 'patrão' a noite inteira, e a tua carteira chorou baixinho.", {asp_c: 12, "moral": 3})
		"papo":
			if await _check(me, asp_c, 0.3, 0.1, "Conquista"):
				_inc("st_primas")
				await M.say("katia", "Tu é engraçado, sabia? Diferente dos outros. Não, sério... dos outros de hoje.", "engracado")
				await M.desfecho("Namorador do bairro", PR.CONQUISTA_OK[randi() % PR.CONQUISTA_OK.size()], {asp_c: 20, "moral": 5})
			else:
				await M.say("katia", "Ai, querido... eu tenho namorado. É o Paredão. PAREDÃO!", "namorado")
				await M.say("paredao", "Chamou, Kátia? ...Ah. Esse aí de novo.", "chamou")
				_barrar(2)
				await M.desfecho("Levou um fora (e um empurrão)", "O fora foi da Kátia, o empurrão foi do Paredão. Você saiu pela porta da frente, mas sem tocar o chão.", {"moral": -8, asp_c: 3})
		"fuga":
			_beber(me, 2)
			await M.say("neide", "Duas geladas e uma porção de amendoim. Tá anotado: quarenta conto.", "anotado")
			if await _check(me, asp_f, 0.3, 0.09, "Fuga"):
				_inc("st_primas_fuga")
				await M.desfecho("Saiu à francesa", PR.FUGA_OK[randi() % PR.FUGA_OK.size()], {asp_f: 18, "moral": -3})
			else:
				await M.say("paredao", "Vai aonde, campeão? A janela do banheiro é de enfeite.", "janela")
				_barrar(3)
				await M.desfecho("Expulso da Casa das Primas", "O Paredão te achou entalado na janela do banheiro. A Tia Neide pendurou tua foto no balcão com 'PROIBIDO' escrito de batom. A Dona Cotinha já sabe.", {"moral": -12, asp_f: 3})
		"fiado":
			await M.say("neide", "Fiado? FIADO?! Aqui fiado só pro padre, e o padre paga adiantado.", "fiado")
			await M.say("paredao", "Quer que eu acompanhe o moço até a calçada, Tia?", "calcada")
			await M.desfecho("Pediu fiado na Tia Neide", "Você saiu antes do Paredão terminar de se levantar. Ninguém se machucou, só o teu orgulho.", {"moral": -3})
	_fundo_fora()
	Sfx.theme("")
	await _acao("passou na Casa das Primas")

## Dona Cotinha: fofoqueira da janela. Conta as fofocas que você ainda não sabe; se não tiver, inventa uma de graça.
func _cotinha() -> void:
	var me := GS.current
	await M.say("cotinha", "Psiu! Vem cá, chega mais perto da janela.", "psiu")
	if _fofocas_novas(me, "cotinha").size() > 0:
		await M.say("cotinha", "Cê não sabe da maior!", "maior")
		await _ouvir("cotinha", 1)
		await M.say("cotinha", "Ó, eu não falei nada, hein? Eu só tava regando a planta.", "naofalei")
	else:
		var t := ["Credo! O Seu Osvaldo comprou uma calculadora. Agora o fiado vai ter juros.",
			"Credo! O Genivaldo foi visto tomando ÁGUA. Deve tá doente.",
			"Credo! O Tonhão entregou um carro no prazo. Ninguém acreditou, nem o dono."]
		await M.say("cotinha", t[randi() % t.size()], "credo")
	if DD.janela_pode():
		var q: String = await _menu("cotinha", "Ela olhou pros dois lados e tirou um binóculo de dentro do vaso de planta.", [{"t": "Pegar o binóculo e espiar com ela", "id": "sim"}, {"t": "Ir embora antes que alguém veja", "id": "nao"}])
		if q == "sim": await DD.janela(self, M)

## Quem também ouviu a rádio: o Brutão, namorado da Sandra, segurança de 1,98 m.
func _fuga_brutao() -> void:
	if _f("brutao_visto") > 0:
		return
	_sf("brutao_visto", 1)
	var antes := GS.current; GS.current = "adilson"; GS.changed.emit()      # a encrenca é do Adilson, mesmo no turno do Osvaldo
	M.clima("tensao")
	await M.narrate("Oito da noite. A porta do bar abre devagar. Entra um homem de terno preto, óculos escuro e pescoço do tamanho da sua cintura.")
	await M.say("osvaldo", "Ih. É o Brutão. Namorado da Sandra. Segurança do mercado atacadista.", "x14")
	await M.say("adilson", "Ai, meu Deus... onde é que eu me escondo?", "aideus")
	await Chefes.entrada(M, "brutao")
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/fuga.gd").new())
	Chefes.sai(M)
	if r.get("win", false):
		Sfx.play("risada", -4)
		await M.desfecho("Fuga do século", "O Brutão revirou o bar, pediu uma Coca e foi embora achando que o Adilson era lenda urbana. O Osvaldo cobrou a diária do freezer.", {"coragem": 10, "malandragem": 15})
		GS.record("Fugiu do Brutão, o namorado da Sandra")
		await Chefes.vence(M, "brutao", "adilson")
	else:
		Sfx.play("fracasso", -2)
		await M.desfecho("Pego pelo Brutão", "O Brutão não bateu. Fez pior: levou o Adilson até a Bira FM pra pedir desculpa ao vivo, cantando. O áudio já tá em todos os grupos do bairro.", {"coragem": 5, "paquera": -10, "moral": -5})
		GS.record("Foi pego pelo Brutão e cantou desculpa na rádio")
	GS.current = antes; GS.changed.emit()

## Quinta à noite: o sargento vem com o mandado da pensão atrasada do Adilson. O bar inteiro ajuda a esconder.
## como o disfarce caiu (minigame "vira paisagem")
const PAISAGEM_PERDEU := {
	"santo": "O sargento acendeu uma vela e o santo gritou. Três senhoras na calçada juram até hoje que foi milagre.",
	"manequim": "O sargento foi ver o tamanho da camisa e o manequim deu um tapa na mão dele.",
	"cadeira": "O sargento sentou e a cadeira gemeu. Cadeira de plástico geme, mas não pede pelo amor de Deus.",
	"abajur": "O sargento puxou a cordinha e o abajur xingou. Não acendeu, mas esclareceu tudo."}

func _pensao() -> void:
	_sf("pensao_feita", 1); M.clima("tensao")
	await M.narrate("Quinta, oito da noite. O Adilson entra no bar correndo, branco que nem guardanapo.")
	await M.say("adilson", "Osvaldo! Me esconde! O sargento tá vindo com o mandado da pensão! Três meses atrasada!", "x02")
	await M.say("osvaldo", "Três meses? Tu deve mais pra mim do que pra tua ex! ...Tá, entra. Mas isso vai pra caderneta.", "x15")
	await M.say("genivaldo", "Pega a caixa de fantasia do carnaval, Adilson! Vira enfeite. Enfeite ninguém cobra.", "pz_caixa")
	await M.say("firmino", "Fica durim que nem santo, sô. Se ele chegar perto demais, eu grito truco.", "pz_durim")
	if float(GS.c("adilson")["money"]) >= 60.0:
		var cp: int = await M.choose("adilson", "Você tem %s no bolso. A pensão é R$ 60." % GS.brl(float(GS.c("adilson")["money"])), [{"t": "Pagar a pensão. Homem não se esconde!"}, {"t": "Pagar? Me esconde, Osvaldo!", "tag": "METE O LOUCO"}])
		if cp == 0:
			GS.add_money(-60.0, "adilson", "pensão atrasada")
			GS.setf("pensao_paga", true)
			Sfx.play("vitoria", -4)
			await M.desfecho("Pensão em dia", "Pagou tudo em nota de cinco e moeda. O sargento contou três vezes, aceitou um cafezinho e foi embora. A ex mandou um 'ok' sem ponto. Vitória.", {"moral": 15, "coragem": 5}, "", "adilson")
			GS.record("Pagou a pensão em dia (milagre)")
			return
	await Chefes.entrada(M, "moreira")
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/pensao.gd").new())
	Chefes.sai(M)
	if r.get("win", false):
		Sfx.play("risada", -4)
		GS.setf("pensao_escondido", true)
		await M.desfecho("O bar protege os seus", "O sargento pendurou o quepe em você, olhou de longe, achou bonito e foi embora careca. O quepe ficou com você. O Osvaldo anotou 'enfeite' na caderneta e cobrou aluguel.", {"paciencia": 10, "malandragem": 10, "moral": -5})
		GS.record("Escondeu o Adilson do sargento da pensão")
		await Chefes.vence(M, "moreira", "adilson")
	else:
		Sfx.play("fracasso", -2)
		await M.desfecho("Pensão não perdoa", String(PAISAGEM_PERDEU.get(String(r.get("disfarce", "")), PAISAGEM_PERDEU["santo"])) + " O bar fez vaquinha e pagou. Agora o Adilson deve pro bar inteiro, e a ex mandou print no grupo da família.", {"paciencia": 5, "moral": 5})
		GS.record("Viu o Adilson ser achado pelo sargento da pensão")

# ------------------------------------------------------------------ APOSTAS
func _escolher_aposta(pid: String, contra: String) -> float:
	var opts := [{"t": "Valendo R$ 5", "id": "5"}, {"t": "Valendo R$ 10", "id": "10"}, {"t": "Valendo R$ 20", "id": "20"},
		{"t": "Valendo a rodada do bar (R$ 30)", "id": "30", "tag": "METE O LOUCO"}]
	if VT.tem(pid, "aposta"): opts.append({"t": "Aposta de gente grande (R$ 50)", "id": "50"})
	else: opts.append({"t": "Aposta de gente grande (R$ 50): abre no nível %d" % VT.nivel_de(pid, "aposta"), "id": "50", "disabled": true})
	var id := await _menu(pid, ["Quanto vale essa contra o %s?", "O %s estalou os dedos. Um não voltou pro lugar. Quanto vale?", "O %s pediu pra ver o dinheiro antes. Quanto vale?", "O bar encostou pra ver você e o %s. Quanto vale?"][Variado.sorteia("ap_q", 4)] % contra, opts)
	return float(id) * (1.5 if int(_f("dia")) == 5 else 1.0)

func _mao(pid: String) -> int:
	return GS.attr(pid, {"adilson": "malandragem", "tonhao": "gambiarra", "osvaldo": "paciencia"}[pid])

func _sinuca() -> void:
	var me := GS.current
	var op: Array = _f("sinuca_op", ["Nelsinho Caô", 0.5])
	var valor := await _escolher_aposta(me, op[0])
	var skill: float = op[1]
	var alvo_pid: String = {"Nelsinho Caô": "nelsinho", "Naldo Serenata": "naldo", "Genivaldo 51": "genivaldo"}.get(op[0], "")
	var fof := _sabe_de(alvo_pid)
	if fof != "":
		var c: int = await M.choose(me, "Você sabe de uma fofoca do %s. Usar pra desconcentrar?" % op[0], [{"t": "Soltar a fofoca bem na hora da tacada", "tag": "BOTA PILHA"}, {"t": "Jogar limpo"}])
		if c == 0:
			skill -= 0.2
			await M.say(me, "Ô %s... é verdade aquilo? \"%s\"" % [op[0], _curta(_fofoca(fof)["t"])])
			Sfx.play("ooh", -4)
	var r: Dictionary = await M.run_minigame(Sinuca.new(op[0], skill, _mao(me), GS.brl(valor)))
	await _resultado_aposta(me, r["win"], valor, "sinuca", op[0])
	await _acao("ganhou na sinuca" if r["win"] else "perdeu na sinuca")

func _truco() -> void:
	var me := GS.current
	var valor := await _escolher_aposta(me, "Seu Firmino")
	var tam := await _menu("firmino", "Rápida ou de verdade, sô?", [{"t": "Partida rápida (até 4 pontos)", "id": "4"},
		{"t": "Partida de verdade (até 12, com mão de onze) — vale o dobro", "id": "12", "tag": "METE O LOUCO"}])
	if tam == "12": valor *= 2.0
	Sfx.play("embaralhar")
	var r: Dictionary = await M.run_minigame(Truco.new(int(tam), false, GS.brl(valor)))
	if r.get("apagao", false):
		await MO.apagao_truco(self, M, valor)
		await _acao("jogou truco no apagão")
		return
	await _resultado_aposta(me, r["win"], valor, "truco", "Seu Firmino")
	await _acao("jogou truco com o Firmino")

func _resultado_aposta(me: String, win: bool, valor: float, jogo: String, contra: String) -> void:
	var asp: String = {"adilson": "malandragem", "tonhao": "marra", "osvaldo": "resenha"}[me]
	if win:
		if me == "adilson": Sfx.say("adilson", "ganhei")
		GS.add_money(valor, me, "aposta na " + jogo)
		_inc("st_apostas_g")
		var t := ["%s pagou chorando e ainda pediu pra dividir em três vezes." % contra,
			"%s pagou com moeda de 5 centavos. Contou uma por uma. Demorou meia hora." % contra,
			"%s disse que a mesa tava torta. A mesa tá torta desde 1987, pra todo mundo." % contra,
			"%s pagou, foi no banheiro e voltou pedindo emprestado o que tinha acabado de pagar." % contra,
			"%s pediu revanche, depois recontagem, depois um copo d'água." % contra,
			"%s jurou que deixou você ganhar. Deixou, sim: deixou o dinheiro." % contra]
		await M.desfecho("Ganhou, levou", t[Variado.sorteia("ap_g", t.size())], {asp: 15, "moral": 5})
	else:
		if contra == "Seu Firmino": Sfx.say("firmino", "pagou")
		_pagar(me, valor, "", "aposta perdida")
		_inc("st_apostas_p")
		var t2 := ["%s comemorou subindo na cadeira. A cadeira não aguentou. Mas a grana é dele." % contra,
			"Perdeu e ainda tem que ouvir o %s contar essa vitória até o Natal." % contra,
			"O %s pediu pro Bira anunciar o resultado. Anunciou. Duas vezes." % contra,
			"%s beijou a nota, guardou na meia e calçou o sapato de volta. A nota sofreu." % contra,
			"O Fiado latiu bem na hora. Essa vai ser a sua versão oficial.",
			"%s agradeceu pela aula. Quem deu a aula foi ele." % contra]
		Sfx.play("fracasso", -2)
		await M.desfecho("Perdeu, pagou", t2[Variado.sorteia("ap_p", t2.size())], {asp: 5, "moral": -5})

# ------------------------------------------------------------------ ADILSON
## Del Rey no pátio do guincho: até resgatar, a conversa na oficina é sobre isso.
func _resgate_guincho(me: String) -> void:
	var tem: bool = GS.c("adilson")["money"] >= 40.0
	if me == "adilson":
		await M.say("tonhao", "Teu carro? Tá no pátio do guincho, meu rei. Pela primeira vez a culpa não é minha.")
	else:
		await M.say("adilson", "Tonhão, o Del Rey tá no pátio do guincho. Me ajuda a tirar ele de lá.")
	var id := await _menu("adilson" if me == "tonhao" else "tonhao", "O Del Rey tá preso no pátio. Como tirar?", [
		{"t": "Pagar a multa no pátio (R$ 40)" if tem else "Pagar a multa no pátio (R$ 40: o Adilson não tem)", "id": "multa", "disabled": not tem},
		{"t": "Pular o muro e sair de ligação direta", "id": "muro", "tag": "METE O LOUCO"},
		{"t": "Deixar lá mais um dia. Pelo menos no pátio ele não quebra.", "id": "nada"}])
	match id:
		"multa":
			GS.add_money(-40.0, "adilson", "multa do guincho")
			GS.setf("delrey_resgatado", true); GS.setf("dr_guinchado", false)
			await M.desfecho("Pátio do Detran", "Três horas de fila, duas senhas e um carimbo. O Del Rey voltou com um adesivo novo: 'VEÍCULO RECOLHIDO'. O Adilson achou bonito e deixou.", {"moral": 8})
			await _acao("tirou o Del Rey do pátio")
		"muro":
			if await _check("tonhao", "gambiarra", 0.5, 0.08, "Mete o louco"):
				GS.setf("delrey_resgatado", true); GS.setf("dr_guinchado", false)
				Sfx.play("risada", -4)
				await M.desfecho("Resgate na gambiarra", "O Tonhão pulou o muro do pátio, fez ligação direta com um grampo de cabelo e saiu buzinando. O segurança acenou. Achou que era o dono. Tecnicamente era.", {"moral": -5, String(MO.CORAGEM[me]): 14})
				_amz(5, "resgatou o Del Rey")
			else:
				Sfx.play("fracasso", -2)
				await M.desfecho("Muro alto, perna curta", "O Tonhão ficou entalado em cima do muro. O segurança emprestou a escada pra ele descer e ainda ofereceu café. O Del Rey assistiu tudo lá de dentro.", {"moral": -5, String(MO.CORAGEM[me]): 4})
			await _acao("tentou tirar o Del Rey do pátio")
		_:
			await M.say("tonhao", "Deixa lá. É o único lugar do bairro onde ninguém mexe nele.")

func _adilson_cobra_delrey() -> void:
	if GS.f("dr_guinchado"):
		await _resgate_guincho("adilson")
		return
	if not _f("dr_pendente"):
		await M.say("tonhao", ["Teu carro tá uma joia. Por enquanto. Não encosta nele que ele sente.", "Se quebrar de novo, a culpa é da estrada. Ou do motorista.",
			"Aqui não é oficina, meu rei, aqui é família. E família não cobra prazo. Família espera.",
			"O dia que eu subir, véi, tu sobe junto. Enquanto isso, segura essa chave aqui que eu vou ali e já volto."][randi() % 4])
		if int(_f("tonhao_deve", 0)) > 0:
			var c: int = await M.choose("adilson", "O Tonhão te deve %s." % GS.brl(_f("tonhao_deve")), [{"t": "Cobrar o empréstimo", "tag": "DUVIDO!"}, {"t": "Deixa, é amigo."}, {"t": "Levar o macaco hidráulico dele de garantia", "tag": "METE O LOUCO"}])
			if c == 2:
				if await _check("adilson", "coragem", 0.4, 0.1, "Mete o louco"):
					await M.desfecho("Macaco refém", "Você saiu da oficina arrastando o macaco hidráulico. O Tonhão prometeu pagar amanhã. O macaco tá no teu quarto, de castigo.", {"coragem": 12, "moral": 4})
				else:
					Sfx.play("fracasso", -6)
					await M.desfecho("Macaco pesado", "O macaco pesa quarenta quilos. Você carregou dois metros e pediu ajuda pro próprio Tonhão pra botar de volta.", {"coragem": 4, "moral": -5})
			if c == 0:
				if await _check("adilson", "labia", 0.3, 0.1, "DUVIDO!"):
					var pg := minf(float(_f("tonhao_deve")), GS.c("tonhao")["money"])
					GS.add_money(pg, "adilson"); GS.add_money(-pg, "tonhao")
					_sf("tonhao_deve", int(float(_f("tonhao_deve")) - pg))
					await M.desfecho("Milagre na oficina", "O Tonhão pagou! Em notas de dois, tiradas de dentro de um pneu. Tinha mais coisa dentro do pneu, mas é melhor não perguntar.", {"labia": 15, "malandragem": 10})
					_amz(-3)
				else:
					await M.desfecho("Pagamento em promessa", "\"Semana que vem, palavra de mecânico.\" Você já ouviu essa palavra antes. Ela nunca chegou.", {"labia": 5})
				await _acao("foi cobrar o empréstimo do Tonhão")
			elif not _f("perdoou_hoje"):
				_sf("perdoou_hoje", true)
				_amz(4)
		return
	var defeito: String = _f("dr_defeito")
	Sfx.say("adilson", "denovo")
	var opts := [
		{"t": "Tonhão, é só %s. HOJE, né?" % defeito, "tag": "DUVIDO!", "id": "pressao"},
		{"t": "Te pago uma gelada se sair agora.", "id": "cerveja"},
		{"t": "Desconto de compadre: quinze conto e tá ótimo.", "tag": "BOTA PILHA", "id": "desconto"},
		{"t": "Sai pra lá que eu mesmo conserto.", "tag": "METE O LOUCO", "id": "eu"},
	]
	var fof := _sabe_de("tonhao")
	if fof != "": opts.insert(3, {"t": "Sabe aquela história do bairro sobre você...?", "tag": "FOFOCA", "id": "fofoca"})
	if int(_f("tonhao_deve", 0)) > 0: opts.insert(2, {"t": "Desconta dos %s que tu me deve." % GS.brl(_f("tonhao_deve")), "id": "abate"})
	var id := await _menu_l("delrey_cobra", "adilson", "O Del Rey amanheceu %s. O Tonhão tá deitado embaixo de outro carro. Dormindo." % defeito, opts, "__louco")
	match id:
		"pressao":
			if await _check("adilson", "labia", 0.3, 0.1, "DUVIDO!"):
				await M.say("tonhao", "Tá bom, tá bom! Faço agora, mas vinte conto e ninguém fala comigo por dez minutos.", "v19_01")
				_pagar("adilson", 20.0, "tonhao", "conserto do Del Rey")
				_consertado()
				await M.desfecho("Prazo encurtado na marra", "Vinte minutos depois o Del Rey voltou a funcionar. O Tonhão ficou de cara amarrada até a hora do almoço. Depois pediu marmita.", {"labia": 15, "coragem": 5})
				_amz(-2)
			else:
				await M.say("tonhao", "Hoje? Hoje é dia de São... de algum santo. Não pode mexer em motor. Semana que vem.", "v19_02")
				await M.desfecho("Semana que vem", "Você saiu da oficina a pé e com a certeza de que 'semana que vem' é um lugar, não uma data.", {"labia": 5})
		"cerveja":
			if _pagar("adilson", 9.0, "", "uma gelada pro Tonhão"):
				_inc("st_cervejas")
				_beber("tonhao")
			await M.say("tonhao", "Agora tu falou a língua do motor. Gelada é aditivo.", "gelada")
			_consertado()
			_amz(8)
			GS.mexe({"marra": 5}, "ganhou uma gelada", "tonhao")
			await M.desfecho("Suborno gelado", "Uma cerveja e o Del Rey ficou pronto em quinze minutos. O Tonhão jura que a gelada é que fez o serviço.", {"malandragem": 10, "moral": 5})
		"desconto":
			if amizade() >= 60:
				_pagar("adilson", 15.0, "tonhao", "conserto com desconto")
				_consertado()
				await M.desfecho("Desconto de compadre", "\"Só porque é tu, magrelo.\" Quinze reais e um tapinha nas costas que deslocou teu ombro.", {"labia": 10, "malandragem": 15})
				_amz(3)
			else:
				await M.say("tonhao", "Desconto? Agora é trinta. Pela ofensa.", "v19_03")
				_pagar("adilson", 30.0, "tonhao", "conserto com 'taxa de ofensa'")
				_consertado()
				await M.desfecho("Taxa de ofensa", "Pediu desconto pra quem não é teu compadre ainda. Pagou o dobro e ainda ouviu sermão.", {"malandragem": 5, "moral": -5})
				_amz(-6)
		"abate":
			var dev := float(_f("tonhao_deve"))
			_sf("tonhao_deve", maxf(0.0, dev - 20.0))
			_consertado()
			await M.desfecho("Acerto de contas", "O Tonhão fez as contas no papelão de óleo, errou duas vezes a seu favor e uma contra. Tá quite. Mais ou menos.", {"malandragem": 10, "labia": 5})
			_amz(-1)
		"fofoca":
			await M.say("adilson", "Ô Tonhão... é verdade que \"%s\"?" % _curta(_fofoca(fof)["t"]))
			await M.say("tonhao", "...Fala baixo, porra! Tá, tá: faço de graça. E tu nunca ouviu isso.", "v19_04")
			_consertado()
			_amz(-8)
			await M.desfecho("Chantagem de compadre", "Conserto de graça e um mecânico que agora te olha igual o Fiado olha pra carteiro.", {"malandragem": 20, "moral": -5})
		"eu":
			if randf() < 0.4:
				_consertado()
				Sfx.play("vitoria", -4)
				await M.desfecho("Gambiarra do magrelo", "Você consertou com arame, chiclete e fé. Funcionou. O Tonhão ficou com ciúme e foi reclamar com o Fiado.", {"coragem": 20, "malandragem": 5})
				_amz(-3)
			else:
				Sfx.play("tombo", -2)
				M.shake(4, 0.4)
				if not String(_f("dr_defeito")).contains("retrovisor"):
					_sf("dr_defeito", String(_f("dr_defeito")) + " e agora sem retrovisor")
				await M.desfecho("Piorou, né?", "Você tirou uma peça que 'sobrava'. Não sobrava. O Tonhão riu tanto que deu desconto na próxima. Mas a próxima é amanhã.", {"coragem": 10, "moral": -5})
				_amz(5)
	await _acao("foi cobrar o Del Rey")

func _consertado() -> void:
	_sf("dr_pendente", false)
	_inc("st_consertos")

## Comer e beber no balcão do Osvaldo. "varrer" é o bico de graça que nunca deixa ninguém travado.
func _osvaldo_serve(me: String, id: String) -> void:
	match id:
		"gelada":
			if not _pagar(me, 8.0, "osvaldo", "uma gelada"):
				await M.say("osvaldo", "Anotei. Tua conta tá ficando mais comprida que a novela das oito.", "v19_04")
			_inc("st_cervejas")
			_beber(me)
			var falas := {1: ["Desceu redondo.", "Agora sim, o dia começou."], 2: ["Tá ficando bonito o bar, né?", "Seu Osvaldo, o senhor é meu amigo de verdade. Põe mais uma no meu nome."],
				3: ["Seu Osvaldo... cê sabia que tem dois do senhor?", "Eu vou cantar. Ninguém me segura. Cadê o microfone?"]}
			var nv := nivel_bebado(me)
			if nv > 0:
				await M.say(me, falas[mini(nv, 3)][randi() % 2])
			await _acao("tomou uma gelada")
		"pf":
			_pagar(me, 15.0, "osvaldo", "um PF")
			_comer(me, 2)
			await M.desfecho("PF do Osvaldo", "Arroz, feijão, bife acebolado e uma salada que ninguém pediu. A barriga parou de reclamar.", {"moral": 3})
			await _acao("almoçou no bar")
		"varrer":
			_comer(me, 2)
			Sfx.play("cadeira", -6)
			await M.desfecho("Pago em vassoura", "Você varreu o bar inteiro, achou três tampinhas, um dente e um bilhete de loteria vencido. O Osvaldo pagou com um PF e um 'não fez mais que obrigação'.", {"paciencia": 8, "moral": 4})
			await _acao("varreu o bar em troca de comida")

func _falar_osvaldo() -> void:
	var me := GS.current
	if me == "tonhao":
		var ot := [{"t": "Uma gelada, Seu Osvaldo (R$ 8)", "id": "gelada"}]
		ot.append({"t": "Um PF caprichado (R$ 15)", "id": "pf"} if GS.c("tonhao")["money"] >= 15.0 else {"t": "Varrer o bar em troca de um PF (bico de graça)", "id": "varrer"})
		if not DP.salvo(): ot.insert(0, {"t": "Botar dinheiro na lata: salvar o bar", "id": "lata", "tag": "SALVE O BAR"})
		ot.append({"t": "Só dar bom dia", "id": "nada"})
		var it := await _menu_l("bar_tonhao", "osvaldo", "Fala, Tonhão. A peça chegou ou é só sede?", ot)
		if it == "lata": await _lata_deposito("tonhao"); return
		if it != "nada": await _osvaldo_serve("tonhao", it)
		return
	if me == "adilson":
		var dv: float = GS.fiado.get("Adilson", 0.0)
		var opts := [{"t": "Pendura mais uma, Seu Osvaldo.", "tag": "BOTA PILHA", "id": "pendura"},
			{"t": "Sair de fininho sem pagar nada", "tag": "METE O LOUCO", "id": "fuga"}]
		if dv > 0 and GS.c("adilson")["money"] > 0: opts.append({"t": "Pagar o que der da conta (%s)" % GS.brl(dv), "id": "pagar"})
		opts.append({"t": "Lavar copo em troca de desconto", "id": "lavar"})
		opts.insert(0, {"t": "Uma gelada, Seu Osvaldo (R$ 8)", "id": "gelada"})
		if GS.c("adilson")["money"] >= 15.0:
			opts.insert(1, {"t": "Um PF caprichado (R$ 15)", "id": "pf"})
		else:
			opts.insert(1, {"t": "Varrer o bar em troca de um PF (bico de graça)", "id": "varrer"})
		if not DP.salvo(): opts.insert(0, {"t": "Botar dinheiro na lata: salvar o bar", "id": "lata", "tag": "SALVE O BAR"})
		opts.append({"t": "Só dar bom dia", "id": "nada"})
		var id := await _menu_l("bar_adilson", "osvaldo", ["Bom dia é de graça. O resto é na caderneta. Tua conta: %s.", "Senta, mas não encosta na parede, que a tinta é fiado. Tua conta: %s.", "Olha quem veio. A caderneta também sentiu saudade: %s.", "Fala baixo que o freezer tá dormindo. Tua conta: %s."][Variado.sorteia("oi_osv", 4)] % GS.brl(dv), opts)
		match id:
			"lata":
				await _lata_deposito("adilson")
			"gelada", "pf", "varrer":
				await _osvaldo_serve("adilson", id)
			"pendura":
				Sfx.say("adilson", "pendura")
				if await _check("adilson", "malandragem", 0.35, 0.08, "Pendura"):
					GS.fiado["Adilson"] = dv + 9.0
					Sfx.say("osvaldo", "caderneta")
					_beber("adilson")
					await M.desfecho("Mais uma na conta", "O Osvaldo anotou resmungando. Você bebeu de graça. O seu eu do futuro vai pagar. Coitado do seu eu do futuro.", {"malandragem": 15})
				else:
					await M.desfecho("Fiado só amanhã", "O Osvaldo apontou pra placa. Você leu em voz alta. O bar inteiro repetiu em coro.", {"moral": -5, "malandragem": 3})
				await _acao("tentou pendurar no bar")
			"fuga":
				if await _check("adilson", "malandragem", 0.25, 0.08, "Fuga"):
					_inc("st_fugas")
					await M.desfecho("Saiu à francesa", "Você saiu de lado, igual caranguejo, assobiando. Ninguém viu. Só o Fiado. E o Fiado não fala.", {"malandragem": 25, "coragem": 10})
				else:
					Sfx.play("tombo", -2); M.shake(4, 0.4)
					GS.fiado["Adilson"] = dv + 5.0
					await M.desfecho("Pego no pulo", "A vassoura do Osvaldo te alcançou na porta. Agora tem 'taxa de fuga' de cinco reais na caderneta e um galo na testa.", {"coragem": 5, "moral": -10})
				await _acao("tentou fugir da conta do bar")
			"pagar":
				var pay := minf(GS.c("adilson")["money"], dv)
				GS.add_money(-pay, "adilson"); GS.add_money(pay, "osvaldo")
				GS.fiado["Adilson"] = dv - pay
				_inc("st_fiado_pago", int(pay))
				await M.desfecho("Pagou! Alguém chama a Bira FM", "O Osvaldo conferiu a nota contra a luz três vezes. Depois guardou no sutiã que ele chama de 'cofre'.", {"moral": 15, "malandragem": -5})
				await _acao("pagou a conta do bar")
			"lavar":
				GS.fiado["Adilson"] = maxf(0.0, dv - 10.0)
				await M.desfecho("Lava-louça oficial", "Você lavou 47 copos. Quebrou dois. O Osvaldo descontou dez da conta e cobrou os dois copos. Saiu no zero a zero moral.", {"moral": 5, "malandragem": 5})
				await _acao("lavou copo no bar")
			_: pass
	elif me == "tonhao":
		var dvt: float = GS.fiado.get("Tonhão", 0.0)
		var opts2 := [{"t": "Uma gelada no fiado, mestre.", "tag": "BOTA PILHA", "id": "pendura"}]
		if dvt > 0 and GS.c("tonhao")["money"] > 0: opts2.append({"t": "Pagar o fiado (%s)" % GS.brl(dvt), "id": "pagar"})
		opts2.append({"t": "Oferecer conserto em troca de cerveja", "id": "troca"})
		opts2.append({"t": "Só cumprimentar", "id": "nada"})
		var id2 := await _menu_l("bar_tonhao2", "osvaldo", "Tonhão. Tua página na caderneta tem mais tinta que a Bíblia.", opts2)
		match id2:
			"pendura":
				if await _check("tonhao", "labia", 0.3, 0.08, "Lábia"):
					GS.fiado["Tonhão"] = dvt + 9.0
					await M.desfecho("Gelada no fiado", "O Osvaldo serviu e escreveu na caderneta: 'Tonhão — de novo'. Ele já tem um carimbo pra isso.", {"labia": 10, "marra": 5})
				else:
					await M.desfecho("Água da torneira", "O Osvaldo te serviu um copo de água da torneira 'pra refrescar a memória'.", {"labia": 3, "moral": -3})
				await _acao("tentou beber fiado")
			"pagar":
				var p := minf(GS.c("tonhao")["money"], dvt)
				GS.add_money(-p, "tonhao"); GS.add_money(p, "osvaldo"); GS.fiado["Tonhão"] = dvt - p
				_inc("st_fiado_pago", int(p))
				await M.desfecho("O Tonhão pagou!", "O Seu Firmino tirou o boné. O Genivaldo chorou. Um mecânico pagando fiado: o bairro vai falar disso por anos.", {"honestidade": 20, "moral": 15})
				await _acao("pagou o fiado no bar")
			"troca":
				GS.fiado["Tonhão"] = maxf(0.0, dvt - 15.0)
				await M.desfecho("Escambo de boteco", "Você consertou a porta do banheiro do bar. Agora ela fecha. Ninguém sabe se isso é bom.", {"gambiarra": 15, "honestidade": 5})
				await _acao("fez um bico no bar")
			_: pass
	else:
		await M.say("osvaldo", "Falando sozinho de novo, Osvaldo. Vai trabalhar.", "v19_05")

func _delrey_rua() -> void:
	if _f("dr_pendente"):
		await M.say("adilson", "O Del Rey tá %s. Primeiro a oficina." % _f("dr_defeito"))
		return
	var c: int = await M.choose("adilson", "O Del Rey brilha (de poeira). O que fazer?", [
		{"t": "Uber de pobre: levar o Genivaldo por dez conto"},
		{"t": "Desfilar devagar na frente do ponto de ônibus", "tag": "METE O LOUCO"},
		{"t": "Deixar quieto"},
	])
	match c:
		0:
			await M.cena_ida(1930.0, "carro", "O Genivaldo entrou pelo vidro, porque a porta de trás não abre desde o governo Sarney. Pediu pra ir 'ali na praça, mas devagar, que eu tô enjoado'. O Del Rey só anda devagar. Combinou.")
			if randf() < 0.6:
				GS.add_money(10.0 + 3.0 * CT.n_pecas(), "adilson", "corrida")
				await M.desfecho("Primeira corrida", "O Genivaldo pagou, deu cinco estrelas e esqueceu a dentadura no banco. Agora o Del Rey sorri sozinho.", {"malandragem": 10, "moral": 5})
			else:
				Sfx.play("motor_falha", -4)
				await M.desfecho("Corrida empurrada", "O Del Rey morreu na metade. O Genivaldo empurrou o resto do caminho e ainda pagou. Disse que foi a melhor academia da vida dele.", {"malandragem": 5, "coragem": 5})
			await _acao("deu uma volta de Del Rey")
		1:
			# o desfile acontece: o Del Rey atravessa a rua até o ponto de ônibus, e o narrador comenta
			await M.cena_ida(190.0, "carro", "O Del Rey passou na frente do ponto de ônibus a doze por hora, com o braço do Adilson pra fora e o escapamento soltando uma nuvem que escondeu o ônibus. A fila inteira virou o pescoço. Metade de admiração. Metade de tosse.")
			Sfx.play("risada", -4)
			if CT.n_pecas() >= 3:
				await M.desfecho("Desfile do " + CT.titulo_dr(), "Buzina tocando brega, cachorrinho balançando a cabeça, bairro na janela. A Dona Cotinha anotou a placa. O Jurandir pediu carona.", {"paquera": 15 + 4 * CT.n_pecas(), "coragem": 10, "moral": 5})
			else:
				await M.desfecho("Desfile do Del Rey", "Duas senhoras acenaram. Uma era a sua tia. A outra achou que era o carro da funerária.", {"paquera": 15 + 4 * CT.n_pecas(), "coragem": 10})
			await _acao("desfilou de Del Rey")
		_: pass

func _rolo() -> void:
	var me := GS.current
	var c: int = await M.choose("nelsinho", "Relógio importado, quinze conto. Marca... marca boa. Não lembro o nome, mas é boa.", [
		{"t": "Comprar o relógio (R$ 15)", "tag": "METE O LOUCO"},
		{"t": "Nem a pau, Nelsinho."},
	])
	if c == 1:
		await M.say("nelsinho", "Depois não chora quando vir no braço do Prefeito.", "x06")
		return
	if not _pagar(me, 15.0, "", "relógio do Nelsinho"):
		pass
	var asp: String = {"adilson": "malandragem", "tonhao": "labia", "osvaldo": "negociacao"}[me]
	if randf() < 0.3:
		GS.add_money(30.0, me, "revendeu o relógio")
		await M.desfecho("Rolo que rendeu", "Você revendeu o relógio pro Beto por trinta. O Beto revendeu pro Nelsinho por quarenta. O relógio continua parado.", {asp: 20})
	else:
		Sfx.play("fracasso", -2)
		await M.desfecho("Relógio de feira", "O relógio parou na hora da compra: 14h37. Agora toda vez que alguém pergunta a hora, você responde 14h37. Com orgulho.", {asp: -5, "moral": -3})
	await _acao("comprou um rolo do Nelsinho")

func _pastel() -> void:
	var me := GS.current
	var c: int = await M.choose(me, "Barraca do Pastel. Fila de cinco pessoas e três conversas ao mesmo tempo.", [
		{"t": "Comer um pastel de carne (R$ 7)"},
		{"t": "Ficar na fila só pra ouvir a fofoca"},
		{"t": "Pedir o pastel de vento e reclamar que veio vazio", "tag": "BOTA PILHA"},
		{"t": "Soltar o Fiado no espetinho do Cícero", "tag": "METE O LOUCO"},
		{"t": "Pegar um bico na brasa do Cícero (hora do rush)"},
		{"t": "Comer um espetinho com farofa (R$ 7)"},
		{"t": "Deixar pra depois"},
	])
	var asp: String = {"adilson": "malandragem", "tonhao": "labia", "osvaldo": "resenha"}[me]
	match c:
		0:
			_pagar(me, 7.0, "", "pastel")
			var t := ["Mordeu e queimou a boca no recheio a mil graus. Valeu cada centavo. Cada bolha também.",
				"O pastel veio com um fio de cabelo. O pasteleiro jurou que é do queijo. O queijo é careca."]
			await M.desfecho("Pastel de feira", t[randi() % t.size()], {"moral": 5})
			await _acao("comeu pastel na praça")
		1:
			if _fofocas_novas(me).size() > 0:
				await _ouvir("gumercindo" if randf() < 0.5 else "genivaldo")
			else:
				await M.say(me, "Só falaram do preço do óleo. O bairro tá sem assunto.")
		2:
			if await _check(me, asp if me != "tonhao" else "labia", 0.3, 0.1, "Reclamação"):
				await M.desfecho("Pastel de vento recheado", "O pasteleiro ficou com vergonha e te deu um de carne de graça. Você comeu olhando nos olhos dele.", {asp: 15})
			else:
				Sfx.play("risada", -4)
				await M.desfecho("Vento é vento", "\"É de vento, chefe. O recheio É o vento.\" A fila inteira riu. Você pagou e comeu o vento.", {asp: 3, "moral": -3})
			await _acao("arrumou confusão na barraca de pastel")
		3:
			await M.say("fiado", "Au!", "")
			var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/espetinho.gd").new())
			if r.get("win", false):
				Sfx.play("meme_tada", -4)
				await M.desfecho("O caramelo é lenda", "Três espetinhos, zero provas. O Fiado dividiu um com você e enterrou os outros dois no canteiro da praça. O Cícero tá até agora procurando, jurando que foi alma penada.", {asp: 15, "moral": -5})
				GS.achieve("Cúmplice do caramelo")
			else:
				Sfx.play("meme_trombone", -4)
				await M.desfecho("Pego com a boca na botija", "O Cícero pegou o Fiado e cobrou os espetinhos de quem? De você, o \"dono\". Fiado não tem dono, mas hoje teve.", {asp: 5, "moral": -3})
				_pagar(me, 10.0, "", "espetinhos do Fiado")
			await _acao("soltou o Fiado na churrasqueira")
		4:
			await M.say("cicero", "Cuida, papai! Quer trabalhar? Então segura essa grelha que a fila tá dobrando a esquina, visse!", "grelha")
			var rb: Dictionary = await M.run_minigame(load("res://scripts/minigames/brasa.gd").new(8, GS.attr(me, "gambiarra") if me == "tonhao" else 3))
			var ganho := 2.0 * int(rb.get("served", 0)) + 1.0 * int(rb.get("perfect", 0))
			if ganho > 0: GS.add_money(ganho, me, "bico na brasa")
			if rb.get("win", false):
				Sfx.play("meme_tada", -4)
				await M.desfecho("Churrasqueiro honorário", "Fila zerada. O Cícero te pagou %s, te deu um espetinho de coração e disse que você tem futuro. No espetinho, não na vida." % GS.brl(ganho), {asp: 15, "moral": 8})
			else:
				await M.desfecho("Fumaça e lucro pouco", "Metade saiu no ponto, metade virou carvão. O Cícero pagou %s e descontou a fumaça. 'Fumaça diferenciada, papai.'" % GS.brl(ganho), {asp: 5, "moral": 2})
			await RL.oferece(self, M, ganho)      # antes do _acao: ele pode virar o turno e trocar o personagem
			await _acao("trabalhou na brasa do Cícero")
		5:
			if not _pagar(me, 7.0, "", "um espetinho"):
				await M.say("cicero", "Fiado? Eita, chama... vá lá, mas só porque tu tem cara de fome, visse!", "fiado")
			_comer(me, 1)
			await M.say(me, ["Isso aqui é melhor que churrascaria de rodízio.", "Quem precisa de talher tendo palito?"][randi() % 2])
		_: pass

func _baile() -> void:
	var me := GS.current
	if GS.c(me)["money"] < 10.0:
		await M.say("naldo", "Ingresso é dez conto, meu bem. Flashback não é casa da mãe Joana. Vai fazer um bico e volta!")
		return
	GS.add_money(-10.0, me, "ingresso do baile flashback")
	_sf("baile_feito", true)
	await M.say("naldo", "Larga essa sofrência, povo! Hoje é FLASHBACK! Afasta as mesas que a pista é nossa!")
	var asp: String = {"adilson": "paquera", "tonhao": "marra", "osvaldo": "resenha"}[me]
	var r: Dictionary = await M.run_minigame(load("res://scripts/minigames/danca.gd").new(me, GS.attr(me, asp), "naldo"))
	_inc("st_bailes")
	if r.get("win", false):
		Sfx.play("risada", -4)
		var t := ["O bar inteiro abriu roda. A Dona Cotinha filmou e mandou no grupo da igreja com a legenda 'o capeta dança assim'.",
			"Dois pra lá, dois pra cá e um giro que ninguém entendeu. Aplauso de pé. O Genivaldo chorou de emoção.",
			"Foi tão bonito que o Naldo esqueceu de cantar a de corno. Pela primeira vez em 1987 dias."]
		await M.desfecho("Rei da pista", t[randi() % t.size()], {asp: 18, "moral": 10})
		GS.achieve("Rei do flashback")
		_beber(me)
		GS.toast.emit("Pagaram uma rodada pro rei da pista!", "xp")
	else:
		Sfx.play("meme_trombone", -4)
		var t2 := ["Tropeçou no fio da caixa de som e desligou o baile. Silêncio total. Só o Fiado latiu.",
			"Dançou no tempo de outra música. Ninguém sabe qual. O Naldo trocou pra sofrência de pena."]
		await M.desfecho("Dois pés esquerdos", t2[randi() % t2.size()], {asp: 5, "moral": -3})
	await _acao("dançou flashback no bar")

func _conselho() -> void:
	var x: Array = Variado.CONSELHO[Variado.sorteia("conselho", Variado.CONSELHO.size())]
	await M.say("gumercindo", String(x[0]), String(x[2]))
	await M.desfecho("Sabedoria de galpão", String(x[1]), {"paciencia" if GS.current == "osvaldo" else "moral": 8})
	await _acao("ouviu um conselho de gaúcho")

# ------------------------------------------------------------------ TONHÃO
func _tonhao_cobra_adilson() -> void:
	var dv: int = int(_f("adilson_deve_tonhao", 0))
	var c: int = await M.choose("tonhao", "O magrelo te deve %s do conserto." % GS.brl(dv), [
		{"t": "Cobrar na moral: 'acerta aí, compadre.'", "id": "moral"},
		{"t": "Cobrar com juros de mecânico", "tag": "BOTA PILHA"},
		{"t": "Trocar a dívida por uma gelada", "tag": "HONESTO"},
		{"t": "Deixa pra depois"},
		{"t": "Cobrar em serviço: o magrelo lava a oficina inteira", "tag": "METE O LOUCO"},
	])
	if c == 4:
		if await _check("tonhao", "marra", 0.4, 0.1, "Mete o louco"):
			_sf("adilson_deve_tonhao", int(maxf(0.0, float(dv) - 10.0)))
			await M.desfecho("Oficina brilhando", "O Adilson lavou a oficina com a mangueira e a camisa dele. Achou a chave treze, duas notas de dois e um sanduíche de 2019. Você abateu dez da conta.", {"marra": 12, "moral": 5})
		else:
			Sfx.play("fracasso", -6)
			await M.desfecho("Lavou e molhou tudo", "O Adilson lavou a oficina, a bancada, a nota fiscal e o rádio. A oficina tá limpa e nada mais funciona.", {"marra": 4, "moral": -5})
		c = 3
	match c:
		0:
			var p := minf(float(dv), GS.c("adilson")["money"])
			if p > 0:
				GS.add_money(-p, "adilson"); GS.add_money(p, "tonhao")
				_sf("adilson_deve_tonhao", int(dv - p))
				await M.desfecho("Acerto de compadre", "O Adilson pagou %s em notas amassadas, uma delas com telefone de mulher anotado. Você ligou. Era a mãe dele." % GS.brl(p), {"labia": 10, "honestidade": 5})
				_amz(1)
			else:
				await M.desfecho("Bolso furado", "O Adilson virou os bolsos: dois clipes e um bilhete do jogo do bicho. 'Deu cachorro ontem, quase.'", {"labia": 3})
		1:
			if await _check("tonhao", "marra", 0.3, 0.1, "Marra"):
				var p2 := minf(float(dv) * 1.3, GS.c("adilson")["money"])
				if p2 <= 0.0:
					await M.desfecho("Juros sobre o nada", "Você calculou juros com toda a pompa. O Adilson não tinha um centavo. Agora ele te deve a dívida, os juros e um pedido de desculpas.", {"marra": 5})
					await _acao("tentou cobrar o Adilson")
					return
				GS.add_money(-p2, "adilson"); GS.add_money(p2, "tonhao")
				_sf("adilson_deve_tonhao", maxi(0, int(ceil(dv * 1.3 - p2))))
				await M.desfecho("Juros de oficina", "Trinta por cento de juros 'pela demora'. O Adilson pagou chorando e prometeu nunca mais quebrar o carro. Quebra amanhã.", {"marra": 15, "honestidade": -5})
				_amz(-5)
			else:
				await M.desfecho("Juros recusados", "O Adilson riu: 'juros? tu me deve vinte desde março!'. Ninguém sabe mais quem deve quem.", {"marra": 3, "moral": -3})
				_amz(-2)
		2:
			_sf("adilson_deve_tonhao", 0)
			_pagar("adilson", 9.0, "", "gelada pro Tonhão")
			_inc("st_cervejas")
			_beber("adilson"); _beber("tonhao")
			Sfx.play("risada", -4)
			await M.desfecho("Dívida líquida", "A dívida virou uma gelada. A gelada virou duas. A amizade virou irmandade. A caderneta do Osvaldo virou um romance.", {"honestidade": 10, "moral": 10})
			_amz(8)
		_: return
	await _acao("acertou as contas com o Adilson")

func _tonhao_enrola_adilson() -> void:
	if GS.f("dr_guinchado"):
		await _resgate_guincho("tonhao")
		return
	if int(_f("adilson_deve_tonhao", 0)) > 0 and not _f("dr_pendente"):
		await _tonhao_cobra_adilson()
		return
	if not _f("dr_pendente"):
		await M.say("adilson", "Hoje eu vim só pra visitar. E pra ver se tu não mexeu no meu carro sem eu ver.", "v19_10")
		return
	var opts := [
		{"t": "Tá pronto, só falta montar.", "tag": "BOTA PILHA", "id": "enrola"},
		{"t": "Me empresta vinte pra comprar a peça?", "id": "emprestimo"},
		{"t": "Só faço se tiver uma gelada no meio.", "id": "cerveja"},
		{"t": "Conserto agora. De graça. Porque é tu.", "tag": "HONESTO", "id": "honesto"},
	]
	var fof := _sabe_de("adilson")
	if fof != "": opts.insert(2, {"t": "Faço desconto se o bairro não souber daquela tua história...", "tag": "FOFOCA", "id": "fofoca"})
	var id := await _menu_l("tonhao_enrola", "adilson", "Tonhão, o Del Rey tá %s. Pelo amor de Deus." % _f("dr_defeito"), opts, "__louco")
	match id:
		"enrola":
			Sfx.say("tonhao", "montar")
			if await _check("tonhao", "labia", 0.35, 0.08, "Enrolação"):
				_inc("st_enrolacoes")
				await M.desfecho("Só falta montar (desde 2019)", "O Adilson saiu convencido de que a peça vem 'do Paraguai, via Japão'. E ainda te pagou um café.", {"labia": 15, "honestidade": -10})
				var cafe := minf(3.0, GS.c("adilson")["money"])
				GS.add_money(-cafe, "adilson"); GS.add_money(cafe, "tonhao")
				_amz(-3)
			else:
				await M.desfecho("Enrolação manjada", "O Adilson riu: 'essa é a do ano passado'. Ele sabe as tuas desculpas melhor que você.", {"labia": -5, "moral": -3})
				_amz(-1)
		"emprestimo":
			if GS.c("adilson")["money"] >= 20.0:
				GS.add_money(-20.0, "adilson"); GS.add_money(20.0, "tonhao")
				_inc("tonhao_deve", 20)
				await M.desfecho("Empréstimo pra peça (a peça é gelada)", "O Adilson emprestou. A peça chegou: era uma cerveja e um pastel. O Del Rey continua esperando.", {"labia": 10, "marra": 5, "honestidade": -5})
				_amz(-2)
			else:
				await M.desfecho("Sacou o liso", "O Adilson virou os bolsos: um botão, um ticket de ônibus e esperança. Você acabou emprestando dois pra ele.", {"honestidade": 5})
				var dois := minf(2.0, GS.c("tonhao")["money"])
				GS.add_money(-dois, "tonhao"); GS.add_money(dois, "adilson")
				_amz(4)
		"cerveja":
			_pagar("adilson", 9.0, "", "gelada pro Tonhão")
			_inc("st_cervejas")
			_beber("tonhao")
			var r: Dictionary = await M.run_minigame(Conserto.new("Consertar o Del Rey (%s)" % _f("dr_defeito"), 3, GS.attr("tonhao", "gambiarra")))
			_consertado()
			_amz(5)
			await M.desfecho("Gelada é aditivo", "Uma cerveja depois, o Del Rey ficou pronto. O Adilson pagou a cerveja e ainda agradeceu. Negócio fechado.", {"marra": 10, "gambiarra": 5 + 5 * int(r["score"] >= 3)})
		"honesto":
			var r2: Dictionary = await M.run_minigame(Conserto.new("Consertar o Del Rey (%s)" % _f("dr_defeito"), 3, GS.attr("tonhao", "gambiarra")))
			_consertado()
			_amz(12)
			await M.desfecho("Coração de graxa", "De graça! O Adilson te abraçou sujo de graxa e chorou. Você também chorou, mas disse que era cebola. Não tinha cebola.", {"honestidade": 20, "gambiarra": 5 + 5 * int(r2["score"] >= 3), "moral": 10})
		"fofoca":
			await M.say("tonhao", "Ô Adilson... é verdade que \"%s\"?" % _curta(_fofoca(fof)["t"]))
			await M.say("adilson", "...Tá. Pago trinta e tu esquece isso. Pra sempre.", "v19_11")
			var p30 := minf(30.0, GS.c("adilson")["money"])
			GS.add_money(-p30, "adilson"); GS.add_money(p30, "tonhao")
			_consertado()
			_amz(-8)
			await M.desfecho("Taxa do silêncio", "Trinta reais e um compadre te olhando torto. O Del Rey ficou pronto, mas a amizade ficou na oficina.", {"labia": 15, "marra": 10, "honestidade": -10})
	await _acao("foi cobrar o Del Rey e ouviu a desculpa do dia")

func _cliente_oficina(pid: String) -> void:
	var qual: String = DEFEITO_CLIENTE.get(pid, "um carro")
	var opts := [
		{"t": "Conserto honesto, preço justo.", "tag": "HONESTO", "id": "honesto"},
		{"t": "Volta amanhã que eu vejo com calma.", "tag": "BOTA PILHA", "id": "enrola"},
		{"t": "Ih... é a junta do cabeçote. Coisa cara.", "tag": "METE O LOUCO", "id": "caro"},
	]
	var fof := _sabe_de(pid)
	if fof != "": opts.append({"t": "Cobra o dobro e solta a fofoca no ouvido dele", "tag": "FOFOCA", "id": "fofoca"})
	var furou: bool = DD.pneu_hoje()      # 25/12: dia sim, dia não, é pneu furado na ladeira
	var id := await _menu_l("cliente", pid, ("Tonhão, o carro da minha cunhada furou o pneu ali na ladeira. Faz um precinho?" if furou else "Tonhão, trouxe %s. Faz um precinho?" % qual), opts, "__louco")
	var sexta := 1.5 if int(_f("dia")) == 5 else 1.0
	match id:
		"honesto":
			var r: Dictionary = await DD.pneu(M) if furou else await M.run_minigame(Conserto.new("Consertar %s" % qual, 3, GS.attr("tonhao", "gambiarra")))
			if int(r["score"]) >= 2:
				var ganho: float = (40.0 if r["score"] >= 3 else 25.0) * sexta
				GS.add_money(ganho, "tonhao", "serviço honesto")
				if furou: await M.desfecho("Roda no lugar", "O %s foi embora com um estepe tão careca que dava pra ver o ar de dentro. Agradeceu. Freou na esquina e só parou na outra." % GS.NAMES[pid], {"honestidade": 10, "gambiarra": 15, "moral": 5})
				else: await M.desfecho("Cliente satisfeito", "O %s saiu buzinando e prometeu indicar a oficina. Ele indica pra todo mundo. Inclusive pra quem não tem carro." % GS.NAMES[pid], {"honestidade": 15, "gambiarra": 10, "moral": 5})
			elif furou:
				await M.desfecho("A roda chegou primeiro", "A roda desceu a ladeira, virou a esquina sozinha, deu seta e entrou no quintal da Dona Cotinha. Ela já plantou uma samambaia dentro. O %s foi buscar o resto do carro a pé." % GS.NAMES[pid], {"gambiarra": 4, "moral": -4})
				await _desculpa_tonhao(pid, sexta)
			else:
				await M.say("tonhao", "(O carro tá pior do que chegou. Sobrou um parafuso e faltou uma roda. Hora da desculpa.)")
				await _desculpa_tonhao(pid, sexta)
		"enrola":
			await _desculpa_tonhao(pid, sexta)
		"caro":
			Sfx.say("tonhao", "junta")
			if randf() < 0.55:
				GS.add_money(90.0 * sexta, "tonhao", "junta do cabeçote")
				await M.desfecho("A famosa junta do cabeçote", "O %s pagou noventa por uma peça que o carro nem tem. Você comprou um pastel pra cada um da oficina. A oficina é você e o Fiado." % GS.NAMES[pid], {"marra": 15, "honestidade": -20})
			else:
				Sfx.play("fracasso", -2)
				if pid == "beto": Sfx.say("beto", "picareta")
				await M.desfecho("Pego pela Bira FM", "O %s pesquisou no celular do neto: aquilo nem tem junta. Ligou ao vivo na Bira FM. O bairro inteiro ouviu a palavra 'picareta'." % GS.NAMES[pid], {"honestidade": -10, "moral": -15})
		"fofoca":
			await M.say("tonhao", "...e cá entre nós: \"%s\"" % _curta(_fofoca(fof)["t"]))
			GS.add_money(60.0 * sexta, "tonhao", "serviço com 'sigilo'")
			await M.desfecho("Pacote com sigilo", "O %s pagou sessenta sem reclamar e saiu olhando pros lados. O conserto nem foi feito. Mas o segredo foi muito bem guardado." % GS.NAMES[pid], {"labia": 15, "marra": 15, "honestidade": -10})
	VO.agenda("cliente_bom" if id == "honesto" else "cliente_mau", {"pid": pid})
	_sf("cliente_feito", true)
	M.remove_npc(pid)
	await _acao("atendeu o %s" % GS.NAMES[pid])

## O Tonhão monta a desculpa com 3 cartas (culpado, motivo, prazo). Absurda demais vira lenda.
func _desculpa_tonhao(pid: String, sexta: float) -> void:
	var nome: String = GS.NAMES[pid]
	await M.say(pid, ["E aí, Tonhão? Tá pronto?", "Tonhão, eu vim buscar. Tá pronto, né? NÉ?", "Já é a terceira vez que eu venho, Tonhão."][randi() % 3])
	var r: Dictionary = await M.run_minigame(Desculpa.new(pid, GS.attr("tonhao", "labia")))
	var frase: String = String(r.get("frase", ""))
	var absurdo: int = int(r.get("absurdo", 0))
	if frase != "": await M.say("tonhao", frase)
	if r.get("win", false):
		GS.add_money(10.0 * sexta, "tonhao", "sinal da desculpa")
		if absurdo >= 7:
			_inc("desc_lendas")
			await M.desfecho("Desculpa lendária", "O %s acreditou tanto que foi contar pro bairro. Agora metade da rua acha que %s. A outra metade quer o telefone do Tonhão pra usar a mesma desculpa." % [nome, frase.to_lower().trim_suffix(".")], {"labia": 18, "honestidade": -8, "moral": 3})
		else:
			await M.desfecho("O sinal da enrolação", "O %s deixou dez de sinal e foi embora feliz. Amanhã volta. Depois de amanhã também. É um relacionamento." % nome, {"labia": 15, "honestidade": -10})
	else:
		Sfx.play("fracasso", -2)
		var t := ["O %s pegou o carro do jeito que tava, empurrou até a esquina e levou pro Juvenal da outra rua. O Juvenal é pior que você, mas pelo menos inventa desculpa melhor." % nome,
			"O %s gravou a desculpa no celular e mandou no grupo do bairro. Já virou figurinha. Tem até versão remix do Naldo." % nome,
			"O %s riu na tua cara, chamou o Expedito e deu entrevista. Manchete de amanhã: 'MECÂNICO CULPA %s'." % [nome, frase.get_slice(",", 0).trim_prefix("Foi culpa ").to_upper()]]
		await M.desfecho("Não colou", t[randi() % t.size()], {"labia": -5, "moral": -5})

# ------------------------------------------------------------------ OSVALDO
func _balcao() -> void:
	var r: Dictionary = await M.run_minigame(Balcao.new(GS.attr("osvaldo", "paciencia"), 6, false, String(_f("chato", "")) if not _f("chato_feito") else ""))
	var mult := 1.5 if int(_f("dia")) == 5 else 1.0
	GS.add_money(float(r["money"]) * mult, "osvaldo", "balcão")
	if r["ok"] == r["total"]:
		await M.desfecho("Balcão de ouro", "Ninguém esperou, ninguém reclamou, ninguém pediu fiado. O Osvaldo desconfiou e contou o dinheiro duas vezes.", {"paciencia": 15, "resenha": 10})
	elif r["ok"] >= 3:
		await M.desfecho("Serviço de boteco", "Errou um ou dois pedidos. Ninguém reclamou: quem bebe fiado não tem direito a reclamação.", {"paciencia": 10})
	else:
		Sfx.play("fracasso", -2)
		await M.desfecho("Pediu cerveja, veio torresmo", "Caos total no balcão. O Genivaldo disse que foi a melhor noite da vida dele e deixou gorjeta. Em moedas de outro país.", {"paciencia": -5, "resenha": 10})
	await _acao("tocou o balcão")

func _cobrar(pid: String) -> void:
	var nome: String = DEVEDORES[pid]
	var valor: float = GS.fiado.get(nome, 0.0)
	var opts := [
		{"t": "Na educação: paga o que der.", "id": "edu"},
		{"t": "Paga TUDO agora. Duvido tu ter coragem de não pagar.", "tag": "DUVIDO!", "id": "duvido"},
		{"t": "Ou paga, ou teu nome vai pra Bira FM.", "tag": "BOTA PILHA", "id": "ameaca"},
		{"t": "Deixa pra amanhã.", "id": "amanha"},
	]
	var fof := _sabe_de(pid)
	if fof != "": opts.insert(2, {"t": "Eu sei daquela história... você quer que o bar saiba?", "tag": "FOFOCA", "id": "fofoca"})
	var id := await _menu_l("cobrar", pid, "Ih... o Osvaldo tá vindo com a caderneta.", opts, "__louco")
	var pago := 0.0
	match id:
		"edu":
			if await _check("osvaldo", "negociacao", 0.4, 0.08, "Negociação"):
				pago = snappedf(valor * 0.4, 0.5)
				await M.desfecho("Pagou um pedaço", "%s pagou %s 'pra não perder o costume'. O resto ficou pra 'quando o rolo render'." % [GS.NAMES[pid], GS.brl(pago)], {"negociacao": 10, "paciencia": 5})
			else:
				await M.desfecho("Chorou e não pagou", "%s chorou, contou a vida toda e no fim pediu mais uma. Você quase serviu." % GS.NAMES[pid], {"paciencia": 10, "negociacao": -3})
		"duvido":
			if await _check("osvaldo", "negociacao", 0.2, 0.1, "DUVIDO!"):
				pago = valor
				await M.desfecho("Caderneta zerada", "%s pagou tudo, contando moeda por moeda na frente do bar inteiro. Teve aplauso. Teve choro. Teve gente pedindo fiado pra comemorar." % GS.NAMES[pid], {"negociacao": 20, "pulso": 10})
			else:
				Sfx.play("fracasso", -2)
				await M.desfecho("Duvidou e perdeu", "%s virou os bolsos: um bilhete de jogo do bicho perdido e um sorriso. 'Duvidou? Tá aí.'" % GS.NAMES[pid], {"negociacao": -5, "moral": -3})
		"ameaca":
			if await _check("osvaldo", "pulso", 0.3, 0.1, "Pulso"):
				pago = snappedf(valor * 0.7, 0.5)
				await M.desfecho("O medo da Bira FM", "%s pagou %s na hora. Ninguém aguenta a Bira FM falando do próprio nome. Nem a Bira aguenta." % [GS.NAMES[pid], GS.brl(pago)], {"pulso": 15, "moral": -5})
			else:
				await M.desfecho("Ameaça devolvida", "%s respondeu: 'Manda! Eu ligo e conto da água na pinga'. Empate técnico." % GS.NAMES[pid], {"pulso": 5, "moral": -5})
		"fofoca":
			pago = valor
			Sfx.play("ooh", -4)
			await M.desfecho("O poder da informação", "Você só começou a frase. %s pagou tudo, deixou gorjeta e pediu pra você esquecer o assunto. Você não vai esquecer." % GS.NAMES[pid], {"negociacao": 15, "resenha": 10})
		"amanha":
			await M.desfecho("Fiado só amanhã (de novo)", "A placa do bar diz 'fiado só amanhã'. Você também. O bar inteiro concorda que amanhã é um lugar lindo.", {"paciencia": 10, "negociacao": -5})
	if pago > 0:
		GS.fiado[nome] = maxf(0.0, valor - pago)
		GS.add_money(pago, "osvaldo", "fiado recebido")
		_inc("st_fiado_pago", int(pago))
		if pid == "tonhao" or pid == "adilson": _amz(-2)
	await _acao("cobrou fiado")

func _chato(pid: String) -> void:
	var cena := {
		"naldo": "O Naldo subiu na cadeira e cantou a mesma música de corno pela sétima vez. Tem gente chorando. De raiva.",
		"genivaldo": "O Genivaldo tá separando os amigos: 'esse é amigo de verdade, esse não'. O Fiado foi rebaixado duas vezes. O Fiado pediu socorro.",
		"nelsinho": "O Nelsinho tá vendendo 'relógio importado' de mesa em mesa. Já tentou vender um pro dono do relógio.",
		"gumercindo": "O Gumercindo tá explicando a receita de churrasco pela quarta vez. Agora com desenho no guardanapo.",
	}
	await M.narrate(cena.get(pid, "Alguém tá enchendo o saco."))
	var opts := [
		{"t": "Na moral: 'Tá na hora, campeão.'", "id": "moral"},
		{"t": "Na resenha: piada até ele ir embora rindo", "id": "resenha"},
		{"t": "Na vassoura!", "tag": "METE O LOUCO", "id": "vassoura"},
		{"t": "Cobrar taxa de chato: dez conto pra continuar", "tag": "BOTA PILHA", "id": "taxa"},
	]
	if pid == "genivaldo":
		opts.insert(2, {"t": "Levar o Genivaldo em casa no braço", "id": "casa"})
	var id := await _menu_l("chato", "osvaldo", "Resolver o %s:" % GS.NAMES[pid], opts, "__louco")
	match id:
		"moral":
			if await _check("osvaldo", "paciencia", 0.35, 0.1, "Paciência"):
				await M.desfecho("Saiu na boa", "%s foi embora agradecendo, apertou a mão de todo mundo e voltou pra buscar o boné. Duas vezes." % GS.NAMES[pid], {"paciencia": 15, "moral": 5})
			else:
				await M.desfecho("Voltou mais animado", "%s entendeu 'tá na hora do bis'. Agora tá pior." % GS.NAMES[pid], {"paciencia": 5, "resenha": 5})
		"resenha":
			if await _check("osvaldo", "resenha", 0.35, 0.1, "Resenha"):
				Sfx.play("risada", -2)
				await M.desfecho("Expulso na piada", "Você contou a do papagaio. O bar riu tanto que o %s foi embora com vergonha de não ter entendido." % GS.NAMES[pid], {"resenha": 20, "moral": 5})
			else:
				Sfx.play("tumtss", -2)
				await M.desfecho("Piada de tiozão", "Ninguém riu. Só o %s, que riu tanto que pediu outra cerveja pra comemorar." % GS.NAMES[pid], {"resenha": 5, "paciencia": 5})
		"vassoura":
			Sfx.say("osvaldo", "vassoura")
			if pid == "naldo":   # com o Naldo a vassourada é jogada (minigames/vassourada.gd)
				var rv: Dictionary = await M.run_minigame(load("res://scripts/minigames/vassourada.gd").new())
				if not rv.get("win", false):
					await M.desfecho("Show completo", "O Naldo cantou até o fim, agradeceu a vassoura pela dança e pediu a saideira. O Osvaldo cobrou couvert dele mesmo.", {"pulso": 5, "moral": -5})
					_sf("chato_feito", true)
					await _acao("resolveu o chato do bar")
					return
			else: await CenasLouco.menu(M, "vassoura", true, pid)
			VO.agenda("capacete", {"pid": pid})
			_inc("st_expulsoes")
			await M.desfecho("Vassoura voadora", "%s saiu sem um arranhão e agradecendo. A vassoura não resistiu. Vassoura não tem plano de saúde." % GS.NAMES[pid], {"pulso": 20, "moral": -5})
		"casa":
			var rc: Dictionary = await M.run_minigame(load("res://scripts/minigames/caminho_casa.gd").new("osvaldo"))
			if rc.get("win", false):
				Sfx.play("risada", -4)
				await M.desfecho("Entregue em domicílio", "O Genivaldo chegou inteiro, deitou no capacho e chamou o Osvaldo de 'pai'. No dia seguinte pagou dois dias de fiado 'pela corrida'.", {"paciencia": 15, "moral": 10})
				GS.fiado["Genivaldo 51"] = maxf(0.0, GS.fiado.get("Genivaldo 51", 0.0) - 10.0)
				GS.achieve("Uber de pobre")
			else:
				Sfx.play("meme_trombone", -4)
				await M.desfecho("Dormiu no caminho", "O Genivaldo dormiu abraçado num cone da prefeitura. O Bira FM noticiou às seis da manhã: 'cone ganha namorado'.", {"paciencia": 5, "moral": -3})
		"taxa":
			GS.add_money(10.0, "osvaldo", "taxa de chato")
			await M.desfecho("Taxa de chato", "%s pagou feliz e agora se sente um artista contratado. Vai cantar até de manhã. Pelo menos tá pago." % GS.NAMES[pid], {"negociacao": 15, "paciencia": -5})
	_sf("chato_feito", true)
	await _acao("resolveu o chato do bar")

func _futebol() -> void:
	if _f("futebol_feito"):
		await M.say("osvaldo", "O jogo já acabou. Agora tão passando os melhores momentos dos piores momentos.", "v19_06")
		return
	var c: int = await M.choose("osvaldo", "Na TV: ATLÉTICO PINDURA x ESPORTE CLUBE SAIDEIRA. O bar rachou no meio.", [
		{"t": "Torcer pro Atlético Pindura"},
		{"t": "Torcer pro Esporte Clube Saideira"},
		{"t": "Aqui eu torço pro bar: quem gritar, paga uma.", "tag": "BOTA PILHA"},
		{"t": "Apostar a rodada com o bar inteiro", "tag": "METE O LOUCO"},
	])
	# INTERVALO: o bar inteiro corre pro balcão ao mesmo tempo
	await M.say("osvaldo", "Apitou o intervalo! Lá vem a manada...")
	var rr: Dictionary = await M.run_minigame(Balcao.new(GS.attr("osvaldo", "paciencia"), 8, true, String(_f("chato", ""))))
	GS.add_money(float(rr["money"]), "osvaldo", "intervalo do jogo")
	if int(rr["ok"]) >= int(rr["total"]) - 1: GS.toast.emit("Intervalo dominado: ninguém ficou sem beber!", "xp")
	var res := randi() % 3   # 0 Várzea, 1 Fiado, 2 empate
	var placar: String = ["Pindura 2 x 1 Saideira", "Saideira 3 x 2 Pindura, gol de bunda no último minuto", "0 x 0 e três expulsões"][res]
	Sfx.play("ooh", -4)
	match c:
		0, 1:
			if c == res:
				GS.add_money(25.0, "osvaldo", "bar cheio comemorando")
				Sfx.play("risada", -2)
				await M.desfecho("Deu o seu time", "%s. Metade do bar comemorou pagando cerveja. A outra metade bebeu pra esquecer. O caixa agradece aos dois lados." % placar, {"resenha": 15, "moral": 5})
			else:
				await M.desfecho("Seu time perdeu", "%s. Você passou o resto da noite ouvindo zoeira e servindo quem zoava. Profissionalismo é isso." % placar, {"paciencia": 15, "resenha": 5})
		2:
			GS.add_money(20.0, "osvaldo", "taxa do grito")
			await M.desfecho("Neutro e milionário", "%s. Gritaram 63 vezes. Você cobrou 20. A matemática do boteco é generosa." % placar, {"negociacao": 15, "resenha": 10})
		3:
			if randf() < 0.5:
				GS.add_money(40.0, "osvaldo", "aposta da rodada")
				await M.desfecho("O bar pagou a rodada", "%s. O bar inteiro pagou a rodada pro dono do bar. Um momento histórico, que ninguém entendeu." % placar, {"resenha": 20, "negociacao": 10})
			else:
				_pagar("osvaldo", 40.0, "", "rodada perdida")
				Sfx.play("fracasso", -2)
				await M.desfecho("Rodada por conta da casa", "%s. Você perdeu e pagou a rodada. O Genivaldo pediu dupla. A casa é sua, o prejuízo também." % placar, {"resenha": 10, "moral": 5, "negociacao": -10})
	_sf("futebol_feito", true)
	await _acao("viu o jogo com o bar")

func _politica() -> void:
	await M.narrate("O Gumercindo e o Seu Firmino discutem o Prefeito Zé Promessa: asfalto prometido há doze anos e uma ponte sobre um rio que secou em 1990.")
	await M.say("gumercindo", "Bah, o homem é um visionário! Ponte primeiro, rio depois!", "x30")
	await M.say("firmino", "Visionário, sô? Ele prometeu poste e entregou foi o retrato do poste!")
	var c: int = await M.choose("osvaldo", "O bar inteiro olha pra você.", [
		{"t": "Aqui não se fala de política, se fala de cerveja!"},
		{"t": "Botar pilha nos dois", "tag": "BOTA PILHA"},
		{"t": "Lançar candidatura: OSVALDO PREFEITO! Fiado zero e cerveja gelada!", "tag": "METE O LOUCO"},
	])
	match c:
		0:
			await M.desfecho("Paz no boteco", "Os dois brindaram. Cinco minutos depois estavam discutindo de novo, mas agora sobre futebol. Progresso.", {"paciencia": 15, "resenha": 5})
		1:
			Sfx.play("ooh", -2)
			await M.say("gumercindo", "Mas bah, tchê! Repete isso aqui fora, vivente, que eu te ensino o que é um bagual!")
			await M.say("firmino", "Fora é longe, sô! Repito aqui dentro mesmo, uai!")
			var ra: Dictionary = await M.run_minigame(Apartar.new("gumercindo", "firmino", GS.attr("osvaldo", "pulso")))
			if ra.get("win", false):
				await M.desfecho("Debate apartado", "Você botou pilha, eles partiram pra cima e você mesmo apartou. Os dois saíram abraçados xingando o Prefeito juntos. Política une.", {"resenha": 20, "pulso": 10})
			else:
				_pagar("osvaldo", 12.0, "", "copo quebrado")
				await M.desfecho("Debate acalorado", "Quebraram um copo, uma cadeira e a amizade de 40 anos. A amizade voltou em 10 minutos. O copo não.%s" % (" E o Osvaldo levou um tapa de brinde." if int(ra.get("levou", 0)) > 0 else ""), {"resenha": 20, "moral": -5})
		2:
			Sfx.say("osvaldo", "prefeito")
			Sfx.play("risada", -6)
			_sf("candidato", true)
			await M.desfecho("Osvaldo 2028", "O Bira já anunciou a candidatura. Slogan: 'Fiado zero, cerveja gelada'. O Genivaldo é o vice. Ninguém perguntou ao Genivaldo.", {"resenha": 15, "moral": 15, "pulso": 5})
	_sf("politica_feita", true)
	await _acao("apartou a discussão de política")

# ================================================================== FINAL DA SEMANA
## Domingo à noite, lata quase lá: a última decisão da semana é esvaziar os bolsos ou não.
func _vaquinha_final() -> void:
	var falta: float = DP.falta()
	if falta <= 0.0 or falta > 40.0: return   # só quando tá quase: a semana ainda tem que ter sido trabalhada
	var bolsos := 0.0
	for pid in ORDER: bolsos += maxf(0.0, float(GS.c(pid)["money"]))
	if bolsos < 1.0: return
	await M.narrate("Domingo, quinze pras oito. O Beto já tá estacionando. A lata tá na mesa: faltam %s. Os três se olham. Depois olham pros próprios bolsos." % GS.brl(falta))
	var da: bool = bolsos >= falta
	var id := await _menu("osvaldo", "Faltam %s na lata. Os três juntos têm %s no bolso." % [GS.brl(falta), GS.brl(bolsos)], [
		{"t": "Vaquinha! Todo mundo vira o bolso na lata" + ("" if da else " (não fecha, mas chega perto)"), "id": "sim", "tag": "SALVE O BAR"},
		{"t": "Cada um com o seu. O que tá na lata é o que tem.", "id": "nao"}])
	if id != "sim":
		await M.say("osvaldo", "Então é isso. Que o Beto conte devagar.")
		return
	var resta: float = falta
	var ordem: Array = ORDER.duplicate()
	ordem.sort_custom(func(a, b): return float(GS.c(a)["money"]) > float(GS.c(b)["money"]))
	for pid in ordem:
		var v: float = minf(resta, maxf(0.0, float(GS.c(pid)["money"])))
		if v <= 0.0: continue
		_lata_add(pid, v); resta -= v
	if DP.salvo():
		await M.desfecho("Vaquinha do último minuto", "Nota amassada, moeda de dez centavos e um vale-transporte que o Beto não aceitou. Mas fechou. O Fiado latiu na hora certa pela primeira vez na vida.", {"moral": 12}, "salve o bar", "osvaldo")
	else:
		await M.desfecho("Faltou pouco", "Viraram os bolsos, o forro do sofá e a caixinha do Naldo. Ainda faltaram %s. O bairro viu o esforço. O Beto também, e fingiu que não." % GS.brl(DP.falta()), {"moral": 6}, "salve o bar", "osvaldo")

## A fofoca do Seu Dirceu vale no domingo: lembrar o Beto da ex-sogra rende um "desconto de silêncio".
func _fofoca_final() -> void:
	var falta: float = DP.falta()
	if falta <= 0.0: return
	if GS.f("fofoca_beto", false) and not GS.f("fofoca_usada", false):
		GS.setf("fofoca_usada", true)
		var u := await _menu("osvaldo", "O Beto chegou com a calculadora na mão. Faltam %s. Você lembra da fofoca que o Seu Dirceu te contou." % GS.brl(falta), [
			{"t": "Perguntar alto se a ex-sogra dele já recebeu a pensão", "id": "fof", "tag": "FOFOCA DO DIRCEU"},
			{"t": "Deixar quieto. Fofoca é coisa feia.", "id": "nao"}])
		if u == "fof":
			var desc: float = minf(falta, 40.0)
			_sf("lata_bar", DP.lata() + desc)
			Sfx.play("risada", -4)
			await M.desfecho("Desconto de silêncio", "O Beto ficou da cor do letreiro. Olhou pros lados, baixou a voz e deu %s de 'desconto de boa vizinhança'. O Seu Dirceu, lá da janela, fez joinha. Aposentado não fofoca, aposentado informa." % GS.brl(desc), {"moral": 4})

func _final() -> void:
	GS.step = "fim_semana"
	M.state = "busy"
	await M.go_map("bar", "porta", false, false)
	M.state = "busy"
	await M.fade_in()
	await FilaLata.cena(self, M)     # sete e meia: o bairro, conforme o que você fez
	await _vaquinha_final()          # quinze pras oito
	await _fofoca_final()            # o Beto chegando
	var bar_salvo := DP.salvo()
	var adf: float = GS.fiado.get("Adilson", 0.0)
	var moral := 0
	for pid in ORDER: moral += int(GS.chars[pid]["asp"].get("moral", 0))
	# Cada final tem uma "pontuação"; vence a maior que passar de 1.0. Senão, final comum.
	var cand := {
		"LENDA DO BAIRRO": (GS.nivel_da_fama(GS.fama - int(GS.f("ng_fama0", 0))) / 7.0) * (1.0 if amizade() >= 70 else 0.8),
		"CENTRAL DE NOTÍCIAS": fofoca_pts() / 150.0,
		"IRMÃOS DE GRAXA": amizade() / 88.0,
		"CPF EM RECUPERAÇÃO": adf / 220.0,
		"OSVALDO PREFEITO": (1.05 if GS.f("candidato") and GS.attr("osvaldo", "resenha") >= 4 else 0.0),
		"MAL FALADO OFICIAL": (1.02 if moral < 90 else 0.0),
	}
	var nome := "MAIS UM DOMINGO NO BAIRRO"; var best := 1.0
	for k in cand:
		if float(cand[k]) >= best:
			best = float(cand[k]); nome = k
	var nome_sem_despejo := nome
	var FINAIS := {
		"LENDA DO BAIRRO": ["Festa surpresa no bar: os três ganham a placa 'Patrimônio Imaterial do Bairro'. A placa foi paga no fiado.", "res://assets/endings/desfecho_seis_meses.jpg"],
		"CENTRAL DE NOTÍCIAS": ["A Bira FM te contrata como 'correspondente especial'. Salário: fiado liberado. Metade do bairro não fala mais com você. A outra metade só fala com você.", "res://assets/endings/desfecho_dedicatoria.jpg"],
		"IRMÃOS DE GRAXA": ["Adilson e Tonhão abrem juntos a 'Oficina & Uber Deus Dará'. Primeiro cliente: o Seu Firmino. Primeira briga: quem paga a gelada.", "res://assets/endings/desfecho_freezer.jpg"],
		"CPF EM RECUPERAÇÃO": ["Com o fiado todo pendurado, o Adilson tenta fugir de Del Rey. Não pega. Foge de ônibus. Na parede do bar: 'Procura-se: devedor simpático'.", "res://assets/endings/desfecho_caramelo.jpg"],
		"OSVALDO PREFEITO": ["A candidatura de brincadeira assustou o Prefeito Zé Promessa: ele tapou o buraco da esquina. O 'fiado zero' durou dez minutos.", "res://assets/endings/desfecho_show_cobranca.jpg"],
		"MAL FALADO OFICIAL": ["O bairro faz um abaixo-assinado contra vocês três. Tem 47 assinaturas. 30 são do Nelsinho com letras diferentes. Mesmo assim, ninguém deixa de ir no bar.", "res://assets/endings/desfecho_procissao.jpg"],
		"BETO CELULARES & CAPINHAS": [DP.FINAL_DESPEJO, "res://assets/endings/desfecho_procissao.jpg"],
		"MAIS UM DOMINGO NO BAIRRO": ["Ninguém ficou rico, ninguém foi preso, o Del Rey funciona às terças. O bar fecha às duas, reabre às duas e cinco. O bairro segue lindo.", "res://assets/endings/desfecho_truco_vitoria.jpg"],
	}
	_sf("final_nome", nome)
	# NOITE DA LATA: o confronto com o Beto (e o bigode) decide se o bar fica
	bar_salvo = await NL.noite(self, M)
	M.cam_alvo = Vector2.INF
	nome = nome_sem_despejo if bar_salvo else "BETO CELULARES & CAPINHAS"
	var secreto: bool = GS.f("dono_bairro", false)
	if secreto: nome = CARA.FINAL; FINAIS[nome] = [CARA.TEXTO_FINAL, "res://assets/endings/desfecho_dono_do_bairro.jpg"]
	var txt: String = FINAIS[nome][0]
	var art: String = FINAIS[nome][1]
	# artes próprias dos finais (lote 02), quando existirem
	var proprio: String = {"CPF EM RECUPERAÇÃO": "res://assets/endings/desfecho_final_cpf.jpg", "LENDA DO BAIRRO": "res://assets/endings/desfecho_final_lenda.jpg",
		"OSVALDO PREFEITO": "res://assets/endings/desfecho_osvaldo_2028.jpg", "IRMÃOS DE GRAXA": "res://assets/endings/desfecho_coracao_graxa.jpg",
		"CENTRAL DE NOTÍCIAS": "res://assets/endings/desfecho_furo_reportagem.jpg",
		"BETO CELULARES & CAPINHAS": "res://assets/endings/desfecho_beto_capinhas.jpg"}.get(nome, "")
	if proprio != "" and ResourceLoader.exists(proprio): art = proprio
	_sf("final_nome", nome)
	_sf("bar_salvo", bar_salvo)
	# a fala do Beto termina antes do narrador ler o final (mesmo canal de voz: um cortava o outro)
	if not secreto: Sfx.say("beto", "fica" if bar_salvo else "capinhas")
	Sfx.play("vitoria", -2)
	if not M.auto and Sfx.voice and Sfx.voice.playing and Sfx.voice.stream: await M.wait(minf(6.0, Sfx.voice.stream.get_length() + 0.3))
	M.DESFECHO_ART_EXTRA[nome] = art
	await M.desfecho(nome, txt, {}, "final da semana", "adilson")
	await NL.epilogos(self, M)
	await Jornal.mostra(M, 7, true)
	await MO.caderneta_tela(M)
	CARA.terminou()
	GS.save_game()
	M.menus.open_ending(_linhas_final(), "FIM DA SEMANA")

func _plural(n: int, um: String, varios: String) -> String:
	return "%d %s" % [n, um if n == 1 else varios]

## O que o jogador não viu nesta semana (até 3 pistas, sem entregar o segredo): motivo pra jogar de novo.
func _ficou_pra_proxima() -> Array:
	var L := []
	if NL.pistas() < 2: L.append("O Firmino e o Genivaldo sabem uma coisa sobre o Beto. Ninguém terminou de perguntar.")
	if not _f("brasilia_firmino", false) and NL.pistas() >= 2: L.append("Você sabia da Brasília e guardou o segredo na hora errada.")
	if CA.nivel() < CA.max_nivel(): L.append("A casa do Adilson parou no nível %d de %d. O Vardeci diz que tá quase." % [CA.nivel(), CA.max_nivel()])
	if not _f("sandra_ok", false): L.append("A Sandra Furacão dançou com outro. A vassoura ainda pergunta por você.")
	if not _f("bike_socio", false): L.append("Dava pra terminar o domingo dono de uma firma de entregas. Com processo e tudo.")
	if not _f("candidato", false): L.append("O Osvaldo podia ter virado candidato. O bairro tava bêbado o suficiente.")
	if int(_f("desc_lendas", 0)) == 0: L.append("O Tonhão ainda não inventou uma desculpa lendária.")
	if TR.res("campeonato") == "": L.append("O campeonato de dança do Bira ficou sem você. Tem gente aliviada.")
	if L.size() > 3:
		var out := []
		for i in 3: out.append(L.pop_at(randi() % L.size()))
		return out
	return L

func _linhas_final() -> Array:
	var adf: float = GS.fiado.get("Adilson", 0.0)
	var lines := []
	lines.append("FINAL: " + String(_f("final_nome", "")))
	if not GS.demo_jogo and CARA.recado() != "": lines.append(CARA.recado())
	var falta := _ficou_pra_proxima()
	if falta.size() > 0:
		lines.append("FICOU PRA PRÓXIMA SEMANA:")
		for x in falta: lines.append("   • " + String(x))
	lines.append(" ")
	lines.append(ARCO.linha_final())
	lines.append(CT.linha_final())
	lines.append(VN.linha_final())
	lines.append(MO.linha_final())
	for pid in ORDER:
		if MO.apelido(pid) != "": lines.append("Apelido do bairro: %s" % MO.nome_com_apelido(pid))
	lines.append("Salve o bar: %s (%s de %s)" % ["BAR SALVO" if _f("bar_salvo", false) else "DESPEJADOS", GS.brl(DP.lata()), GS.brl(DP.META)])
	lines.append(MT.linha_final())
	lines.append("Bigode do Osvaldo: %s • Desculpas lendárias do Tonhão: %d • Dominós derrubados: %d" % ["RASPADO" if _f("bigode_raspado", false) else "intacto", int(_f("desc_lendas", 0)), int(_f("dom_feitos", 0))])
	lines.append("Amizade Adilson & Tonhão: %s (%d)" % [amizade_titulo(), amizade()])
	lines.append("Fofoca: %s (%d pontos)" % [fofoca_titulo_de(fofoca_pts()), fofoca_pts()])
	lines.append("Apostas: %s, %s • Fofocas espalhadas: %d (mentiras: %d)" % [_plural(int(_f("st_apostas_g")), "ganha", "ganhas"), _plural(int(_f("st_apostas_p")), "perdida", "perdidas"), int(_f("st_fofocas")), int(_f("st_mentiras"))])
	lines.append("Fugas do bar: %d • Expulsões na vassoura: %d • Geladas pagas pro Tonhão: %d" % [int(_f("st_fugas")), int(_f("st_expulsoes")), int(_f("st_cervejas"))])
	lines.append("Fiado do Adilson: %s • Fiado recebido pelo Osvaldo: %s" % [GS.brl(adf), GS.brl(float(_f("st_fiado_pago")))])
	return lines

## Linhas curtas e verdadeiras para o cartão "EU VIREI" (só dados reais da partida).
func stats_share() -> Array:
	var L := []
	L.append("%s • %s" % [_plural(int(_f("st_apostas_g")), "aposta ganha", "apostas ganhas"), _plural(int(_f("st_apostas_p")), "perdida", "perdidas")])
	var mt: int = int(_f("st_mentiras"))
	L.append("%s (%s)" % [_plural(int(_f("st_fofocas")), "fofoca espalhada", "fofocas espalhadas"), "nenhuma mentira" if mt == 0 else ("1 era mentira" if mt == 1 else "%d eram mentira" % mt)])
	L.append("Fiado do Adilson: %s" % GS.brl(GS.fiado.get("Adilson", 0.0)))
	L.append("Adilson & Tonhão: %s" % amizade_titulo())
	return L


# ================================================================== LATINHAS, JURANDIR E FERRO-VELHO (ver catacao.gd)
func extra_spots(map: String) -> Array:
	return CT.spots() if map == "rua" else []

func _catar(i: int) -> void:
	var r: Array = CT.na_rua().duplicate()
	r.erase(i); r.erase(float(i))
	_sf("latas_rua", r)
	_inc("latas"); _inc("latas_total")
	Sfx.play("garrafa", -8)
	for c in M.map_data["ysort"].get_children():
		if c.name == "lata_%d" % i: c.queue_free()
	var sorte := randf()
	var faltam := CT.PECAS.filter(func(p): return not (p["id"] in CT.pecas()))
	if sorte < 0.04:
		await _ouvir("", 2, false)
	elif sorte < 0.14:
		await _ouvir("", 1, false)
	elif sorte < 0.26 and not faltam.is_empty():
		var p: Dictionary = faltam[randi() % faltam.size()]
		var pc: Array = CT.pecas().duplicate(); pc.append(p["id"]); _sf("dr_pecas", pc)
		Sfx.play("vitoria", -6)
		await M.desfecho("Achado no lixo!", "No meio das latinhas: %s. %s Agora é: %s." % [p["n"], p["d"], CT.titulo_dr()], {"coragem": 4}, "", "adilson")
	else:
		GS.toast.emit("+1 latinha (%d). Vende no ferro-velho do galpão." % CT.latas(), "xp")
	if _f("jura_aviso", 0) > 0:
		GS.toast.emit("O Jurandir passou mais cedo e levou %d latinhas!" % int(_f("jura_aviso")), "loss")
		_sf("jura_aviso", 0)
	M.refresh_objective()

func _ferrovelho() -> void:
	var me := GS.current
	var valor: float = CT.latas() * CT.PRECO_LATA * (1.5 if int(_f("dia")) == 5 else 1.0)
	var opts := []
	if CT.latas() > 0: opts.append({"t": "Vender %d latinhas (%s)" % [CT.latas(), GS.brl(valor)], "id": "vender"})
	var faltam := CT.PECAS.filter(func(p): return not (p["id"] in CT.pecas()))
	for p in faltam.slice(0, 2):
		opts.append({"t": "%s (%s)" % [p["n"], GS.brl(p["p"])], "id": p["id"], "tag": "DEL REY"})
	opts.append({"t": "Só olhando, tchê.", "id": "nada"})
	var id := await _menu_l("ferro", "gumercindo", "Bah! Ferro-velho do Galpão: compro lata, vendo peça e dou conselho. O conselho é de graça porque ninguém quer.", opts)
	if id == "nada": return
	if id == "vender":
		GS.add_money(valor, me, "latinhas")
		_sf("latas", 0)
		Sfx.play("moedas", -4)
		await M.desfecho("Dinheiro de lata", "%s em latinha amassada. O Gumercindo pesou com o pé na balança. Você fingiu que não viu. Os dois saíram felizes." % GS.brl(valor), {"labia": 4}, "", me)
		return
	var p: Dictionary = CT.peca(id)
	if not await _pagar(me, float(p["p"]), "", "peça do Del Rey"): return
	var pc: Array = CT.pecas().duplicate(); pc.append(id); _sf("dr_pecas", pc)
	Sfx.play("vitoria", -6)
	await M.desfecho("Peça nova no Del Rey", "%s. %s Agora é: %s." % [p["n"], p["d"], CT.titulo_dr()], {"paquera": 6, "moral": 3}, "", me)
	if CT.n_pecas() == CT.PECAS.size(): GS.achieve("Del Rey lenda sobre rodas")

func _jurandir() -> void:
	var me := GS.current
	var oi := ["Opa! Bom dia, concorrência! Lata que eu vi primeiro é minha. E eu vi todas.",
		"Ó o doutor da latinha aí! Sabia que eu cato nesse bairro desde que o Del Rey era zero?",
		"Fala, patrão! Quer saber o segredo da latinha? Acordar antes do bêbado e depois do padeiro."]
	var oj := randi() % oi.size()
	await M.say("jurandir", oi[oj], "oi%d" % oj)
	var opts := []
	if me == "adilson" and not _f("jura_trato", false):
		opts.append({"t": "Pagar um pastel e fechar trato por hoje (R$ 6)", "id": "trato"})
		opts.append({"t": "Disputar o ponto no papo", "id": "papo", "tag": "DUVIDO!"})
	if not _f("jura_lenda_%d" % int(_f("dia")), false):
		opts.append({"t": "Tu vê tudo de madrugada, né? Conta uma (R$ 10)", "id": "lenda", "tag": "LENDÁRIA"})
	opts.append({"t": "Só dando bom dia.", "id": "nada"})
	Sfx.say("jurandir", "menu")
	var id := await _menu_l("jurandir", "jurandir", "Vai querer o quê? Sociedade, briga ou notícia? Notícia é mais caro.", opts)
	match id:
		"trato":
			if not await _pagar(me, 6.0, "", "pastel do Jurandir"): return
			_sf("jura_trato", true)
			await M.say("jurandir", "Pastel de queijo? Homem de visão! Hoje a rua é tua. Amanhã a gente volta a ser inimigo, que amizade longa estraga o negócio.", "trato")
			await M.desfecho("Trégua da latinha", "Hoje o Jurandir não cata na tua frente. Ele ficou no banco da praça comendo pastel e narrando tua catação igual jogo de futebol.", {"moral": 6, "labia": 4}, "", me)
		"papo":
			if await _check(me, "labia", 0.3, 0.1, "Disputa de ponto"):
				_inc("latas", 3); _inc("latas_total", 3)
				await M.desfecho("Ponto conquistado", "Você falou em 'livre concorrência'. O Jurandir não entendeu, ficou com medo de ser palavrão e te deu três latinhas pra você ir embora.", {"labia": 10}, "", me)
			else:
				var perde := mini(CT.latas(), 2)
				_inc("latas", -perde)
				Sfx.play("fracasso", -4)
				await M.desfecho("Perdeu pro profissional", "O Jurandir respondeu com quarenta anos de argumento de calçada. Você saiu com %d latinhas a menos e uma aula de economia." % perde, {"labia": 3, "moral": -3}, "", me)
			await _acao("disputou latinha com o Jurandir")
		"lenda":
			if not await _pagar(me, 10.0, "", "notícia do Jurandir"): return
			_sf("jura_lenda_%d" % int(_f("dia")), true)
			await _ouvir("jurandir", 2)
		_: pass


# ================================================================== VENDINHA DO DICO E PREFEITO ZÉ PROMESSA (ver vendinha.gd)
func _asp_papo(me: String) -> String: return "resenha" if me == "osvaldo" else "labia"

func _vendinha() -> void:
	var me := GS.current
	if ResourceLoader.exists(VN.BG): _fundo_cena(VN.BG)
	await M.say("dico", VN.OI_DICO.get(me, VN.OI_DICO["adilson"]), "oi_" + (me if VN.OI_DICO.has(me) else "adilson"))
	var opts := [{"t": "Pão com mortadela (R$ 4)", "id": "pao"}]
	var ck: Dictionary = CA.opcao_vendinha()
	if not ck.is_empty(): opts.append(ck)
	if VN.balas() >= 6: opts.append({"t": "Trocar 6 balas por uma fofoca do caderno do fiado", "id": "balas", "tag": "BOMBA"})
	var p := VN.passo()
	var hoje: bool = int(_f("vend_dia", 0)) == int(_f("dia"))
	if p < 3 and not hoje:
		opts.append({"t": ["O Zizico tá nervoso: 'vem fiscal aí!'", "O Zizico quer ajuda com o estoque 'maturado'", "O Prefeito quer derrubar a vendinha!"][p] + TR.trava("zizico"), "id": "enredo", "tag": "MISSÃO", "disabled": not TR.livre("zizico")})
	opts.append({"t": "Só olhando, Zizico.", "id": "nada"})
	Sfx.say("dico", "menu")
	var id := await _menu_l("vendinha", "dico", "Vai levar o quê, macho? Fiado eu anoto, mas anoto com caneta.", opts)
	match id:
		"pao":
			if await _pagar(me, 4.0, "", "pão com mortadela"):
				_comer(me)
				_inc("balas", 2)
				await M.say("dico", "Troco eu não tenho, macho. Leva duas balas. Bala é dinheiro que adoça. (Balas: %d)" % VN.balas())
		"casa_kit":
			await CA.compra_kit(self, M)
		"balas":
			_inc("balas", -6)
			await M.say("dico", "Égua! Seis balas! Isso aqui é moeda forte. Chega aqui, que quem compra fiado conta a vida toda...")
			await _ouvir("dico", 1)
		"enredo":
			await TR.eco(M, "zizico")
			if VN.passo() >= 2: TR.marca("zizico", true)
			_sf("vend_dia", int(_f("dia")))
			match p:
				0: await _vend_balanca(me)
				1: await _vend_vencido(me)
				2: await _vend_praca(me)
			_sf("vend_passo", p + 1)
			_fundo_fora()
			await _acao("ajudou (ou não) o Zizico na vendinha")
			return
		_:
			var si: int = randi() % VN.DICO_SOLTO.size()
			await M.say("dico", VN.DICO_SOLTO[si], "s%d" % si)
	_fundo_fora()

func _vend_balanca(me: String) -> void:
	await M.say("dico", "Égua, macho, me ajuda! Vem aí o fiscal da prefeitura conferir a balança. E a minha balança... ela tem personalidade. Cobra cem grama de gorjeta.", "fiscal")
	var c: int = await M.choose(me, "O fiscal tá descendo a rua de prancheta. O que fazer?", [
		{"t": "Segurar o fiscal no papo até ele esquecer o que veio fazer", "tag": "DUVIDO!"},
		{"t": "Trocar a balança pela do Cícero do espetinho, rapidinho", "tag": "METE O LOUCO"},
		{"t": "Deixa o fiscal ver. Balança que rouba tem que cair."},
	])
	match c:
		0:
			if await _check(me, _asp_papo(me), 0.4, 0.1, "Papo no fiscal"):
				GS.add_money(10.0, me, "gratidão do Zizico")
				await M.desfecho("Fiscal sem prancheta", "Você falou de futebol, de sogra e do preço do açaí. O fiscal foi embora feliz e esqueceu a prancheta no balcão. O Zizico já tá vendendo a prancheta.", {_asp_papo(me): 12, "moral": 3}, "", me)
			else:
				Sfx.play("fracasso", -4)
				await M.desfecho("Multado junto", "O fiscal não quis papo, pesou um quilo de feijão e deu um e cem. Multou o Zizico e te anotou como 'cúmplice de balança'.", {_asp_papo(me): 3, "moral": -6}, "", me)
		1:
			if randf() < 0.55:
				GS.add_money(10.0, me, "gratidão do Zizico")
				Sfx.play("risada", -4)
				await M.desfecho("Balança emprestada", "O fiscal aprovou a balança. Só achou estranho o cheiro de churrasco e um espetinho preso no prato. O Cícero cobrou aluguel em mortadela.", {"coragem": 12, "moral": -2}, "", me)
			else:
				Sfx.play("tombo", -4)
				await M.desfecho("Duas balanças, um flagrante", "Você tropeçou na porta com uma balança em cada braço, bem na frente do fiscal. Ele multou a vendinha, o espetinho e quase multou você por excesso de peso.", {"coragem": 5, "moral": -8}, "", me)
		_:
			_inc("balas", 3)
			await M.desfecho("Justiça de cem grama", "O fiscal lacrou a balança. O Zizico chorou, depois passou a pesar tudo 'no olho'. O olho dele rouba duzentas grama. Ele te pagou a honestidade com três balas.", {"moral": 10}, "", me)

func _vend_vencido(me: String) -> void:
	await M.say("dico", "Macho, tenho um estoque que tá... maturado. Iogurte de dois mil e dezenove, biscoito da Copa de catorze. Me ajuda a desovar isso, bora?", "estoque")
	var c: int = await M.choose(me, "O que fazer com o estoque 'maturado' do Zizico?", [
		{"t": "Vender na praça como 'edição de colecionador'", "tag": "METE O LOUCO"},
		{"t": "Convencer o Zizico a jogar fora"},
		{"t": "Oferecer pro Fiado, que come qualquer coisa"},
	])
	match c:
		0:
			if await _check(me, _asp_papo(me), 0.35, 0.1, "Vendedor de relíquia"):
				GS.add_money(15.0, me, "comissão do 'vintage'")
				Sfx.play("moedas", -4)
				await M.desfecho("Biscoito de colecionador", "Você vendeu o biscoito da Copa de 2014 como 'relíquia do sete a um'. O Gumercindo comprou dois pra chorar em casa. Comissão no bolso.", {_asp_papo(me): 14, "moral": -4}, "", me)
			else:
				Sfx.play("fracasso", -4)
				await M.desfecho("O iogurte se mexeu", "No meio da venda, o iogurte de 2019 se mexeu sozinho dentro do pote. A fila correu. O Expedito já tá fazendo plantão: 'CRIATURA NA VENDINHA'.", {_asp_papo(me): 4, "moral": -8}, "", me)
		1:
			await M.say("dico", "Jogar fora? Égua, tu tá doido, é? ...Tá. Mas eu vou fazer um velório.", "velorio")
			await M.desfecho("Velório do iogurte", "O Zizico enterrou o estoque no quintal com vela e discurso. O Naldo cantou uma de despedida. Foi o enterro mais bonito do bairro esse ano.", {"moral": 10, "paciencia" if me == "osvaldo" else "coragem": 5}, "", me)
		_:
			Sfx.play("latido", -4)
			await M.desfecho("Até o Fiado recusou", "O Fiado cheirou o iogurte, olhou pra você com decepção e foi comer do lixo, que tava mais novo. O Zizico ficou ofendido. Com o cachorro.", {"moral": 4}, "", me)

func _vend_praca(me: String) -> void:
	await M.say("dico", "Égua, macho do céu! O Prefeito Zé Promessa quer derrubar a vendinha pra inaugurar a Praça Zé Promessa. Inaugurar! Ele nem vai construir, só quer cortar a fita!", "praca")
	var sabe: bool = known().has("prefeito_ponte")
	var opts := [
		{"t": "Abaixo-assinado no bar: a vendinha fica!"},
		{"t": "Virar 'assessor de inauguração' do Prefeito (R$ 25)", "tag": "VENDIDO"},
		{"t": "Mandar o Prefeito inaugurar a própria vendinha", "tag": "METE O LOUCO"},
	]
	if sabe: opts.insert(0, {"t": "Lembrar o Prefeito da ponte que não existe", "tag": "LENDÁRIA"})
	var c: int = await M.choose(me, "A fita de inauguração já tá esticada na porta da vendinha. E agora?", opts)
	if sabe:
		if c == 0:
			_sf("vend_final", "salva")
			Sfx.play("vitoria", -4)
			await M.desfecho("A ponte caiu (sem nunca ter subido)", "Você cochichou 'ponte' no ouvido do Prefeito. Ele ficou branco, enrolou a fita e disse que a praça fica 'pra um mandato mais oportuno'. O Zizico te deu fiado vitalício. Vitalício até sexta.", {_asp_papo(me): 15, "moral": 12}, "", me)
			return
		c -= 1
	if ResourceLoader.exists(VN.ART_PRACA): M.DESFECHO_ART_EXTRA["Praça de uma placa só"] = VN.ART_PRACA
	match c:
		0:
			if await _check(me, _asp_papo(me), 0.45, 0.08, "Abaixo-assinado"):
				_sf("vend_final", "salva")
				await M.desfecho("O bairro assinou", "Quarenta assinaturas. Trinta são do Nelsinho com letras diferentes, mas o Prefeito não sabe contar. A vendinha fica. A balança também, infelizmente.", {_asp_papo(me): 12, "moral": 10}, "", me)
			else:
				_sf("vend_final", "placa")
				Sfx.play("fracasso", -4)
				await M.desfecho("Praça de uma placa só", "O abaixo-assinado teve três assinaturas: a tua, a do Zizico e uma pata do Fiado. O Prefeito cortou a fita. A praça é uma placa escrito 'em breve'. O Zizico vende atrás da placa.", {"moral": -4}, "", me)
		1:
			_sf("vend_final", "placa")
			GS.add_money(25.0, me, "assessor de inauguração")
			Sfx.play("moedas", -4)
			await M.desfecho("Praça de uma placa só", "Você segurou a fita pro Prefeito cortar e ganhou um crachá: 'assessor de inauguração'. O bairro inteiro viu. O Zizico agora vende atrás de uma placa escrito 'em breve' e te cobra o dobro.", {"moral": -15, _asp_papo(me): 5}, "", me)
		_:
			_sf("vend_final", "mercado")
			Sfx.play("risada", -4)
			await M.desfecho("Mercado Municipal do Zizico", "O Prefeito amou: obra pronta sem gastar um tijolo! Cortou a fita na porta da vendinha e inaugurou o 'Mercado Municipal'. É a mesma venda, o mesmo Zizico e a mesma balança. Todo mundo saiu ganhando. Menos quem pesa feijão.", {"coragem": 15, "moral": 8}, "", me)

func _prefeito() -> void:
	var me := GS.current
	if await TZ.prefeito_volta(self, M): return   # o dono do aspirador que o Tico vendeu aparece procurando
	var pi: int = randi() % VN.PROMESSAS.size()
	await M.say("prefeito", VN.PROMESSAS[pi], "p%d" % pi)
	var opts := [{"t": "Cobrar o asfalto que ele promete há doze anos", "id": "asfalto", "tag": "DUVIDO!"}]
	if int(_f("santinho_dia", 0)) != int(_f("dia")):
		opts.append({"t": "Bico: distribuir santinho do Prefeito (R$ 15)", "id": "santinho", "tag": "VENDIDO"})
	if known().has("prefeito_ponte") and not _f("ponte_usada", false):
		opts.append({"t": "Prefeito, e aquela ponte que o senhor inaugurou três vezes?", "id": "ponte", "tag": "LENDÁRIA"})
	var ct: Dictionary = CA.opcao_prefeito()
	if not ct.is_empty(): opts.insert(0, ct)
	if GS.f("dirceu_conhece", false) and not GS.f("pref_emenda", false):
		opts.append({"t": "Pedir pro Prefeito dar uma emenda no óculos quebrado do Seu Dirceu", "id": "emenda"})
	opts.append({"t": "Só apertar a mão e conferir se o relógio continua no pulso", "id": "nada"})
	Sfx.say("prefeito", "menu")
	var id := await _menu_l("prefeito", "prefeito", "E tu, maninho? Veio pedir, cobrar ou votar? Pedido eu anoto, cobrança eu prometo, voto eu agradeço adiantado!", opts)
	match id:
		"casa_telha":
			await CA.rolo_telha(self, M)
			await _acao("pediu telha pro Prefeito")
		"emenda":
			_sf("pref_emenda", true)
			await M.say("prefeito", "EMENDA?! Falou a palavra mágica, maninho! Emenda eu sei fazer! Chama o rapaz da câmera! A gente não veio pra ajudar, a gente veio pra filmar!")
			if await _check(me, _asp_papo(me), 0.45, 0.1, "Emenda pro Dirceu"):
				await M.desfecho("Emenda parlamentar", "O Prefeito colou o óculos do Dirceu com durepoxi, ao vivo, com fogos, discurso e placa: 'ÓCULOS REVITALIZADO PELA GESTÃO ZÉ PROMESSA'. O Dirceu enxerga torto, mas agradeceu na câmera.", {"moral": 6, _asp_papo(me): 8})
			else:
				Sfx.play("meme_trombone", -4)
				await M.desfecho("Verba desviada", "A emenda saiu: oitocentos reais pro óculos. O óculos chegou colado com fita crepe. O resto da verba virou um outdoor do Prefeito segurando o óculos.", {"moral": -3, _asp_papo(me): 4})
			await _acao("pediu uma emenda pro Prefeito")
		"asfalto":
			if await _check(me, _asp_papo(me), 0.3, 0.1, "Cobrar o Prefeito"):
				GS.add_money(10.0, me, "'ajuda de custo' do Prefeito")
				await M.desfecho("Verba de esquecimento", "Você apertou tanto que o Prefeito suou a faixa. Ele te deu dez reais de 'ajuda de custo' pra você esquecer o assunto. Você pegou. E não esqueceu.", {_asp_papo(me): 12, "moral": 4}, "", me)
			else:
				Sfx.play("meme_trombone", -4)
				await M.desfecho("Saiu de cabo eleitoral", "Você foi cobrar o asfalto e saiu de lá com um boné, um adesivo e uma promessa de emprego. O emprego é segurar a escada de quem cola o cartaz.", {_asp_papo(me): 3, "moral": -4}, "", me)
			await _acao("cobrou o Prefeito Zé Promessa")
		"santinho":
			_sf("santinho_dia", int(_f("dia")))
			GS.add_money(15.0, me, "bico de santinho")
			Sfx.play("moedas", -4)
			await M.desfecho("Santinho no para-brisa", "Você encheu o bairro de santinho. A Dona Cotinha usou pra calçar a mesa. O Jurandir vendeu o resto no quilo, como papel. Todo mundo lucrou com o Prefeito, menos o eleitor.", {"moral": -6, "coragem": 3}, "", me)
			await _acao("distribuiu santinho do Prefeito")
		"ponte":
			_sf("ponte_usada", true)
			var c: int = await M.choose(me, "O Prefeito ficou branco e puxou a carteira. 'Maninho... quanto custa o teu esquecimento?'", [
				{"t": "Aceitar o cala-boca (R$ 40)", "tag": "VENDIDO"},
				{"t": "Recusar. Essa vai pro Plantão do Expedito!"},
				{"t": "Quero os quarenta e uma rua com o meu nome", "tag": "METE O LOUCO"},
			])
			if c == 2:
				if await _check(me, String(MO.CORAGEM[me]), 0.4, 0.1, "Mete o louco"):
					GS.add_money(10.0, me, "o Prefeito arredondou")
					await M.narrate("O Prefeito assinou num guardanapo: 'Travessa %s'. É um beco sem saída atrás da vendinha, mas tem placa. E ele ainda arredondou o cala-boca." % String(GS.NAMES[me]).split(" ")[0])
					c = 0
				else:
					Sfx.play("fracasso", -6)
					await M.narrate("O Prefeito guardou a carteira: 'Rua com nome de vivo dá azar, maninho'. Ficou sem o dinheiro e sem a rua. Só sobrou a fofoca.")
					c = 1
			if c == 0:
				GS.add_money(40.0, me, "cala-boca do Prefeito")
				await M.desfecho("Esquecimento remunerado", "Quarenta reais por uma amnésia. O Prefeito ainda te chamou de 'cidadão exemplar'. Você nunca se sentiu tão sujo com dinheiro tão limpo.", {"moral": -12, _asp_papo(me): 8}, "", me)
			else:
				await M.desfecho("Incorruptível (hoje)", "Você recusou o dinheiro do Prefeito na frente da praça inteira. Teve aplauso. O Genivaldo gritou 'esse é meu candidato!'. Leva a fofoca pro Expedito: vale quatro vezes.", {"moral": 15, "coragem": 8}, "", me)
			await _acao("encurralou o Prefeito com a ponte")
		_: pass
