extends Node
## Estado compartilhado do mundo: protagonistas, flags, fiado, horário, conquistas, save.

signal changed
signal xp_gained(pid: String, amount: int, reason: String)
signal level_up(pid: String, level: int, perk: String)
signal money_changed(pid: String, delta: float)
signal toast(text: String, kind: String)

## A demo (link separado) tem save próprio: nunca mexe no jogo principal.
var demo_jogo := false
var SAVE_PATH: String:
	get: return "user://boteco_demo.json" if demo_jogo else ("user://boteco_venda.json" if load("res://scripts/venda/venda.gd").on() else "user://boteco_save.json")
var sem_salvar := false      # fliperama e dia do Genivaldo: jogam só na memória

## Curva de XP geral (hipótese de protótipo): XP acumulado para cada nível (1 a 10).
const LEVELS := [0, 60, 150, 260, 400, 560, 750, 980, 1250, 1600]

## Título de cada nível geral, numa escala crescente e engraçada.
const TITLES := {
	"adilson": ["Forasteiro de Mala na Mão", "Pedestre Profissional", "Ciclista Emprestado", "Freguês de Respeito",
		"Malandro em Treinamento", "Rei da Saideira", "Conhecido do Bairro", "Malandro Nato", "Patrimônio do Boteco", "Lenda do Bairro"],
	"tonhao": ["Apertador de Parafuso", "Enrolador Júnior", "Mecânico de Fé", "Doutor do Motor", "Rei da Gambiarra",
		"Cirurgião de Del Rey", "Mestre da Chave 13", "Oráculo do Carburador", "Lenda da Graxa", "Santo Padroeiro da Lataria"],
	"osvaldo": ["Balconista Cansado", "Dono do Balcão", "Guardião do Freezer", "Fiscal do Fiado", "Xerife da Caderneta",
		"Barão da Cerveja Gelada", "Prefeito Informal", "Pai de Todos os Bêbados", "Monumento do Bairro", "Lenda Viva do Boteco"],
	"genivaldo": ["Homem de Um Chinelo", "Dono do Chão", "Quase Lembrando", "Goleiro de Ontem", "Voz do Bairro", "O Mais Querido", "O Mais Querido", "O Mais Querido", "O Mais Querido", "O Mais Querido"],
}

## Aspectos: cada escolha dá ou tira XP de um ou mais deles. Cada aspecto tem 6 níveis com título próprio.
## 19/12: enxugado para 4 por personagem. Aspectos antigos continuam valendo nos desfechos,
## mas viram um dos 4 (ASP_ALIAS): malandragem -> lábia, honestidade -> moral, negociação -> pulso.
const ASPECTS := {
	"adilson": ["labia", "paquera", "coragem", "moral"],
	"tonhao": ["gambiarra", "labia", "marra", "moral"],
	"osvaldo": ["pulso", "resenha", "paciencia", "moral"],
	"genivaldo": ["resenha", "coragem", "moral"],
}
const ASP_ALIAS := {"malandragem": "labia", "honestidade": "moral", "negociacao": "pulso"}

## Converte um aspecto antigo no aspecto que o personagem tem hoje ("" = não se aplica a ele).
static func canon(pid: String, a: String) -> String:
	var lst: Array = ASPECTS.get(pid, [])
	if a in lst: return a
	var b: String = ASP_ALIAS.get(a, "")
	if b in lst: return b
	return ""
const ASP_LEVELS := [0, 30, 80, 150, 240, 350]
const ASP_TITLES := {
	"labia": ["Gago de Boteco", "Papo Reto", "Bom de Conversa", "Língua de Ouro", "Vende Gelo pra Pinguim", "Convence até a Sogra"],
	"malandragem": ["Otário Certificado", "Esperto de Fim de Semana", "Ligeiro", "Malandro de Esquina", "Malandro Nato", "Malandragem é Sobrenome"],
	"paquera": ["Invisível pras Moças", "Piscadinha Torta", "Galã de Ponto de Ônibus", "Rei da Dedicatória", "Conquistador de Quermesse", "Furacão do Bairro"],
	"coragem": ["Medroso de Plantão", "Valente com Duas Cervejas", "Bota Pilha Nato", "Mete o Louco Oficial", "Doido Varrido", "Lenda do Agora Vai"],
	"gambiarra": ["Aperta Parafuso", "Mestre da Fita Isolante", "Arame Resolve Tudo", "Gambiarra Certificada", "Engenheiro do Improviso", "Mago do Bombril"],
	"marra": ["Pidão", "Cara Fechada", "Respeitado na Oficina", "Brabo do Macacão", "Marrento Profissional", "Ninguém Encara o Tonhão"],
	"honestidade": ["Enrolador Raiz", "Meia-Verdade", "Prometedor de Prazo", "Quase Confiável", "Palavra de Mecânico", "Honesto (Raridade Nacional)"],
	"negociacao": ["Dá Desconto sem Querer", "Pechincheiro", "Negociante de Balcão", "Rei do Acordo", "Cobrador Implacável", "Banco Central do Bairro"],
	"resenha": ["Mudo de Balcão", "Piada Velha", "Animador de Sexta", "Rei da Resenha", "Apresentador do Boteco", "Patrimônio da Resenha"],
	"paciencia": ["Pavio Curto", "Respira Fundo", "Paciência de Fila", "Monge do Balcão", "Santo Osvaldo", "Paciência de Jó com Fiado"],
	"pulso": ["Mão Mole", "Firme até Certo Ponto", "Pulso Firme", "Fiado Só Amanhã", "Muro de Arrimo", "Dono da Caderneta"],
	"moral": ["Mal Falado", "Suspeito", "Conhecido", "Bem Visto", "Querido do Bairro", "Moral Total"],
}

