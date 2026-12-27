extends RefCounted
## O DONO DO BAIRRO (27/12/2026, ideia do @gamedev.juan aprovada pelo André): final secreto que só existe em quem JOGA DE NOVO.
## Primeira semana: o Fiado só dá umas pistas que parecem piada (PLANTADA). Jogando de novo, ele leva você, um dia por vez,
## a cinco provas (prova). Com quatro delas, na Noite da Lata aparece uma pergunta a mais pro Beto (dono).
## O que atravessa os saves fica em user://boteco_meta.json: quantas vezes zerou, fama e conquistas, e se achou o segredo.

const P := preload("res://scripts/semana/palco.gd")
const ARQ := "user://boteco_meta.json"
const FINAL := "O DONO DO BAIRRO"
const PRECISA := 4
const TEXTO_FINAL := "O bairro inteiro era do Fiado. O aluguel caiu pra um espetinho por mês, mal passado. O Seu Osvaldo tirou a placa de proibido cachorro. E o Beto agora leva o patrão pra passear duas vezes por dia, com saquinho."
const EPILOGO := "O Osvaldo paga o aluguel em dia pela primeira vez em trinta anos: um espetinho, toda sexta, direto na boca do dono. O dono confere cheirando."
const ABRE := "É. De novo. O mesmo ônibus, a mesma mala, os mesmos doze e cinquenta. Só o caramelo te olha diferente. Como quem já sabia."
## Qualquer semana: parece só graça de cachorro.
const PLANTADA := {
	2: "Na coleira do Fiado tem uma chave velha. Deve ser de algum cadeado que ele comeu.",
	3: "O Fiado passou pelo Beto, e o Beto tirou o boné. Deve ser o calor.",
	4: "O Fiado faz xixi em todo poste, um por um, na ordem. Parece que tá conferindo.",
	5: "O Cícero deu um espetinho pro Fiado, sem ele roubar. E anotou num caderno: pago.",
	6: "O Fiado dormiu em cima da placa de aluga-se. Ninguém teve coragem de acordar.",
	7: "O Fiado tá sentado na porta do bar, de peito estufado, olhando a rua inteira. Parece fiscal.",
}

# ------------------------------------------------------------ o que fica guardado entre uma semana e outra
static func meta() -> Dictionary:
	if not FileAccess.file_exists(ARQ): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(ARQ))
	return d if d is Dictionary else {}

static func _guarda(d: Dictionary) -> void:
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

static func zerou() -> bool: return not GS.demo_jogo and int(meta().get("zerou", 0)) > 0
static func achou() -> bool: return bool(meta().get("secreto", false))

static func terminou() -> void:
	if GS.demo_jogo: return
	var d := meta(); d["zerou"] = int(d.get("zerou", 0)) + 1; d["fama"] = maxi(GS.fama, int(d.get("fama", 0))); var q: Array = Array(d.get("conquistas", [])).duplicate()
	for a in GS.achievements: if not q.has(a): q.append(a)
	d["conquistas"] = q
	if GS.f("final_nome", "") == FINAL: d["secreto"] = true
	_guarda(d)

## Jogar de novo: a semana começa do zero, mas o título e as conquistas ficam com você.
static func recomeca() -> void:
	var d := meta(); GS.new_game()
	GS.fama = int(d.get("fama", 0)); GS.achievements = Array(d.get("conquistas", [])).duplicate()
	GS.setf("ng_plus", true); GS.setf("ng_fama0", GS.fama)

static func ng() -> bool: return bool(GS.f("ng_plus", false))
static func provas() -> int: return int(GS.f("ng_provas", 0))

## Frase do fim da semana, conforme o que o jogador já sabe.
static func recado() -> String:
	if GS.f("final_nome", "") == FINAL: return "Você achou o final secreto. O Fiado pediu pra não espalhar. Espalha."
	if achou(): return ""
	if not ng(): return "O CARAMELO TE OLHOU DIFERENTE HOJE. Jogue de novo e vá falar com ele na rua."
	return "O caramelo ficou te esperando na rua. Ele mostra uma coisa por dia, pra quem para pra falar com ele." if provas() < PRECISA else "Você tinha tudo pra perguntar de quem é o bar. O caramelo suspirou."

# ------------------------------------------------------------ conversa com o Fiado na rua
static func pode() -> bool: return ng() and GS.step == "semana" and provas() < 5 and int(GS.f("ng_prova_dia", 0)) != int(GS.f("dia", 2))

static func aviso() -> void:
	if pode() and int(GS.f("ng_aviso", 0)) != int(GS.f("dia", 2)):
		GS.setf("ng_aviso", int(GS.f("dia", 2)))
		GS.toast.emit("O Fiado tá latindo lá na rua. Parece que é com você.", "info")

static func fala(S, M) -> void:
	if pode() and M.map_id == "rua": await prova(S, M); return
	var d: int = int(GS.f("dia", 2))
	if PLANTADA.has(d) and int(GS.f("cara_dia", 0)) != d:
		GS.setf("cara_dia", d); await M.narrate(String(PLANTADA[d])); return
	await M.say(GS.current, ["O Fiado abana o rabo. Ele sabe de tudo, mas não fala. O único discreto do bairro.", "O Fiado te olha como quem diz: 'eu sei o que você fez'."][randi() % 2])

