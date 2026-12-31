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
	GS.step = "a1_cueca" if P.liga(M) else "a1_intro"
	if not P.liga(M): GS.give("Cueca da sorte")
	GS.setf("cueca_nel")
	await M.desfecho("Dois reais e um recado", "No fundo da mala tinha uma nota de dois e um bilhete da ex: 'É o que você vale. Traz o troco.'", {"moral": 5, "coragem": 5}, "", "adilson")
	M.refresh_objective()
	if P.liga(M): await corre(M)

## Primeira ação do jogo: o Fiado leva a cueca da sorte e o jogador corre atrás. Ensina a andar sem falar que está ensinando.
## Acaba com a cueca no chapéu do Nelsinho, que já puxa a conversa da bicicleta.
const FUGA := [Vector2(640, 592), Vector2(780, 540), Vector2(560, 530)]
const PROVOCA := ["AU!", "*balança o rabo*", "*rosna de brincadeira*", "AU AU!"]
static func corre(M) -> void:
	if GS.step != "a1_cueca" or not P.liga(M): return
	M.state = "busy"
	var pl = M.player
	var mapa = M.map_data["node"]
	Sfx.music("equilibra")
	var f = await P.entra(M, "fiado", MALA + Vector2(330, -20), MALA + Vector2(44, 2), 240.0)
	if f == null: return
	var c := P.objeto(M, "cueca", Vector2.ZERO, 26.0)
	c.get_parent().remove_child(c); f.add_child(c); c.z_index = 2
	var boca := func(): c.position = {"e": Vector2(24, -20), "w": Vector2(-24, -20), "s": Vector2(0, -14), "n": Vector2(0, -34)}.get(f.facing, Vector2(24, -20))
	boca.call()
	P.vira(f, pl); boca.call()
	Sfx.play("latido", -3)
	await M.wait(0.35)
	Sfx.say("adilson", "cu_1")
	P.grita(M, pl, "Minha cueca da sorte! Volta aqui, caramelo!", 2.2, Color("ff9d6b"))
	await P.pula(pl, 2)
	f.set_meta("cena", true)
	var i := 0
	_foge(M, f, FUGA[0], boca)
	M.state = "play"; M.refresh_objective()
	GS.toast.emit("Corre atrás dele! O dedo na esquerda anda.", "info")
	var t := 0.0; var graca := 0.0
	while i < FUGA.size():
		await M.get_tree().physics_frame
		if not is_instance_valid(f) or not is_instance_valid(mapa) or M.map_data.get("node") != mapa or GS.step != "a1_cueca": return   # saiu pro menu
		if M.state != "play" or f.has_meta("correndo"): continue
		var dt: float = M.get_physics_process_delta_time()
		t += dt; graca -= dt
		if graca <= 0.0:   # parou pra provocar
			graca = 1.5; P.vira(f, pl); boca.call(); P.grita(M, f, PROVOCA[randi() % PROVOCA.size()], 0.9); P.pula(f, 2, 7.0)
		var perto: float = 66.0 + maxf(0.0, t - 7.0) * 14.0   # quem se enrola com o direcional não fica preso
		if pl.global_position.distance_to(f.global_position) > perto: continue
		t = 0.0; i += 1; graca = 0.9
		Sfx.play("meme_boing", -5)
		match i:
			1: P.grita(M, M.npc("gumercindo"), "Corre, vivente!", 1.4)
			2: P.grita(M, M.npc("nelsinho"), "Qual foi, mermão?", 1.4)
		if i < FUGA.size(): _foge(M, f, FUGA[i], boca)
	# último pulo: em cima do Nelsinho
	M.state = "busy"; M.touch.release_all()
	var n = M.npc("nelsinho")
	var alvo: Vector2 = n.global_position + Vector2(58, 8)
	Sfx.play("latido", -2)
	await _foge(M, f, alvo, boca)
	await P.pula(f, 1, 26.0)
	c.queue_free()
	await P.joga(M, "cueca", f.global_position + Vector2(0, -30), n.global_position + Vector2(0, -82), 60.0, 0.5, 30.0, false, 2.0)
	cueca_no_chapeu(M)
	Sfx.play("meme_bonk", 0); M.shake(3, 0.2)
	n.face("s")
	await M.wait(0.7)
	f.remove_meta("cena")
	P.vai(pl, n.global_position + Vector2(52, 14), 150.0)
	await M.wait(0.5)
	P.vai(f, Vector2(930, 604), 210.0)
	GS.step = "a1_intro"
	GS.give("Cueca da sorte")
	pl.face("w"); n.face("e")
	M.refresh_objective()
	await M.story._nelsinho()
	if M.state == "busy": M.state = "play"
	M.refresh_objective()
	Sfx.music("rua")

static func cueca_no_chapeu(M) -> void:
	var n = M.npc("nelsinho")
	if not P.liga(M) or n == null or n.get_node_or_null("cueca_chapeu"): return
	var ch := P.objeto(M, "cueca", Vector2.ZERO, 32.0); ch.name = "cueca_chapeu"
	ch.get_parent().remove_child(ch); n.add_child(ch); ch.position = Vector2(0, -78); ch.z_index = 2

static func _foge(M, f, para: Vector2, boca: Callable) -> void:
	f.set_meta("correndo", true); f.set_meta("cena", true)
	P.joga(M, "fx_fumaca_leve", f.global_position, f.global_position + Vector2(0, -6), 8.0, 0.35, 26.0)
	f.facing = "e" if para.x > f.global_position.x else "w"; boca.call()
	await f.walk_to(para, 235.0)
	if is_instance_valid(f): f.remove_meta("correndo"); f.face("s"); boca.call()

