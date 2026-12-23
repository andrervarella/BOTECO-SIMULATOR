extends RefCounted
class_name CenasLouco
## As loucuras encenadas (23/12/2026). `antes` = a loucura em si; `depois` = o que ela causou.
## O texto do cartão ficou curto porque o jogador acabou de VER a piada.

const P := preload("res://scripts/semana/palco.gd")

static func _perto(M, alvo) -> void:
	var me = M.player
	var lado := -1.0 if me.global_position.x <= alvo.global_position.x else 1.0
	await P.vai(me, alvo.global_position + Vector2(44.0 * lado, 4), 130.0)
	P.vira(me, alvo); P.vira(alvo, me)

static func antes(M, pid: String) -> void:
	var a = P.quem(M, pid)
	if not P.liga(M) or a == null: return
	var me = M.player
	a.set_meta("cena", true)
	await _perto(M, a)
	var pm: Vector2 = me.global_position + Vector2(0, -40)
	var pa: Vector2 = a.global_position + Vector2(0, -40)
	match pid:
		"firmino":
			await P.pula(me, 1, 22.0)
			P.grita(M, me, "SEEEIS!", 1.2, UiTheme.YELLOW)
			Sfx.play("cadeira", -2)
			for i in 3: P.joga(M, "cartas", pa, pa + Vector2(-70 + 70 * i, 46), 70.0, 0.6, 24.0, false, 1.5)
			P.treme(a, 0.5)
			await M.wait(0.9)
		"gumercindo":
			await P.joga(M, "cuia", pa, pm, 24.0, 0.3, 18.0, false, 0.0)
			P.grita(M, me, "Tá frio.", 1.2)
			await M.wait(0.8)
			Sfx.play("meme_grilo", -4)
			await M.wait(1.1)
		"genivaldo":
			await P.joga(M, "copo", pa, pm, 20.0, 0.25, 14.0, false, 0.0)
			P.grita(M, me, "GLUP!", 0.9)
			await P.pula(me, 1, 8.0)
			P.grita(M, a, "...", 0.9)
			await M.wait(0.9)
		"naldo":
			await P.joga(M, "microfone", pa, pm, 28.0, 0.3, 20.0, false, 0.5)
			P.grita(M, me, "LÁÁÁ LAIÁÁÁ...", 1.5, UiTheme.YELLOW)
			await P.treme(me, 0.9, 3.0)
		"beto":
			P.grita(M, me, "Um real.", 1.0)
			await P.joga(M, "nota", pm, pa, 30.0, 0.45, 18.0, false, 1.0)
			P.grita(M, a, "Um... real?", 1.0)
			await P.treme(a, 0.7)
		"nelsinho":
			var mg := P.objeto(M, "megafone", pm + Vector2(10, 8), 26.0); mg.z_index = 5
			P.grita(M, me, "ATENÇÃO, BAIRRO!", 1.3, UiTheme.YELLOW)
			await P.pula(a, 2, 10.0)
			mg.queue_free()
	if is_instance_valid(a): a.remove_meta("cena")

