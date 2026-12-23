extends RefCounted
class_name BetoRondas
## O BETO RONDA O BAR (22/12/2026): uma cena curta por manhã, na porta do bar, no lugar do aviso só escrito.
## Cada dia ele olha mais pro BIGODE do que pro bar. Quem prestar atenção entende o domingo antes do domingo.
## Quarta: elogia o bigode. Quinta: mede a parede e o bigode. Sexta: ensaia o discurso. Sábado: compra navalha.
## Domingo: se ninguém descobriu nada, o Firmino dá a última pista.

const P := preload("res://scripts/semana/palco.gd")
const DP := preload("res://scripts/semana/despejo.gd")
const PORTA := Vector2(642, 376)

## o mesmo conteúdo, em uma linha, pra quando a cena não pode rodar
const RESUMO := {
	3: "O Beto do Rolo enfiou um panfleto debaixo da porta do bar: 'EM BREVE: CAPINHA COM GLITTER'. Na saída, elogiou o bigode do Osvaldo. Ninguém pediu.",
	4: "O Beto apareceu com uma trena. Mediu a parede do bar. Depois mediu o bigode do Osvaldo.",
	5: "O Beto tá na calçada, ensaiando um discurso pra domingo. Na frente dele, uma cadeira vazia com um pincel de barba em cima.",
	6: "O Beto passou assobiando com uma navalha nova no bolso. O Beto não tem barba.",
	7: "Domingo. Hoje à noite o Beto vem contar a lata. E ele passou perfume.",
}

static func cena(M, d: int) -> void:
	if not RESUMO.has(d): return
	GS.setf("beto_ronda", d)
	if not P.liga(M) or M.map_id != "rua":
		await M.narrate(String(RESUMO[d]))
	else:
		var casa := {}   # quem já tava na rua volta pro lugar dele depois
		for pid in ["beto", "osvaldo", "firmino", "fiado"]:
			if M.npc(pid) != null: casa[pid] = M.npc(pid).global_position
		await P.olha(M, Vector2(620, 420), 0.6)
		match d:
			3: await _panfleto(M)
			4: await _trena(M)
			5: await _ensaio(M)
			6: await _navalha(M)
			7: await _domingo(M)
		for pid in ["beto", "osvaldo", "firmino", "fiado"]:
			if M.npc(pid) != null and M.npc(pid).get_node_or_null("na_mao"): M.npc(pid).get_node("na_mao").queue_free()
			if casa.has(pid):
				if M.npc(pid) != null: M.npc(pid).global_position = casa[pid]; M.npc(pid).face("s")
			elif M.npc(pid) != null: M.remove_npc(pid)
		await P.olha(M, Vector2.INF, 0.4)
	GS.toast.emit(DP.barra() + "." + DP.ritmo(d), "info")

## Objeto na mão de quem está em cena (some junto com ele, ou quando a cena acaba).
static func _na_mao(a, nome: String) -> Sprite2D:
	var s := Sprite2D.new(); s.texture = load(P.PROP % nome); s.name = "na_mao"
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2(0.55, 0.55); s.position = Vector2(-15, -32); s.z_index = 1
	a.add_child(s)
	return s

static func _panfleto(M) -> void:
	var b = await P.entra(M, "beto", PORTA + Vector2(260, 20), PORTA + Vector2(14, 4), 130.0)
	b.face("n"); Sfx.play("carta", -2)
	var pf := P.objeto(M, "aviso", PORTA + Vector2(-20, -2), 18.0)
	await P.pula(b, 1, 5.0)
	var o = await P.entra(M, "osvaldo", PORTA + Vector2(-30, -14), PORTA + Vector2(-46, 6), 90.0)
	P.vira(o, b); P.vira(b, o)
	await M.wait(0.5)
	P.grita(M, b, "...", 0.8)
	await M.wait(0.9)
	await M.say("beto", "Bonito esse bigode, véio.")
	P.grita(M, o, "Quê?", 0.9)
	await P.pula(o, 1, 8.0)
	await M.say("beto", "Nada não. Lê o panfleto, porra. Tem glitter.")
	pf.queue_free()
	await P.vai(b, PORTA + Vector2(420, 30), 170.0)