# ------------------------------------------------------------------ OFICINA: o Del Rey explode, ao vivo
static func bum(M) -> void:
	if not P.liga(M): return
	var cano := Vector2(276, 204)
	var tn = P.quem(M, "tonhao")
	M.player.idle_bob = false
	await P.treme(M.player, 0.7, 2.0)
	for i in 3:
		_fumaca(M, "fx_fumaca_cinza", cano + Vector2(-10 * i, -8 * i), 44.0, 0.7)
		await M.wait(0.28)
	Sfx.play("meme_boom", 2); M.shake(12, 0.7)
	_fumaca(M, "fx_explode", cano, 120.0, 0.35)
	for i in 5: _fumaca(M, "fx_fumaca_preta", cano + Vector2(randf_range(-70, 90), randf_range(-60, 10)), randf_range(70, 120), randf_range(1.2, 2.2))
	for x in ["fx_fenda", "fx_pneu", "fx_chave13"]:
		P.joga(M, x, cano, cano + Vector2(randf_range(-110, 130), randf_range(10, 50)), 90.0, 0.8, 34.0, false, 3.0)
	# os dois ficam cobertos de poeira, com fumacinha saindo da cabeça
	for a in [M.player, tn]:
		if a == null: continue
		a.sprite.modulate = Color(0.62, 0.62, 0.66)
		P.pula(a, 1, 22.0)
		var ft: Tween = a.create_tween()   # preso ao ator: se ele sair de cena, a fumaça para junto
		for k in 6:
			ft.tween_interval(0.5); ft.tween_callback(func(): _fumaca(M, "fx_fumaca_leve", a.global_position + Vector2(randf_range(-6, 6), -74), 20.0, 0.9))
	await M.wait(0.7)
	M.player.idle_bob = true
	var f = P.quem(M, "fiado")
	if f:
		f.set_meta("cena", true)
		var k := P.objeto(M, "fx_chave13", Vector2.ZERO, 26.0)
		k.get_parent().remove_child(k); f.add_child(k); k.position = Vector2(20, -20); k.z_index = 2
		Sfx.play("latido"); P.grita(M, f, "CAIM!", 0.8)
		await f.walk_to(Vector2(192, 375), 190.0)
		M.remove_npc("fiado")
	P.vira(tn, M.player)
	await M.wait(0.4)
	for a2 in [M.player, tn]:
		if a2: a2.create_tween().tween_property(a2.sprite, "modulate", Color.WHITE, 1.2).set_delay(5.0)

static func _fumaca(M, nome: String, pos: Vector2, tam: float, t: float) -> void:
	var s := P.objeto(M, nome, pos, tam); s.z_index = 20
	var k: float = s.scale.x
	s.scale = Vector2(k, k) * 0.3; s.rotation = randf_range(-0.4, 0.4)
	var tw: Tween = s.create_tween()
	tw.tween_property(s, "scale", Vector2(k, k), t * 0.3).set_trans(Tween.TRANS_BACK)
	tw.tween_property(s, "position:y", s.position.y - 34.0, t * 0.7)
	tw.parallel().tween_property(s, "modulate:a", 0.0, t * 0.7)
	tw.tween_callback(s.queue_free)

# ------------------------------------------------------------------ OFICINA: revirar os cantos atrás da chave
static func revira(M, id: String) -> void:
	if not P.liga(M): return
	var a = M.player
	var o: Vector2 = a.global_position + {"n": Vector2(0, -34), "s": Vector2(0, 20), "e": Vector2(32, -10), "w": Vector2(-32, -10)}.get(a.facing, Vector2(0, -34))
	await P.treme(a, 0.3, 2.0)
	var sai: Array = {"bancada": ["fx_fenda", "fx_terco", "fx_pao"], "caixa": ["fx_chave13", "fx_fenda", "fx_chave13"], "mesa": ["fx_boleto", "fx_boleto", "fx_boleto"],
		"estante": ["fx_radinho", "fx_boleto"], "pneus": ["fx_pneu"]}.get(id, ["fx_fenda"])
	for x in sai:
		P.joga(M, x, o, a.global_position + Vector2(randf_range(-80, 80), randf_range(20, 56)), 70.0, 0.6, 30.0, false, 2.0)
		Sfx.play("chave", -8)
		await M.wait(0.16)
	if id == "pneus":   # a família de baratas sai de mudança
		for i in 5:
			var b := P.objeto(M, "fx_barata", o, 20.0); b.z_index = 3
			var d := Vector2(randf_range(-190, 190), randf_range(40, 120))
			b.flip_h = d.x < 0
			var tw: Tween = b.create_tween(); tw.tween_property(b, "position", b.position + d, randf_range(0.7, 1.2)); tw.tween_callback(b.queue_free)
		P.grita(M, a, "VALHA!", 1.0, Color("ff9d6b"))
		await P.pula(a, 3, 18.0)
	else: await M.wait(0.35)

## A cueca da sorte tremulando na antena do Del Rey (fecho da piada do primeiro minuto).
static func cueca_antena(M, carro: Vector2) -> void:
	if not P.liga(M): return
	var s := P.objeto(M, "cueca", carro + Vector2(62, -78), 26.0); s.z_index = 6; s.name = "cueca_antena"
	var tw: Tween = s.create_tween().set_loops()
	tw.tween_property(s, "rotation", 0.22, 0.25); tw.tween_property(s, "rotation", -0.12, 0.25)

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
	Sfx.play("carta", -2); M.clima("tensao")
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
	Sfx.play("soco_mesa", -4); av.queue_free(); M.clima("")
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