static func depois(M, pid: String, deu: bool) -> void:
	var a = P.quem(M, pid)
	if not P.liga(M) or a == null: return
	var me = M.player
	var casa: Vector2 = a.global_position
	var meu: Vector2 = me.global_position
	var pa: Vector2 = casa + Vector2(0, -40)
	var pm: Vector2 = meu + Vector2(0, -40)
	a.set_meta("cena", true)
	match pid:
		"firmino":
			if deu:
				var ch: Sprite2D = await P.joga(M, "chapeu", pa + Vector2(0, -20), casa + Vector2(24, 2), 46.0, 0.4, 26.0, true, 1.0)
				await P.vai(a, P.saida(M, a), 170.0)
				await M.wait(0.5)
				await P.volta(M, a, casa, "Vim só buscar o chapéu.")
				if is_instance_valid(ch): ch.queue_free()
				await M.wait(1.0)
			else:
				P.grita(M, a, "Cardápio, sô!", 1.2)
				await P.vai(a, a.global_position.lerp(meu, 0.35), 40.0)
				await P.treme(me, 0.5)
				await P.vai(a, casa, 60.0)
		"gumercindo":
			if deu:
				await P.pula(a, 2)
				await P.joga(M, "cuia", pa, pm, 34.0, 0.4, 18.0, false, 0.0)
				P.grita(M, me, "Agora tá quente.", 1.1)
				await M.wait(1.1)
			else:
				await _perseguicao(M, a, me, meu)
				await P.vai(a, casa, 90.0)
		"genivaldo":
			if deu:
				await P.vai(a, meu + Vector2(16 if casa.x > meu.x else -16, 1), 60.0)
				P.grita(M, a, "BUÁÁÁ!", 1.2)
				P.treme(me, 0.9, 1.5)
				await P.treme(a, 0.9, 1.5)
				await P.vai(a, casa, 50.0)
			else:
				for b in P.plateia(M, [pid]): P.vira(b, me); P.grita(M, b, "LADRÃO!", 1.0)
				await P.pula(a, 3, 10.0)
				await P.treme(me, 0.4)
		"naldo":
			if deu:
				P.grita(M, me, "LAIÁÁÁ!", 1.0, UiTheme.YELLOW)
				P.pula(a, 4, 10.0); P.pula(me, 4, 10.0)
				await P.todos_pulam(M, P.plateia(M, [pid]), "LAIÁÁÁ!", 4)
			else:
				Sfx.play("latido", -6)
				var f = P.quem(M, "fiado"); var novo: bool = f == null
				if novo: f = await P.entra(M, "fiado", P.saida(M, me), meu + Vector2(-46, 10), 170.0)
				P.grita(M, f, "AUUUUU!", 1.4)
				await M.wait(0.7)
				await P.todos_pulam(M, P.plateia(M, [pid]), "AUUUUU!", 2)
				if novo and is_instance_valid(f):
					await P.vai(f, P.saida(M, f), 170.0)
					M.remove_npc("fiado")
		"beto":
			if deu:
				Sfx.play("moedas", -4)
				P.pula(a, 2); await P.pula(me, 2)
			else:
				await P.joga(M, "aviso", pa, pm, 34.0, 0.4, 14.0, false, 1.0)
				P.grita(M, me, "Eu nem tenho esse celular.", 1.3)
				await M.wait(1.2)
		"nelsinho":
			if deu:
				await P.roda(a, 2, 0.3)
				Sfx.play("moedas", -4)
				await P.joga(M, "nota", pa, pm, 34.0, 0.4, 14.0, false, 1.0)
			else:
				for b in P.plateia(M, [pid]): P.vira(b, me); P.grita(M, b, "Paga!", 1.0)
				P.pula(a, 2)
				await P.treme(me, 0.8)
	if is_instance_valid(a): a.remove_meta("cena"); a.face("s")
	me.face("s")

## Corre em volta, com o outro atrás. Acaba em tombo.
static func _perseguicao(M, atras, foge, fim: Vector2) -> void:
	# no bar a corrida é em volta da mesa de sinuca; na rua, em volta de nada mesmo
	var pts := [P.R(142, 140), P.R(48, 140), P.R(48, 214), P.R(142, 214)]
	if M.map_id != "bar": pts = [fim + Vector2(-90, 0), fim + Vector2(-90, 40), fim + Vector2(60, 40), fim + Vector2(60, 0)]
	P.grita(M, foge, "Era brincadeira!", 1.2)
	await P.vai(foge, pts[0], 190.0)
	for i in range(1, 6):
		P.vai(atras, pts[(i + 3) % 4], 180.0)
		await P.vai(foge, pts[i % 4], 200.0)
	await P.tomba(foge)
	await M.wait(0.5)
	await P.levanta(foge)
	await P.vai(foge, fim, 120.0)

