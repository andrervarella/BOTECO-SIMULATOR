extends RefCounted
class_name Vantagens
## O QUE CADA NÍVEL LIBERA (22/12/2026). Antes o nível só trocava o título; agora sempre abre uma vantagem
## que muda o jogo. Regra: nunca tranca piada, personagem nem história atrás de nível.
## fx: teste (soma chance nos atributos) | desconto | mao (minigame mais fácil) | aposta (libera R$ 50)
##     acao (+1 ação no turno) | rango (barriga não ronca) | figado (ressaca mais fraca) | caixa (R$ por noite)

const T := {
	"adilson": {
		2: ["Papo de chegada", "+5% em lábia e malandragem", {"teste": 0.05, "em": ["labia", "malandragem"]}],
		3: ["Desconto de freguês", "tudo que você paga sai 10% mais barato", {"desconto": 0.10}],
		4: ["Aposta de gente grande", "abre a aposta de R$ 50", {"aposta": true}],
		5: ["Madrugador", "+1 ação toda manhã", {"acao": 1}],
		6: ["Mão calejada", "minigames mais fáceis", {"mao": 0.35}],
		7: ["Galã recauchutado", "+8% em paquera", {"teste": 0.08, "em": ["paquera"]}],
		8: ["Estômago de avestruz", "a barriga nunca mais ronca", {"rango": true}],
		9: ["Freguês da casa", "mais 10% de desconto", {"desconto": 0.10}],
		10: ["Lenda do bairro", "+6% em tudo", {"teste": 0.06, "em": []}],
	},
	"tonhao": {
		2: ["Chave na mão certa", "minigames mais fáceis", {"mao": 0.25}],
		3: ["Cara de pau", "+5% em lábia e marra", {"teste": 0.05, "em": ["labia", "marra"]}],
		4: ["Aposta de gente grande", "abre a aposta de R$ 50", {"aposta": true}],
		5: ["Oficina sem almoço", "+1 ação toda tarde", {"acao": 1}],
		6: ["Peça de primo", "tudo que você paga sai 15% mais barato", {"desconto": 0.15}],
		7: ["Fígado de motor a diesel", "a ressaca pega mais leve", {"figado": true}],
		8: ["Marmita da Nalva", "a barriga nunca mais ronca", {"rango": true}],
		9: ["Mão de cirurgião", "minigames mais fáceis ainda", {"mao": 0.25}],
		10: ["Santo da lataria", "+6% em tudo", {"teste": 0.06, "em": []}],
	},
	"osvaldo": {
		2: ["Caixinha na porta", "+R$ 4 no caixa toda noite", {"caixa": 4.0}],
		3: ["Olho de caderneta", "+6% em pulso e resenha", {"teste": 0.06, "em": ["pulso", "negociacao", "resenha"]}],
		4: ["Aposta de gente grande", "abre a aposta de R$ 50", {"aposta": true}],
		5: ["Porta aberta até tarde", "+1 ação toda noite", {"acao": 1}],
		6: ["Braço de balcão", "minigames mais fáceis", {"mao": 0.35}],
		7: ["Fama da coxinha", "mais R$ 6 no caixa toda noite", {"caixa": 6.0}],
		8: ["Fornecedor com medo", "tudo que você paga sai 15% mais barato", {"desconto": 0.15}],
		9: ["Fígado de dono de bar", "a ressaca pega mais leve", {"figado": true}],
		10: ["Monumento vivo", "+6% em tudo", {"teste": 0.06, "em": []}],
	},
}

static func do_nivel(pid: String, lv: int) -> Array: return T.get(pid, {}).get(lv, [])

static func _tem(pid: String) -> Array:
	var out := []
	if not GS.chars.has(pid): return out
	for lv in T.get(pid, {}):
		if int(GS.chars[pid]["level"]) >= int(lv): out.append(T[pid][lv][2])
	return out
static func soma(pid: String, fx: String) -> float:
	var s := 0.0
	for e in _tem(pid): s += float(e.get(fx, 0.0)) if not (e.get(fx) is bool) else 1.0
	return s
static func tem(pid: String, fx: String) -> bool: return soma(pid, fx) > 0.0
static func teste(pid: String, attr: String) -> float:
	var s := 0.0
	for e in _tem(pid):
		if e.has("teste") and ((e["em"] as Array).is_empty() or attr in e["em"]): s += float(e["teste"])
	return s
## nível em que a vantagem abre (pra mostrar "nível 4" na opção trancada)
static func nivel_de(pid: String, fx: String) -> int:
	for lv in T.get(pid, {}):
		if T[pid][lv][2].has(fx): return int(lv)
	return 0
