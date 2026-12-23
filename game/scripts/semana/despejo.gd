extends RefCounted
## Meta da semana: salvar o bar. O Beto do Rolo comprou a dívida do aluguel do Bar do Osvaldo.
## Se até domingo a lata não tiver R$ 250, o bar vira "Beto Celulares & Capinhas".
## Os três juntam dinheiro na lata: Adilson e Tonhão pelo Seu Osvaldo; o Osvaldo tira do caixa toda noite.

const META := 250.0

const AVISO := [
	"Terça, sete da manhã. Na porta do bar, com fita crepe: 'AVISO DE DESPEJO. Assinado: Beto do Rolo Negócios & Afins.'",
	"'R$ 250 até domingo ou aqui vira BETO CELULARES & CAPINHAS. PS: aceito Pix.'",
	"O Osvaldo leu, rasgou, colou de volta e pendurou uma lata no balcão: 'SALVE O BAR'.",
]

## Lembrete de manhã, conforme o dia (3 = quarta ... 7 = domingo).
const LEMBRETE := {
	3: "O Beto do Rolo passou de manhã cedo e deixou um panfleto debaixo da porta do bar: 'EM BREVE: CAPINHA COM GLITTER'.",
	4: "Quinta. O Beto apareceu com uma trena e ficou medindo a parede do bar. O Osvaldo mediu o Beto de volta, de cima a baixo.",
	5: "Sexta. O Genivaldo ouviu falar do despejo e chorou no balcão. Depois pediu mais uma, pendurada. Não ajudou.",
	6: "Sábado. Último dia inteiro pra encher a lata. O Fiado dormiu do lado dela, de guarda.",
	7: "Domingo. Hoje à noite o Beto vem contar a lata.",
}

const LEMBRETE_BATEU := {
	6: "Sábado. A lata já passou da meta. O Osvaldo dormiu abraçado nela. O Fiado ficou de guarda dos dois.",
	7: "Domingo. A lata tá cheia. Hoje à noite o Beto vem contar, e vai contar chorando.",
}

const ENTREGA_OK := "O Beto vira a lata no balcão: nota amassada, moeda, um vale-gás e uma figurinha da Copa. Deu %s. O bar fica. O fiado também, infelizmente."
const ENTREGA_FALHA := "Domingo à noite, o Beto conta a lata: %s. Faltou %s. Na segunda-feira, o letreiro novo sobe: BETO CELULARES & CAPINHAS."
const FINAL_DESPEJO := "Virou Beto Celulares & Capinhas. O bairro continuou entrando e pedindo gelada. O Beto botou um freezer atrás das capinhas e contratou o Osvaldo de 'consultor'."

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

## Quanto precisa entrar por dia pra dar tempo (o domingo conta).
static func ritmo(d: int) -> String:
	if salvo(): return ""
	return " Pra dar tempo: %s por dia" % GS.brl(ceilf(falta() / float(maxi(1, 8 - d))))

## Boleto da noite: leva uma parte do que passa de R$ 40 no caixa do Osvaldo. Caixa magro não paga (a cervejaria também tem coração).
const BOLETO_PARTE := 0.5
const BOLETO := ["Boleto da cervejaria", "Conta de luz do freezer", "O homem do gelo passou", "Boleto da cervejaria", "Reposição de copo americano", "O homem do torresmo passou"]
static func boleto(caixa: float) -> float: return snappedf(maxf(0.0, caixa - 40.0) * BOLETO_PARTE, 1.0)
