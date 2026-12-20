extends RefCounted
## CASA DAS PRIMAS — o "clube" da Tia Neide (nada explícito: é zoeira de bairro).
## Abre no mapa a partir de quinta-feira. Entrar custa R$ 10 (ou de penetra, no peito).
## Lá dentro: pagar a rodada (dinheiro), conquistar a Kátia no papo (aspecto de conquista;
## um pouco bêbado ajuda, bêbado demais atrapalha), ou tomar umas e sair à francesa (fuga).
## Dar errado = Paredão te bota pra fora: perde moral e fica barrado uns dias.

const ENTRADA := 10.0
const RODADA := 30.0
const CONTA_FUGA := 40.0
const ABRE_NO_DIA := 4          # quinta-feira

const ASP_CONQUISTA := {"adilson": "paquera", "tonhao": "labia", "osvaldo": "resenha"}
const ASP_FUGA := {"adilson": "malandragem", "tonhao": "gambiarra", "osvaldo": "negociacao"}

const PAREDAO_OI := {
	"adilson": "Ô, o do Del Rey! Aqui é casa de família, parceiro... família grande. Entrada é dez conto.",
	"tonhao": "Tonhão! A Tia Neide falou que tu ainda deve o conserto do ventilador. Entrada é dez conto, e o ventilador é outro assunto.",
	"osvaldo": "Seu Osvaldo?! Aqui ninguém anota fiado, hein. Quem anota é a Tia Neide, e ela anota a lápis. Entrada é dez conto.",
}
const NEIDE_OI := [
	"Bem-vindo à Casa das Primas, meu bem. Aqui é tudo prima: de primeiro grau, de segundo... e de última hora.",
	"Entra, querido. Sapato no tapete, carteira na mão.",
	"Olha quem chegou! Senta aí que a jukebox só toca se tiver moeda.",
]
const FUGA_OK := [
	"Saiu pela janela do banheiro igual gato de telhado. A conta ficou no nome do Zé Maria. Ele vai descobrir no fim do mês.",
	"Disse que ia buscar o cartão no carro. Não tinha carro, não tinha cartão e não voltou. A Tia Neide ainda tá esperando.",
]
const CONQUISTA_OK := [
	"A Kátia riu de todas as tuas piadas, dançou um brega coladinho e disse que tu é 'diferente dos outros'. Ela diz isso pra todo mundo, mas hoje disse pra ti.",
	"Tu contou a história do bairro inteiro e a Kátia não pediu nem um refrigerante. A Tia Neide ficou com ciúme do faturamento.",
]

static func aberta() -> bool:
	return int(GS.f("dia", 2)) >= ABRE_NO_DIA

static func barrado_ate() -> int:
	return int(GS.f("primas_barrado_ate_" + GS.current, 0))

static func barrado() -> bool:
	return barrado_ate() >= int(GS.f("dia", 2))

## Texto do cadeado no mapa (vazio = pode ir).
static func trava() -> String:
	if not aberta():
		return "A Casa das Primas abre na quinta-feira. A Tia Neide tá trocando o forro do sofá."
	if barrado():
		return "Tu tá barrado na Casa das Primas, parceiro. O Paredão tem memória boa. (Liberado %s.)" % _dia_nome(barrado_ate() + 1)
	return ""

## Fala gravada do Paredão para a trava da porta.
static func trava_vox() -> String:
	if not aberta(): return "fechada"
	if barrado(): return "barrado"
	return ""

static func _dia_nome(d: int) -> String:
	return {2: "terça", 3: "quarta", 4: "quinta", 5: "sexta", 6: "sábado", 7: "domingo"}.get(d, "semana que vem")
