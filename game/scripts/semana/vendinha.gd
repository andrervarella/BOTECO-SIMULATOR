extends RefCounted
## A VENDINHA DO DICO e o PREFEITO ZÉ PROMESSA (personagens originais).
## Seu Zizico (Raimundo Nonato, paraense de Belém): cunhado do Seu Geraldo, que saiu pro almoço em 1987
## e nunca voltou. Zizico "tá só olhando a venda". Pão-duro, balança viciada, troco só em bala.
## Prefeito Zé Promessa (manauara): promete tudo, inaugura o que não construiu e inventa palavra
## bonita pra enrolar. Enredo em 3 passos (um por dia): a balança, o estoque vencido e a praça.

const BG := "res://assets/ui/cenas/vendinha.png"
const ART_PRACA := "res://assets/endings/desfecho_inauguracao.jpg"
const POS_DICO := Vector2(1420, 396)
const POS_PREFEITO := Vector2(2150, 724)

const OI_DICO := {
	"adilson": "Égua, macho! O Adilson! Soube que a mulher te deixou só com a roupa do corpo. Aqui a roupa do corpo não paga nada, macho. Mas entra.",
	"tonhao": "Égua, macho! O Tonhão! Veio pagar a conta de março ou só veio cheirar a mortadela de novo?",
	"osvaldo": "Égua, macho, o Osvaldo! Concorrência no meu balcão. Te mete! Aqui o fiado é meu, o teu fica lá no bar.",
}
const DICO_SOLTO := [
	"O Geraldo saiu pro almoço em oitenta e sete. Eu sou o cunhado, tô só olhando a venda até ele voltar. Disque volta hoje.",
	"Minha balança não rouba, macho. Ela cobra uma gorjetinha de cem grama. É pai d'égua, essa balança.",
	"Vencido? Isso aí não é vencido, é maturado. Queijo fica bom assim, iogurte também há de ficar.",
	"Troco eu não tenho. Tenho bala. Bala é dinheiro que adoça, macho.",
]
const PROMESSAS := [
	"Meu povo! Eu prometo, prometidamente, asfaltar essa rua até o fim do mandato! Não disse de qual mandato, maninho.",
	"Vou construir uma ponte nesse bairro! Tá faltando só o rio. Mas o rio eu também prometo, de rocha!",
	"Na minha gestão, a obra não para! Porque pra parar, mano, ela precisava ter começado.",
	"Eu não roubo, maninho. Eu faço um remanejamento carinhoso da verba. Inauguradamente falando.",
	"Cada buraco dessa rua é patrimônio histórico! Tapar seria um crime contra a memória do povo, telezé?",
]

static func passo() -> int: return int(GS.f("vend_passo", 0))
static func balas() -> int: return int(GS.f("balas", 0))

static func linha_final() -> String:
	match String(GS.f("vend_final", "")):
		"salva": return "Vendinha do Zizico: salva do Prefeito. O Zizico te deu fiado vitalício. Vitalício até sexta."
		"placa": return "Vendinha do Zizico: virou placa de 'Praça Zé Promessa, em breve'. A placa já tá enferrujando."
		"mercado": return "Vendinha do Zizico: inaugurada como 'Mercado Municipal'. É a mesma venda, com uma fita cortada na porta."
	return "Vendinha do Zizico: segue aberta, com troco em bala e balança de personalidade forte."
