extends RefCounted
class_name Abre
## OS PRIMEIROS MINUTOS, ENCENADOS (23/12/2026): risada antes do primeiro parágrafo.

const P := preload("res://scripts/semana/palco.gd")
const DP := preload("res://scripts/semana/despejo.gd")
const VO := preload("res://scripts/semana/volta.gd")
const MALA := Vector2(345, 652)

## O ônibus chega, cospe o Adilson, cospe a mala e vai embora. O Fiado dá as boas-vindas.
static func chegada(M) -> void:
	if not P.liga(M): return
	var pl = M.player
	var ponto := Vector2(170, 622)
	pl.visible = false
	pl.global_position = ponto
	M.hud.visible = false
	await M.get_tree().process_frame   # a mala do mapa só aparece depois de cair do ônibus
	var ja = M.map_data["ysort"].get_node_or_null("mala")
	if ja: ja.name = "x"; ja.queue_free()
	var ys: Node2D = M.map_data["ysort"]
	var bus := Sprite2D.new(); bus.texture = load("res://assets/props/cena/onibus.png")
	bus.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bus.scale = Vector2(2.0, 2.0); bus.centered = false
	bus.offset = Vector2(-74, -72); bus.position = Vector2(-260, 536)
	ys.add_child(bus)
	await M.fade_in()
	Sfx.play("motor_falha", -8)
	var tw: Tween = bus.create_tween()
	tw.tween_property(bus, "position:x", 150.0, 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await tw.finished
	await M.wait(0.35)
	# cospe o Adilson
	pl.visible = true; pl.global_position = Vector2(236, 548)
	var voa: Tween = pl.create_tween()
	voa.tween_method(func(k: float): pl.global_position = Vector2(236, 548).lerp(ponto + Vector2(40, 6), k) - Vector2(0, sin(k * PI) * 46.0); pl.rotation = k * PI / 2.0, 0.0, 1.0, 0.45)
	await voa.finished
	Sfx.play("tombo", 0); M.shake(5, 0.3)
	await M.wait(0.5)
	# cospe a mala, na cabeça dele
	await P.joga(M, "mala", Vector2(236, 520), pl.global_position + Vector2(20, -14), 60.0, 0.5, 34.0, false, 1.0)
	Sfx.play("meme_bonk", 0)
	await P.joga(M, "mala", pl.global_position + Vector2(20, -14), MALA, 34.0, 0.35, 34.0, false, 1.0)
	mala(M)
	P.joga(M, "cueca", MALA + Vector2(0, -20), MALA + Vector2(34, 8), 60.0, 0.7, 20.0, false, 2.0)
	Sfx.play("motor_falha", -8)
	var sai: Tween = bus.create_tween()
	sai.tween_property(bus, "position:x", 1100.0, 1.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	sai.tween_callback(bus.queue_free)
	await M.wait(0.5)
	await P.levanta(pl)
	pl.face("e")
	# o Fiado chega, cheira a mala e... dá as boas-vindas
	var f = await P.entra(M, "fiado", MALA + Vector2(330, 10), MALA + Vector2(26, 4), 190.0)
	await M.wait(0.35)
	Sfx.play("derrama", -4)
	P.grita(M, f, "Pssssss...", 1.3)
	await M.wait(1.0)
	P.grita(M, pl, "NA MINHA MALA NÃO!", 1.4, Color("ff9d6b"))
	await P.pula(pl, 2)
	Sfx.play("latido", -4)
	P.vai(f, MALA + Vector2(420, -20), 200.0)
	await M.wait(0.9)
	M.hud.visible = true

## A mala fica no chão até o jogador ir buscar (é a primeira coisa que ele faz no jogo).
static func mala(M) -> void:
	if GS.step != "a1_mala" or not M.map_data.has("ysort"): return
	var ys: Node2D = M.map_data["ysort"]
	if ys.get_node_or_null("mala"): return
	var s := P.objeto(M, "mala_aberta", MALA, 40.0)
	s.name = "mala"; s.centered = false
	s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())

## Primeira vitória do jogo: achar dois reais e um recado da ex.
static func pega_mala(M) -> void:
	var s = M.map_data["ysort"].get_node_or_null("mala")
	if s: s.queue_free()
	Sfx.play("moedas", -3)
	if P.liga(M):
		await P.joga(M, "nota", MALA + Vector2(0, -10), M.player.global_position + Vector2(0, -50), 40.0, 0.4, 20.0)
		await P.pula(M.player, 2)
	GS.add_money(2.0, "adilson", "no fundo da mala")
	GS.step = "a1_intro"
	await M.desfecho("Dois reais e um recado", "No fundo da mala tinha uma nota de dois e um bilhete da ex: 'É o que você vale. Traz o troco.'", {"moral": 5, "coragem": 5}, "", "adilson")
	M.refresh_objective()

# ------------------------------------------------------------------ TERÇA: o aviso de despejo, ao vivo
static func terca(S, M) -> void:
	VO.do_primeiro_dia()
	if not P.liga(M) or M.map_id != "rua":
		for t in DP.AVISO: await M.narrate(t)
		return
	var porta := Vector2(642, 376)
	await P.olha(M, Vector2(600, 420), 0.7)
	var b = await P.entra(M, "beto", porta + Vector2(250, 20), porta + Vector2(-4, 4), 120.0)
	b.face("n")
	Sfx.play("carta", -2)
	var av := P.objeto(M, "aviso", porta + Vector2(-46, -52), 26.0); av.z_index = 3
	await P.pula(b, 1, 6.0)
	Sfx.say("beto", "aviso")
	await M.narrate("AVISO DE DESPEJO: 'R$ 250 até domingo ou aqui vira BETO CELULARES & CAPINHAS. PS: aceito Pix.'")
	var o = await P.entra(M, "osvaldo", porta + Vector2(0, -14), porta + Vector2(-46, 6), 90.0)
	o.face("n")
	await M.wait(0.5)
	P.grita(M, o, "...", 0.7)
	await M.wait(0.8)
	P.vira(o, b)
	Sfx.play("soco_mesa", -4); av.queue_free()
	P.grita(M, o, "CAPINHA?!", 1.2, Color("ff9d6b"))
	await P.pula(o, 2)
	P.grita(M, b, "Domingo, hein!", 1.0)
	P.vai(b, porta + Vector2(520, 40), 190.0)
	await M.wait(0.35)
	for i in 2:
		P.joga(M, "chinelo", o.global_position + Vector2(0, -40), porta + Vector2(230 + 120 * i, 14), 70.0, 0.6, 22.0, false, 3.0)
		Sfx.play("desliza", -4)
		await M.wait(0.55)
	Sfx.play("meme_bonk", -2)
	await M.wait(0.5)
	await M.narrate("O Osvaldo pendurou uma lata no balcão: 'SALVE O BAR'. Meta: R$ 250 até domingo. O primeiro depósito foi um botão.")
	await P.vai(o, porta + Vector2(0, -14), 80.0)
	M.remove_npc("osvaldo"); M.remove_npc("beto")
	await P.olha(M, Vector2.INF, 0.5)

# ------------------------------------------------------------------ segunda: a sogra aparece mesmo
static func jurema_corre(M) -> void:
	var n = P.quem(M, "nelsinho")
	if not P.liga(M) or n == null: return
	var pn: Vector2 = n.global_position
	var j = await P.entra(M, "jurema", pn + Vector2(-330, 14), pn + Vector2(-90, 8), 170.0)
	Sfx.grito("jurema", "grito", 1.0)
	P.grita(M, j, "NELSIIINHO! CABRA SAFADO!", 1.9, Color("ff9d6b"))
	M.shake(4, 0.3)
	await M.wait(0.5)
	P.grita(M, n, "Ih, rapá.", 0.8)
	P.vai(j, pn + Vector2(560, 8), 175.0)
	await P.vai(n, pn + Vector2(640, 0), 195.0)
	M.remove_npc("jurema")

static func hercules(M, deu: bool) -> void:
	if not P.liga(M): return
	var a = M.player
	var L := []
	for i in 3: L.append(_caixa(M, a, i))
	P.grita(M, a, "HNNNNG!", 1.2)
	await P.treme(a, 0.9, 1.5)
	if deu:
		await P.vai(a, a.global_position + Vector2(40, 0), 45.0)
		await P.todos_pulam(M, P.plateia(M), "ÊÊÊ!", 2)
		for s in L: s.queue_free()
		Sfx.play("cadeira", 0); M.shake(5, 0.4)
	else:
		for s in L: s.queue_free()
		Sfx.play("cadeira", 0); M.shake(5, 0.4)
		await P.tomba(a); await M.wait(0.6); await P.levanta(a)

static func _caixa(_M, a, i: int) -> Sprite2D:
	var s := Sprite2D.new(); s.texture = load("res://assets/props/engradado.png")
	s.position = Vector2(0, -74 - 17 * i); a.add_child(s)
	return s

static func sacode(M, pid: String, deu: bool) -> void:
	var n = P.quem(M, pid)
	if not P.liga(M) or n == null: return
	await P.vai(M.player, n.global_position + Vector2(-34, 2), 110.0)
	n.idle_bob = false
	var y: float = n.position.y
	var tw: Tween = n.create_tween().set_parallel(true)
	tw.tween_property(n, "rotation", PI, 0.3); tw.tween_property(n, "position:y", y - 70.0, 0.3)
	await tw.finished
	P.treme(M.player, 1.0)
	for i in (5 if deu else 1):
		if deu: P.joga(M, "nota", n.global_position, n.global_position + Vector2(randf_range(-40, 40), 74), 10.0, 0.4, 14.0)
		await P.treme(n, 0.2, 4.0)
	if not deu: P.grita(M, M.player, "AI, MINHA COLUNA!", 1.3, Color("ff9d6b"))
	n.position.y = y
	Sfx.play("tombo", -2)
	n.rotation = PI / 2.0
	await P.levanta(n)