const NAMES := {
	"jurema": "Dona Jurema", "ovo": "Carro do Ovo (no megafone)", "adilson": "Adilson", "tonhao": "Tonhão", "osvaldo": "Seu Osvaldo", "nelsinho": "Nelsinho Caô",
	"firmino": "Seu Firmino", "gumercindo": "Gumercindo do Galpão", "genivaldo": "Genivaldo 51", "beto": "Beto do Rolo",
	"padre": "Padre Quirino", "zuleide": "Dona Zuleide", "lourival": "Seu Lourival", "uelinton": "Uélinton", "bira": "Bira FM", "naldo": "Naldo Serenata", "fiado": "Fiado", "cotinha": "Dona Cotinha", "severino": "Seu Severino", "zemaria": "Zé Maria", "dirceu": "Seu Dirceu", "cicero": "Cícero Diferenciado", "tico": "Tico Desapego", "rubao": "Rubão do Passinho", "neide": "Tia Neide", "katia": "Kátia", "paredao": "Paredão", "expedito": "Expedito", "vardeci": "Vardeci", "jurandir": "Jurandir Latinha", "dico": "Seu Zizico", "prefeito": "Prefeito Zé Promessa", "nalva": "Dona Nalva", "goleiro_matismo": "Goleiro do Matismo", "rosi": "Rosimeire, a ex (áudio no zap)", "narrador": "",
}

## O que cada aspecto muda no jogo (mostrado em Habilidades).
const ASP_EFFECT := {
	"labia": "DUVIDO!, desculpas, acordos e rolos", "gambiarra": "faixa verde do conserto", "paciencia": "tempo do freguês",
	"negociacao": "chance de cobrar o fiado", "marra": "desconfiança do cliente sobe menos", "coragem": "título de METE O LOUCO",
	"moral": "como o bairro te trata (e se confia em você)", "malandragem": "acordos e rolos", "paquera": "dedicatórias e encontros",
	"honestidade": "clientes fiéis", "resenha": "fofoca a seu favor", "pulso": "cobrar o fiado e fazer pagar sem chorar",
}

const ATTR_NAMES := {
	"labia": "Lábia e Malandragem", "malandragem": "Malandragem", "paquera": "Paquera", "gambiarra": "Gambiarra",
	"marra": "Marra", "negociacao": "Negociação", "resenha": "Resenha", "paciencia": "Paciência",
	"coragem": "Coragem", "honestidade": "Honestidade", "pulso": "Pulso e Negociação", "moral": "Moral no Bairro",
}
signal aspect_changed(pid: String, aspect: String, old_level: int, new_level: int)

var demo := false   # gravação de trailer
var current := "adilson"
var chars := {}
var flags := {}
var step := "a1_intro":
	set(v):
		step = v
		if demo_jogo: load("res://scripts/demo.gd").parte(v)      # contador da demo: até onde a pessoa chegou
var minutes := 14 * 60   # 14:00
var fiado := {}
var achievements: Array = []
var log_choices: Array = []
## Fama de Malandro: placar do JOGADOR, somando o que os três aprontam. Vira a frase de compartilhar.
var fama := 0
const FAMA_LEVELS := [0, 80, 200, 380, 600, 850, 1150, 1500, 1900, 2400]
const FAMA_TITLES := ["Turista de Boteco", "Frequentador de Sexta", "Sócio do Fiado", "Malandro de Carteirinha",
	"Doutor em Caô", "Mestre da Resenha", "Embaixador do Agora Vai", "Rei do Bairro", "Patrono da Saideira",
	"Lenda Viva da Malandragem"]
signal fama_up(title: String)

func fama_level() -> int: return nivel_da_fama(fama)

func nivel_da_fama(f_: int) -> int:
	var lv := 1
	for i in FAMA_LEVELS.size():
		if f_ >= FAMA_LEVELS[i]: lv = i + 1
	return lv

