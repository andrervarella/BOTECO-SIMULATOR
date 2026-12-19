extends RefCounted
## Meta da semana: salvar o bar. O Beto do Rolo comprou a dívida do aluguel do Bar do Osvaldo.
## Se até domingo a lata não tiver R$ 250, o bar vira "Beto Celulares & Capinhas".
## Os três juntam dinheiro na lata: Adilson e Tonhão pelo Seu Osvaldo; o Osvaldo tira do caixa toda noite.

const META := 250.0

const AVISO := [
	"Terça, sete da manhã. Tem um papel colado com fita crepe na porta do bar: 'AVISO DE DESPEJO. O aluguel atrasado deste estabelecimento foi comprado por Beto do Rolo Negócios & Afins.'",
	"Embaixo, escrito de caneta: 'R$ 250 até domingo ou aqui vira BETO CELULARES & CAPINHAS. Atenciosamente, Beto. PS: aceito Pix.'",
	"O Seu Osvaldo leu três vezes, rasgou, colou de volta e pendurou uma lata de leite em pó no balcão: 'SALVE O BAR'. Agora é com vocês três.",
]

## Lembrete de manhã, conforme o dia (3 = quarta ... 7 = domingo).
const LEMBRETE := {
	3: "O Beto do Rolo passou de manhã cedo e deixou um panfleto debaixo da porta do bar: 'EM BREVE: CAPINHA COM GLITTER'.",
	4: "Quinta. O Beto apareceu com uma trena e ficou medindo a parede do bar. O Osvaldo mediu o Beto de volta, de cima a baixo.",
	5: "Sexta. O Genivaldo ouviu falar do despejo e chorou no balcão. Depois pediu mais uma, pendurada. Não ajudou.",
	6: "Sábado. Último dia inteiro pra encher a lata. O Fiado dormiu do lado dela, de guarda.",
	7: "Domingo. Hoje à noite o Beto vem contar a lata.",
}

const ENTREGA_OK := "Domingo à noite, o Beto do Rolo despeja a lata no balcão: nota amassada, moeda de cinco centavos, um vale-gás e uma figurinha da Copa. Conta duas vezes. Deu %s. O Bar do Osvaldo continua de porta aberta. O fiado também, infelizmente."
const ENTREGA_FALHA := "Domingo à noite, o Beto conta a lata: %s. Faltou %s. Na segunda-feira, o letreiro novo sobe: BETO CELULARES & CAPINHAS."
const FINAL_DESPEJO := "O Bar do Osvaldo virou Beto Celulares & Capinhas. Durou nove dias: o bairro entrava, sentava no balcão e pedia uma gelada. O Beto, sem saída, botou um freezer atrás das capinhas. Hoje o Osvaldo trabalha lá de 'consultor'. O fiado continua, agora em doze vezes sem juros."

## Frases de quem bota dinheiro na lata.
const DEPOSITO := {
	"adilson": ["Tá aqui. É o dinheiro do ônibus, mas eu volto a pé. Pelo bar, a gente anda.", "Bota na lata, Osvaldo. E não conta pra minha ex que eu tinha dinheiro."],
	"tonhao": ["Toma aí, meu rei. Era da peça do Del Rey, mas o Del Rey espera. Sempre esperou.", "Pelo bar eu faço tudo, véi. Até pagar."],
	"osvaldo": ["Separei do caixa. Hoje o troco do povo vai ser em bala.", "Tirei do caixa. Se faltar, eu cobro o fiado. Mentira, eu não cobro. Mas eu ameaço."],
}

static func lata() -> float:
	return float(GS.f("lata_bar", 0.0))

static func falta() -> float:
	return maxf(0.0, META - lata())

static func salvo() -> bool:
	return lata() >= META

static func barra() -> String:
	return "Lata do bar: %s de %s" % [GS.brl(lata()), GS.brl(META)]
