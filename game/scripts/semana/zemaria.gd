extends RefCounted
## ZÉ MARIA — tiozão baiano das ciladas de duplo sentido (personagem original).
## Formato estudado nos vídeos virais de pegadinha de boteco: pergunta inocente e séria,
## a resposta ingênua completa a malícia e ele arremata com gargalhada.
## Toda vez que encontra o Zé (1x por turno), ele arma uma cilada com 4 respostas embaralhadas:
##   CAIR     -> ele arremata (fala própria de cada piada); perde moral, mas a cilada entra na coleção.
##              Vale cair de propósito só pra ouvir a zoeira.
##   EMPATAR  -> desconversa; ninguém ganha.
##   SACAR    -> mostra que entendeu a malícia ("sai fora, Zé"); ganha um pouco.
##   QUEBRAR  -> devolve com resposta esperta e deixa o Zé em maus lençóis; ganha muito.
## Vozes: assets/audio/vox/zemaria/<id>_s (armação) e <id>_p (arremate), r_* (reações).

const CILADAS := [
	{"id": "bicicleta", "s": "Ô meu fíi... me diz uma coisa... pra aprendê a andá de bicicreta tem que caí, né?",
		"p": "Então segura no meu que tu num cai! Ahahahaha!",
		"cair": "É, Zé, no começo todo mundo cai.",
		"empate": "Sei não, Zé. Eu só ando a pé.",
		"sacar": "Ih, lá vem o Zé com bicicleta... sai fora, Zé!",
		"quebrar": "Tem que cair, sim. Por isso tu vive segurando no dos outros, né, Zé?"},
	{"id": "carona", "s": "Ô meu fíi, venha cá... tu dá carona?",
		"p": "Ele dá! Ahahahaha! O bar todo ouviu, Osvaldo!",
		"cair": "Dou. Por quê?",
		"empate": "Depende do caminho, Zé.",
		"sacar": "Carona, Zé? Te conheço... sai fora!",
		"quebrar": "Dou, mas só pra quem pede com jeitinho. Pede aí, Zé, pede!"},
	{"id": "coxa", "s": "Me diz uma coisa, rapáiz... tu prefere a coxa ou o peito?",
		"p": "Do frango, rapáiz! Olha a cabeça do homem!",
		"cair": "A coxa, Zé.",
		"empate": "Eu prefiro a asa.",
		"sacar": "Do frango ou do quê, Zé? Já te conheço.",
		"quebrar": "O peito, Zé. Igual o teu: caído e cheio de cabelo."},
	{"id": "chiclete", "s": "Tu sabe qual é a coisa que entra dura... e sai mole?",
		"p": "O chiclete, rapáiz! Tu pensou o quê? Ô mente poluída!",
		"cair": "Sei não, Zé... o quê?",
		"empate": "Macarrão, Zé. Todo mundo sabe.",
		"sacar": "Sei onde tu quer chegar, Zé. Sai fora!",
		"quebrar": "Sei: tu no baile, Zé. Chega durinho e sai molinho."},
	{"id": "mangueira", "s": "Rapáiz, minha mangueira tá vazando... tu sabe consertá?",
		"p": "Então aperta aqui que eu deixo! Ahahahaha!",
		"cair": "Sei, Zé. É só apertar bem.",
		"empate": "Chama o Tonhão, ele conserta tudo com arame.",
		"sacar": "Mangueira, né, Zé? Sai pra lá.",
		"quebrar": "Mangueira velha não tem conserto, Zé. Joga fora e compra outra."},
	{"id": "sentar", "s": "Me diz uma coisa, que eu tô em dúvida... o certo é \"eu sento na cadeira\" ou \"eu me sento na cadeira\"?",
		"p": "Então senta aqui no colo do titio! Ahahahaha!",
		"cair": "O certo é \"eu me sento\", Zé.",
		"empate": "Eu fico em pé, Zé. Tô com pressa.",
		"sacar": "Pergunta de gramática vindo de tu? Tem coisa aí. Sai fora!",
		"quebrar": "O certo é \"eu sento\". \"Me sento\" é tu, que senta em qualquer colo."},
	{"id": "come", "s": "Ô meu fíi... tu come de tudo, né?",
		"p": "Ele come de tudo! Ninguém tá seguro nesse bar, rapáiz!",
		"cair": "Como, Zé. Não sou fresco.",
		"empate": "Depende do tempero, Zé.",
		"sacar": "Lá vem... já sei a próxima. Sai fora, Zé!",
		"quebrar": "Como de tudo, menos conversa mole de tiozão. Essa eu cuspo."},
	{"id": "gargalo", "s": "Me diz uma coisa: tu bebe no copo... ou direto no gargalo?",
		"p": "No gargalo! Esse aí é guloso, mete a boca direto! Ahahahaha!",
		"cair": "No gargalo, Zé. Gela mais.",
		"empate": "No copo americano, Zé, que eu sou de família.",
		"sacar": "Gargalo, né? Tu não perde uma, Zé. Sai pra lá.",
		"quebrar": "No copo. Gargalo é contigo, que já tá até com o bico gasto."},
	{"id": "laje", "s": "Tô sabendo que tu tá fazendo um bico de pedreiro, é?",
		"p": "Ahh, então tu gosta de batê uma laje! O bar todo ouviu!",
		"cair": "Tô, Zé. Ajudando o Vardeci na laje.",
		"empate": "Bico eu faço de tudo, Zé. Até de garçom.",
		"sacar": "Pedreiro, laje... tô vendo a curva, Zé. Sai fora!",
		"quebrar": "Tô. E o Vardeci disse que tu foi demitido da obra por excesso de piada."},
	{"id": "traseira", "s": "Rapáiz, tu prefere carro de tração dianteira... ou traseira?",
		"p": "Gosta da traseira! Anota aí, Osvaldo! Ahahahaha!",
		"cair": "Traseira, Zé. Dá mais força.",
		"empate": "Eu prefiro o ônibus, Zé.",
		"sacar": "Pergunta de mecânico vindo de tu? Sai fora, Zé!",
		"quebrar": "Dianteira. Traseira eu deixo pro teu Fusca, que só anda empurrado."},
]

const ZE_ESCAPOU := "Escapou, foi? Esse aí é liso que nem sabão."
const ZE_EMPATE := "Hum... desconversou, né? Tá bom, tá bom..."
const ZE_QUEBROU := "Oxe! Virou o jogo em cima de mim... respeito, rapáiz!"

const BAR_QUEBROU := [
	"O bar inteiro levantou. O Osvaldo bateu o pano no balcão de tanto rir. O Zé Maria pediu uma água com açúcar.",
	"Silêncio de três segundos, depois a gargalhada geral. O Zé Maria fingiu que ia ao banheiro e não voltou por meia hora.",
	"O Genivaldo caiu da cadeira de rir. O Zé Maria ficou vermelho igual tomate e pagou uma rodada pra mudar de assunto.",
]
const BAR_CAIU := [
	"O bar inteiro ouviu. Vão te chamar disso até o Natal.",
	"O Osvaldo anotou na caderneta: 'caiu na do Zé'. Agora é oficial.",
	"Teve gente gravando. Já tá no grupo do bairro com figurinha e tudo.",
]

static func asp_de(me: String) -> String:
	return {"adilson": "malandragem", "tonhao": "marra", "osvaldo": "resenha"}.get(me, "moral")