func fama_title() -> String:
	return FAMA_TITLES[fama_level() - 1]

func _add_fama(n: int) -> void:
	if n <= 0: return
	var old := fama_level()
	fama += n
	if fama_level() > old:
		fama_up.emit(fama_title())

func _ready() -> void:
	new_game()

func new_game() -> void:
	fama = 0
	current = "adilson"
	step = "a1_mala"
	minutes = 14 * 60
	flags = {}
	achievements = []
	log_choices = []
	chars = {
		"adilson": {"xp": 0, "level": 1, "money": 12.5, "rep": 0, "inv": ["Chave do Del Rey", "Mala"],
			"asp": _asp({"labia": 2, "paquera": 1, "coragem": 1, "moral": 2})},
		"tonhao": {"xp": 0, "level": 1, "money": 30.0, "rep": 0, "inv": ["Macacão sujo"],
			"asp": _asp({"gambiarra": 3, "labia": 2, "marra": 2, "moral": 2})},
		"osvaldo": {"xp": 0, "level": 1, "money": 150.0, "rep": 10, "inv": ["Caderneta de fiado", "Toalha"],
			"asp": _asp({"pulso": 3, "resenha": 2, "paciencia": 2, "moral": 3})},
	}
	fiado = {"Tonhão": 85.0, "Genivaldo 51": 147.5, "Nelsinho Caô": 62.0, "Adilson": 0.0}
	changed.emit()

## XP inicial de cada aspecto a partir do nível de partida.
static func _asp(levels: Dictionary) -> Dictionary:
	var d := {}
	for a in levels:
		d[a] = ASP_LEVELS[int(levels[a]) - 1]
	return d

static func asp_level(xp: int) -> int:
	var lv := 1
	for i in ASP_LEVELS.size():
		if xp >= ASP_LEVELS[i]:
			lv = i + 1
	return lv

func asp_title(a: String, lv: int) -> String:
	return ASP_TITLES[a][clampi(lv - 1, 0, 5)]

func title(pid: String = "") -> String:
	if pid == "":
		pid = current
	return TITLES[pid][clampi(int(chars[pid]["level"]) - 1, 0, 9)]

## Aplica uma escolha: {"labia": 15, "moral": -10}. Mexe nos aspectos e no XP geral.
## Retorna as linhas de resultado para o cartão de desfecho.
func mexe(deltas: Dictionary, reason := "", pid: String = "") -> Array:
	if pid == "":
		pid = current
	var asp: Dictionary = chars[pid]["asp"]
	var lines := []
	var net := 0
	var dd0 := {}
	for a0 in deltas:
		var ca := canon(pid, a0)
		if ca == "": ca = a0 if not ASP_ALIAS.has(a0) else ASP_ALIAS[a0]
		dd0[ca] = int(dd0.get(ca, 0)) + int(deltas[a0])
	deltas = dd0
	for a in deltas:
		var d: int = int(deltas[a])
		if d == 0:
			continue
		if not asp.has(a):
			asp[a] = 0
		var old_lv := asp_level(int(asp[a]))
		var old_v: int = int(asp[a])
		asp[a] = maxi(0, int(asp[a]) + d)
		var new_lv := asp_level(int(asp[a]))
		net += d if d > 0 else d / 2
		var line := "%s %s%d" % [ATTR_NAMES.get(a, a), "+" if d > 0 else "", d]
		if new_lv > old_lv:
			line += "  >> virou \"%s\"" % asp_title(a, new_lv)
			toast.emit("%s subiu! Agora: %s" % [ATTR_NAMES.get(a, a), asp_title(a, new_lv)], "level")
		elif new_lv < old_lv:
			line += "  << caiu pra \"%s\"" % asp_title(a, new_lv)
			toast.emit("%s caiu... Agora: %s" % [ATTR_NAMES.get(a, a), asp_title(a, new_lv)], "loss")
		if new_lv != old_lv:
			aspect_changed.emit(pid, a, old_lv, new_lv)
		lines.append([line, d, a, old_v, int(asp[a])])
	var fam := 0
	for a in deltas:
		var dd: int = int(deltas[a])
		fam += dd if dd > 0 else -dd / 3
	_add_fama(fam)
	if net > 0:
		add_xp(net, reason, pid)
	elif net < 0:
		# perde XP geral, mas nunca cai de nível (só para de subir)
		var ch: Dictionary = chars[pid]
		var floor_xp: int = LEVELS[int(ch["level"]) - 1]
		ch["xp"] = maxi(floor_xp, int(ch["xp"]) + net)
		toast.emit("%d XP  %s" % [net, reason], "loss")
		changed.emit()
	return lines

func c(pid: String = "") -> Dictionary:
	return chars[pid if pid != "" else current]

func attr(pid: String, a: String) -> int:
	var ca := canon(pid, a)
	return asp_level(int(chars[pid]["asp"].get(ca if ca != "" else a, 0)))

