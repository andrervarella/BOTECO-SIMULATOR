extends RefCounted
## EXPEDITO — repórter de rua do "Plantão do Expedito" (personagem original).
## Formato estudado em vídeos de comunicador popular nordestino: ele narra o caso inteiro
## com drama, estica as palavras, só passa o microfone pra pessoa confirmar ("É verdade?")
## e zoa todo mundo com cara de sério.
## Mecânica: compra as fofocas que você descobriu (verdade = cachê; mentira = desmentido ao vivo),
## passa a PAUTA DO DIA (fofoca sobre alguém específico = cachê em dobro) e paga caro
## pelo furo do Fusca na porta da Casa das Primas.

const CACHE := 15.0
const CACHE_PAUTA := 30.0
const CACHE_FUSCA := 40.0

const OI := {
	"adilson": "Atenção, bairro! Olha quem tá aqui: o homem do Del Rey que nunca fica pronto. Seis meses na oficina! Seeeis meses! É verdade? ...Ele disse que é verdade.",
	"tonhao": "Plantão do Expedito! Tô aqui com o mecânico mais devagar do Brasil. O cliente deixa o carro de manhã e busca no Natal. Qual Natal? Ninguém sabe!",
	"osvaldo": "Atenção! O dono do bar em pessoa! O homem que anota o fiado a lápis pra poder apagar depois. É verdade, Seu Osvaldo? ...Ele não negou!",
}
const BORDAO := ["Fofoca boa eu pago, viu? Fofoca ruim eu devolvo!", "Aqui é jornalismo sério. Sério, mas engraçado.",
	"O bairro pode até dormir. O Plantão do Expedito, nunca!"]
const PAGA := ["Confirmado! Tá aqui teu cachê. O Plantão do Expedito paga em dia, diferente do bairro inteiro.",
	"Bomba! Bomba! Toma teu cachê e some, que agora o furo é meu!"]
const DESMENTE := "Ligaram aqui desmentindo tudo! (era o %s) Tu me fez passar vergonha AO VIVO! Cachê cancelado, e teu nome vai pro ar também!"