static func prova(_S, M) -> void:
	var n := provas(); GS.setf("ng_prova_dia", int(GS.f("dia", 2)))
	var f = P.quem(M, "fiado"); var c: Vector2 = f.global_position if f != null else Vector2.ZERO
	Sfx.play("latido", -4); await P.pula(f, 2)
	match n:
		0:
			await M.narrate("O Fiado te puxou pela barra da calça até o terreno baldio. Na coleira dele tem uma chave. Velha, pesada, com uma etiqueta: número um, tudo.")
			Sfx.play("chave", -4)
		1:
			if P.liga(M): P.treme(f, 1.2, 3.0)
			Sfx.play("meme_scratch", -8)
			await M.narrate("O Fiado cavou, cavou e desenterrou uma lata de biscoito. Dentro, quarenta anos de recibo: recebi um espetinho, referente ao aluguel. Assinado com uma pata.")
		2:
			var b = await P.entra(M, "beto", c + Vector2(250, 6), c + Vector2(52, 6), 120.0); P.vira(b, f)
			await M.narrate("Atrás do poste, o Beto do Rolo tá de cabeça baixa, falando fininho. Com o cachorro.")
			await M.say("beto", "Bom dia, doutor. O relatório do mês tá aqui, com cheirinho de linguiça... Ôrra! Que cê tá olhando, véio? Tava falando sozinho, porra!")
			Sfx.play("meme_bonk", -6); await _some(M, "beto", b, c + Vector2(420, 20))
		3:
			await M.narrate("O Fiado saiu com um espetinho na boca. O Cícero viu tudo e nem correu atrás.")
			var ja = P.quem(M, "cicero"); var pc: Vector2 = ja.global_position if ja != null else Vector2.ZERO
			var ci = await P.entra(M, "cicero", c + Vector2(250, 8), c + Vector2(54, 8), 120.0)
			await M.say("cicero", "Robano? Robano nada, visse! Esse aí só leva o que é dele. Todo dia, seis da tarde em ponto, desde o tempo de painho.")
			await _some(M, "cicero", ci, c + Vector2(420, 20), pc)
		_:
			var jd = P.quem(M, "dirceu"); var pd: Vector2 = jd.global_position if jd != null else Vector2.ZERO
			var di = await P.entra(M, "dirceu", c + Vector2(250, 8), c + Vector2(54, 8), 90.0)
			await M.say("dirceu", "Quarenta anos de cartório, eu vi cada coisa. A Dona Filomena era dona de tudo isso aqui. Morreu sem filho e deixou o bairro inteiro pro cachorro.")
			Sfx.play("meme_boom", -6); M.shake(4.0, 0.3)
			await M.say("dirceu", "E cachorro tem filho, né? O filho teve filho. Esse caramelo aí é a quinta geração. Eu mesmo carimbei a patinha.")
			await _some(M, "dirceu", di, c + Vector2(420, 20), pd)
	GS.setf("ng_provas", n + 1)
	GS.toast.emit(["O Fiado guardou a chave e foi dormir. Amanhã ele mostra mais.", "O Fiado enterrou a lata de novo. Conferiu duas vezes.", "O Fiado bocejou na cara do Beto. O Beto agradeceu.",
		"O Fiado comeu o espetinho em pé. Dono não tem pressa.", "O Fiado te lambeu a mão. Parece que você passou na prova."][mini(n, 4)], "xp")

## Sai de cena. Quem já morava no mapa volta pro lugar dele (volta); quem só veio pra cena some.
static func _some(M, pid: String, a, para: Vector2, volta := Vector2.ZERO) -> void:
	if not P.liga(M) or a == null: return
	await P.vai(a, para, 150.0)
	if volta != Vector2.ZERO and is_instance_valid(a): a.global_position = volta; a.face("s")
	else: M.remove_npc(pid)

# ------------------------------------------------------------ Noite da Lata: a pergunta que ninguém fez
static func tem_pergunta() -> bool: return ng() and provas() >= PRECISA

static func dono(S, M) -> void:
	var R := func(x: float, y: float) -> Vector2: return P.R(x, y)
	Sfx.music("")
	await M.say("osvaldo", "Beto, antes de contar a lata: no papel... esse bar é de quem?")
	await M.say("beto", "Eu... eu sou só o administrador, porra! O dono não gosta de aparecer!")
	Sfx.play("meme_grilo", -4)
	await M.narrate("O Beto parou a calculadora. O bar inteiro olhou pro Beto. O Beto olhou pro chão. E do chão, alguém olhou de volta.")
	var novo: bool = P.quem(M, "fiado") == null
	var f = await P.entra(M, "fiado", P.R(128, 250), P.R(118, 126), 60.0) if novo else P.quem(M, "fiado")
	Sfx.play("latido", -2); Sfx.play("meme_boom", -4); M.shake(7.0, 0.5); await P.pula(f, 2)
	var b = P.quem(M, "beto"); P.vira(b, f)
	if P.liga(M): await P.tomba(b)
	await M.say("beto", "Doutor Fiado, perdoa! Eu ia contar! Eu juro pela minha caminhonete que eu ia contar!")
	var tc: bool = P.quem(M, "cicero") == null
	if tc: await P.entra(M, "cicero", P.R(128, 250), P.R(150, 150), 130.0)
	await M.say("cicero", "Ele nunca robou espetinho, papai! Ele cobrava ALUGUEL!")
	Sfx.play("tumtss", -2); Sfx.music("bar")
	await P.todos_pulam(M, P.plateia(M), "ALUGUEL?!")
	await M.say("firmino", "Uai! E eu que já toquei o dono do bairro pra fora do bar com o chinelo!")
	if P.liga(M): await P.vai(f, (b.global_position if b != null else P.R(112, 112)) + Vector2(22, 10), 60.0)
	Sfx.play("despeja", -4)
	await M.narrate("O Fiado cheirou a ordem de despejo, levantou a perninha e deu o parecer: indeferido.")
	Sfx.play("meme_tada", -2)
	await M.say("osvaldo", "Trinta anos pagando aluguel pro Beto. E o dono dormindo no meu tapete!")
	if P.liga(M): await P.levanta(b)
	GS.setf("dono_bairro", true); GS.achieve("Achou o dono do bairro")