func level_for(xp: int) -> int:
	var lv := 1
	for i in range(LEVELS.size()):
		if xp >= LEVELS[i]:
			lv = i + 1
	return lv

func xp_progress(pid: String) -> Array:
	var ch: Dictionary = chars[pid]
	var lv: int = ch["level"]
	var lo: int = LEVELS[min(lv - 1, LEVELS.size() - 1)]
	var hi: int = LEVELS[min(lv, LEVELS.size() - 1)]
	if hi == lo:
		hi = lo + 1
	return [ch["xp"] - lo, hi - lo]

func add_xp(amount: int, reason: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	var ch: Dictionary = chars[pid]
	ch["xp"] += amount
	xp_gained.emit(pid, amount, reason)
	toast.emit("+%d XP  %s" % [amount, reason], "xp")
	var nl := level_for(ch["xp"])
	while ch["level"] < nl and ch["level"] < LEVELS.size():
		ch["level"] += 1
		level_up.emit(pid, ch["level"], title(pid))
	changed.emit()

func add_money(delta: float, pid: String = "", reason: String = "") -> void:
	if pid == "":
		pid = current
	var novo := snappedf(chars[pid]["money"] + delta, 0.01)
	if novo < 0.0 and pid != "osvaldo": novo = 0.0   # só o caixa do bar fica no vermelho
	chars[pid]["money"] = novo
	money_changed.emit(pid, delta)
	if reason != "":
		toast.emit(("%s %s" % [brl(delta, true), reason]).strip_edges(), "money" if delta >= 0 else "loss")
	changed.emit()

## Reputação agora é o aspecto "Moral no Bairro".
func add_rep(delta: int, pid: String = "", reason: String = "") -> void:
	if pid == "":
		pid = current
	chars[pid]["rep"] = clampi(chars[pid]["rep"] + delta, -100, 100)
	mexe({"moral": delta * 3}, reason, pid)

func give(item: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	if not chars[pid]["inv"].has(item):
		chars[pid]["inv"].append(item)
		toast.emit("Item: %s" % item, "item")
		changed.emit()

func take(item: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	chars[pid]["inv"].erase(item)
	changed.emit()

func has(item: String, pid: String = "") -> bool:
	if pid == "":
		pid = current
	return chars[pid]["inv"].has(item)

func achieve(name: String) -> void:
	if not achievements.has(name):
		achievements.append(name)
		toast.emit("Conquista: %s" % name, "achv")
		changed.emit()

func record(text: String) -> void:
	log_choices.append({"who": NAMES[current], "text": text})

func f(key: String, def = false):
	return flags.get(key, def)

func setf(key: String, val = true) -> void:
	flags[key] = val
	changed.emit()

func advance_time(mins: int) -> void:
	minutes += mins
	changed.emit()

func clock() -> String:
	return "%02d:%02d" % [int(minutes / 60) % 24, minutes % 60]

static func brl(v: float, signed := false) -> String:
	var neg := v < 0
	var a := absf(v)
	var s := ("%.2f" % a).replace(".", ",")
	return ("-" if neg else ("+" if signed else "")) + "R$ " + s

# ---------- Save ----------
func save_game() -> void:
	if sem_salvar: return
	var data := {"fama": fama, "current": current, "chars": chars, "flags": flags, "step": step, "minutes": minutes,
		"fiado": fiado, "achievements": achievements, "log": log_choices, "v": 1}
	var fh := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if fh:
		fh.store_string(JSON.stringify(data))

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func load_game() -> bool:
	if not has_save():
		return false
	var fh := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(fh.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return false
	fama = int(data.get("fama", 0))
	current = data["current"]; chars = data["chars"]; flags = data["flags"]; step = data["step"]
	minutes = int(data["minutes"]); fiado = data["fiado"]; achievements = data["achievements"]
	log_choices = data.get("log", [])
	for pid in chars:
		chars[pid]["level"] = int(chars[pid]["level"]); chars[pid]["xp"] = int(chars[pid]["xp"])
		chars[pid]["rep"] = int(chars[pid]["rep"])
		if not chars[pid].has("asp"):   # save antigo: converte atributos em aspectos
			var lv := {}
			for a in ASPECTS[pid]:
				lv[a] = int(chars[pid].get("attrs", {}).get(a, 1))
			chars[pid]["asp"] = _asp(lv)
		# save de antes do enxugamento: aspecto antigo soma no aspecto que ficou
		var asd: Dictionary = chars[pid]["asp"]
		for a in asd.keys():
			if not (a in ASPECTS.get(pid, [])):
				var ca := canon(pid, a)
				if ca != "": asd[ca] = maxi(int(asd.get(ca, 0)), int(asd[a]))
				asd.erase(a)
	changed.emit()
	return true

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