# ------------------------------------------------------------------ as loucuras dos menus
static func menu(M, key: String, deu: bool, chato := "") -> void:
	if not P.liga(M): return
	var me = M.player
	var meu: Vector2 = me.global_position
	match key:
		"chato":      # "FOGO!"
			P.grita(M, me, "FOGOOO!", 1.4, Color("ff9d6b"))
			Sfx.play("meme_apito", -4)
			await P.pula(me, 2)
			if deu:
				var L := P.plateia(M); var casas := {}
				for b in L: casas[b] = b.global_position; P.grita(M, b, ["AAAH!", "Minha cerveja!", "FOGO?!"][randi() % 3], 0.9); P.vai(b, P.saida(M, b) + Vector2(randf_range(-14, 14), 0), randf_range(150, 210))
				M.shake(4, 0.6)
				await M.wait(2.0)
				var nch = P.quem(M, chato)
				for b in L:
					if is_instance_valid(b) and b != nch: P.vai(b, casas[b], randf_range(110, 150))
				if nch: nch.visible = false
				await M.wait(1.9)
				if nch and is_instance_valid(nch): nch.global_position = casas.get(nch, nch.global_position); nch.visible = true; nch.visible = false; M.remove_npc(chato)
			else:
				var g = P.quem(M, "genivaldo")
				if g: await P.joga(M, "copo", g.global_position + Vector2(0, -40), meu + Vector2(0, -40), 50.0, 0.45, 16.0)
				Sfx.play("derrama", -2)
				P.grita(M, me, "Tá gelada!", 1.2)
				await P.treme(me, 0.8)
		"cobrar":     # caderneta lida em cima da mesa
			await P.pula(me, 1, 26.0)
			me.position.y -= 12.0
			P.grita(M, me, "PÁGINA UM!", 1.1, UiTheme.YELLOW)
			await M.wait(1.1)
			if deu:
				for b in P.plateia(M):
					P.joga(M, "nota", b.global_position + Vector2(0, -40), meu + Vector2(randf_range(-20, 20), 6), 50.0, randf_range(0.4, 0.8), 13.0)
				Sfx.play("moedas", -2)
				await M.wait(1.0)
			else:
				P.grita(M, me, "...essa é a minha.", 1.3)
				await P.treme(me, 0.9)
				await P.todos_pulam(M, P.plateia(M), "HAHAHA!", 2)
			me.global_position = meu
		"lata_osv":
			P.grita(M, me, "OUVIRAM DO IPIRAAA...", 1.5, UiTheme.YELLOW)
			for b in P.plateia(M): P.treme(b, 1.0); if randf() < 0.5: P.grita(M, b, "Para!", 1.0)
			await M.wait(1.2)
			if deu:
				for b in P.plateia(M): P.joga(M, "nota", b.global_position + Vector2(0, -40), meu + Vector2(0, -20), 46.0, randf_range(0.35, 0.7), 12.0)
				Sfx.play("moedas", -2); await M.wait(0.8)
			else: await P.todos_pulam(M, P.plateia(M), "ÀS MARGENS PLÁCIDAAAS", 2)
		"bira_menu":
			P.grita(M, me, "GOOOOOL!", 1.5, UiTheme.YELLOW)
			await P.pula(me, 3)
			if deu: await P.todos_pulam(M, P.plateia(M), "GOL?!", 3)
			else:
				var bi = P.quem(M, "bira")
				if bi: P.grita(M, bi, "Desliguei.", 1.2)
				await M.wait(1.2)
		"jurandir":
			var j = P.quem(M, "jurandir")
			if j == null: return
			var cj: Vector2 = j.global_position
			await _perto(M, j)
			meu = me.global_position
			P.grita(M, j, "VALENDO!", 0.8)
			await M.wait(0.6)
			P.vai(j, cj + Vector2(-230, 0), 120.0 if deu else 190.0)
			await P.vai(me, meu + Vector2(-230, 0), 150.0 if deu else 95.0)
			if deu: await P.pula(me, 2)
			else: await P.tomba(me); await P.levanta(me)
			P.vai(j, cj, 130.0); await P.vai(me, meu, 130.0)
		"vassoura":
			var n = P.quem(M, chato)
			if n == null: return
			var v := P.objeto(M, "vassoura", meu + Vector2(14, -40), 34.0); v.z_index = 6
			P.grita(M, me, "FORA DAQUI!", 1.0, Color("ff9d6b"))
			await M.wait(0.5)
			v.queue_free()
			P.vai(n, P.R(128, 200), 170.0)
			await P.vai(me, P.R(128, 172), 185.0)
			await P.joga(M, "vassoura", me.global_position + Vector2(0, -40), n.global_position + Vector2(0, -30), 24.0, 0.3, 34.0, false, 1.0)
			M.shake(5, 0.4); await P.tomba(n)
			await M.wait(0.4)
			await P.levanta(n)
			P.grita(M, n, "Foi um prazer!", 1.0)
			await P.pula(n, 1, 6.0)
			await P.vai(n, P.R(128, 256), 170.0)
			M.remove_npc(chato)
			await P.vai(me, meu, 120.0)
			me.face("s")