static func _trena(M) -> void:
	var o = await P.entra(M, "osvaldo", PORTA + Vector2(-30, -14), PORTA + Vector2(-60, 8), 100.0)
	var b = await P.entra(M, "beto", PORTA + Vector2(280, 16), PORTA + Vector2(70, 2), 130.0)
	b.face("n")
	var tr: Sprite2D = _na_mao(b, "trena")
	for i in 3:
		Sfx.play("meme_scratch", -14)
		await P.vai(b, PORTA + Vector2(70 - 34 * (i + 1), 2), 70.0)
	P.vira(o, b)
	await M.say("beto", "Dois metro e dez de parede. E...")
	P.vira(b, o)
	await P.vai(b, o.global_position + Vector2(30, 0), 40.0)
	Sfx.play("meme_grilo", -8)
	P.vira(b, o); P.treme(o, 0.4, 1.0)
	await M.wait(0.8)
	await M.say("beto", "...nove centímetro.")
	Sfx.play("meme_boing", -4)
	await P.pula(o, 1, 12.0)
	await M.say("osvaldo", "Nove centímetro de QUÊ, Beto?!")
	P.grita(M, b, "Tchau!", 0.8)
	tr.queue_free()
	await P.vai(b, PORTA + Vector2(460, 30), 210.0)

static func _ensaio(M) -> void:
	var b = await P.entra(M, "beto", PORTA + Vector2(300, 60), PORTA + Vector2(30, 48), 130.0)
	b.face("s")
	_na_mao(b, "pincel")
	await M.say("beto", "Boa noite, povo. Não... Boa NOITE, povo! Vim buscar o que é meu!")
	await P.pula(b, 1, 10.0)
	P.grita(M, b, "Isso. Ficou bom.", 1.2)
	await M.wait(1.0)
	Sfx.play("latido", -4)
	var c = await P.entra(M, "fiado", PORTA + Vector2(-180, 60), PORTA + Vector2(-8, 54), 150.0)
	P.vira(b, c)
	P.grita(M, c, "...", 0.8)
	await M.wait(0.9)
	await M.say("beto", "Tá olhando o quê, vira-lata? Isso é ENSAIO, porra!")
	P.vai(b, PORTA + Vector2(470, 40), 180.0)
	await P.vai(c, PORTA + Vector2(300, 60), 140.0)
	if M.npc("fiado") != null: M.npc("fiado").face("s")

static func _navalha(M) -> void:
	var b = await P.entra(M, "beto", PORTA + Vector2(420, 60), PORTA + Vector2(90, 56), 80.0)
	var pl = M.player
	var volta: Vector2 = pl.global_position
	pl.global_position = PORTA + Vector2(-120, 60)
	await P.vai(pl, PORTA + Vector2(40, 58), 90.0)
	P.vira(pl, b); P.vira(b, pl)
	_na_mao(b, "navalha")
	Sfx.play("carta", -4)
	await M.say("adilson", "Navalha nova, Beto? Pra quê?")
	await M.say("beto", "Pra fazer a barba, véio.")
	P.grita(M, pl, "...", 0.8)
	await M.wait(0.9)
	await M.say("adilson", "Mas tu não tem barba, Beto.")
	P.treme(b, 0.5, 1.5)
	await M.say("beto", "Quem falou que é a minha?")
	Sfx.play("meme_boom", -8)
	await P.vai(b, PORTA + Vector2(-360, 60), 120.0)
	pl.global_position = volta; pl.face("s")

static func _domingo(M) -> void:
	if int(GS.f("beto_pistas", 0)) == 0:
		var f = await P.entra(M, "firmino", PORTA + Vector2(-240, 50), PORTA + Vector2(-10, 40), 70.0)
		f.face("s")
		await M.say("firmino", "Cuidado hoje, minino. Homem que espera vinte e oito anos num vem por causa de parede, não, sô.")
		await P.vai(f, PORTA + Vector2(-240, 50), 70.0)
	else:
		var b = await P.entra(M, "beto", PORTA + Vector2(300, 40), PORTA + Vector2(60, 40), 90.0)
		b.face("s"); await P.roda(b, 1, 0.8)
		P.grita(M, b, "É HOJE!", 1.4, Color("ff9d6b"))
		Sfx.play("vitoria", -10)
		await P.pula(b, 3)
		await P.vai(b, PORTA + Vector2(420, 40), 170.0)
