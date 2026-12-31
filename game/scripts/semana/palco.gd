extends RefCounted
class_name Palco
## PALCO (23/12/2026): ferramentas pra piada ACONTECER na tela em vez de ser só lida.
## Personagem anda, pula, treme, tomba, joga objeto e solta um balãozinho curto. Tudo com os sprites do jogo.
## No robô (M.auto) nada disso roda: a história e os números são os mesmos com ou sem a cena.

const Actor := preload("res://scripts/actor.gd")
const PROP := "res://assets/props/cena/%s.png"

static func liga(M) -> bool: return not M.auto and M.map_data.has("ysort")
static func R(x: float, y: float) -> Vector2: return Vector2(x * 1.5, y * 1.5)

## O personagem em cena: o jogador, se for ele, ou quem está no mapa.
static func quem(M, pid: String) -> Node2D:
	if pid == GS.current: return M.player
	var n = M.npc(pid)
	return n if n != null and is_instance_valid(n) else null

## Põe em cena alguém que não está no mapa (entra andando de `de` até `para`).
static func entra(M, pid: String, de: Vector2, para: Vector2, spd := 80.0) -> Node2D:
	if not liga(M): return null
	var a = quem(M, pid)
	if a == null: a = M.add_npc(pid, de, "s")
	a.set_meta("cena", true)
	a.global_position = de
	await a.walk_to(para, spd)
	return a

static func vai(a, para: Vector2, spd := 90.0) -> void:
	if a == null or not is_instance_valid(a): return
	a.set_meta("cena", true)
	await a.walk_to(para, spd)
	if is_instance_valid(a): a.remove_meta("cena")

static func vira(a, para) -> void:
	if a and is_instance_valid(a) and para and is_instance_valid(para): a.face_to(para.global_position)

static func pula(a, vezes := 2, alt := 14.0) -> void:
	if a == null or not is_instance_valid(a): return
	var y: float = a.position.y
	for i in vezes:
		var tw: Tween = a.create_tween()
		var sb = a.shadow if "shadow" in a else null      # a sombra fica no chão enquanto ele sobe
		tw.tween_property(a, "position:y", y - alt, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		if sb: tw.parallel().tween_property(sb, "position:y", alt, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(a, "position:y", y, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		if sb: tw.parallel().tween_property(sb, "position:y", 0.0, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await tw.finished
		if not is_instance_valid(a): return

static func treme(a, t := 0.5, f := 2.0) -> void:
	if a == null or not is_instance_valid(a): return
	var x: float = a.position.x
	var tw: Tween = a.create_tween()
	var n := int(t / 0.04)
	for i in n: tw.tween_property(a, "position:x", x + (f if i % 2 == 0 else -f), 0.04)
	tw.tween_property(a, "position:x", x, 0.04)
	await tw.finished

## Cai de lado (e levanta com `levanta`).
static func tomba(a, lado := 1.0) -> void:
	if a == null or not is_instance_valid(a): return
	a.idle_bob = false
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "rotation", lado * PI / 2.0, 0.16).set_trans(Tween.TRANS_BACK)
	Sfx.play("tombo", -4)
	await tw.finished

static func levanta(a) -> void:
	if a == null or not is_instance_valid(a): return
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "rotation", 0.0, 0.2)
	await tw.finished
	if is_instance_valid(a): a.idle_bob = true

## Gira no próprio eixo (bobeira, tontura, dança).
static func roda(a, voltas := 1, t := 0.45) -> void:
	if a == null or not is_instance_valid(a): return
	for i in voltas * 4:
		if not is_instance_valid(a): return
		a.face(["s", "e", "n", "w"][i % 4])
		await a.get_tree().create_timer(t / 4.0).timeout
	if is_instance_valid(a): a.face("s")

## Objeto voando em arco. Devolve o sprite se `fica`, senão ele some ao chegar.
static func joga(M, nome: String, de: Vector2, para: Vector2, alt := 50.0, t := 0.45, tam := 26.0, fica := false, giros := 1.0) -> Sprite2D:
	if not liga(M): return null
	var s := objeto(M, nome, de, tam)
	s.z_index = 5
	var tw: Tween = s.create_tween()
	tw.tween_method(func(k: float):
		s.global_position = de.lerp(para, k) - Vector2(0, sin(k * PI) * alt)
		s.rotation = k * TAU * giros, 0.0, 1.0, t)
	await tw.finished
	if not is_instance_valid(s): return null
	s.z_index = 0
	if not fica: s.queue_free(); return null
	return s

static func objeto(M, nome: String, pos: Vector2, tam := 26.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(PROP % nome)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var k: float = tam / float(maxi(s.texture.get_width(), 1))
	s.scale = Vector2(k, k)
	M.map_data["ysort"].add_child(s)
	s.global_position = pos
	return s

## Balãozinho curto em cima do personagem (some sozinho, não pede toque).
static func grita(M, a, texto: String, t := 1.3, cor := UiTheme.CREAM) -> void:
	if not liga(M) or a == null or not is_instance_valid(a): return
	var velho = a.get_node_or_null("balaozinho")
	if velho: velho.name = "x"; velho.queue_free()
	var p := PanelContainer.new(); p.name = "balaozinho"
	var st := UiTheme.box(cor, Color("3a2012"), 2, 7, 1.0)
	st.content_margin_top = 1; st.content_margin_bottom = 1; st.content_margin_left = 6; st.content_margin_right = 6
	p.add_theme_stylebox_override("panel", st)
	var l := UiTheme.label(texto, 15, Color("3a2012"), 0)
	l.add_theme_color_override("font_color", Color("3a2012"))
	p.add_child(l); p.z_index = 40; p.z_as_relative = false
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.add_child(p)
	p.reset_size()
	var base := Vector2(-p.size.x / 2.0, -98)
	p.position = base; p.pivot_offset = Vector2(p.size.x / 2.0, p.size.y); p.scale = Vector2(0.2, 0.2)
	var tw: Tween = p.create_tween()
	tw.tween_property(p, "scale", Vector2(1.12, 1.12), 0.1); tw.tween_property(p, "scale", Vector2.ONE, 0.07)
	tw.tween_interval(t); tw.tween_property(p, "modulate:a", 0.0, 0.18); tw.tween_callback(p.queue_free)

## Todo mundo do mapa, menos os citados (e menos o cachorro, se `sem_fiado`).
static func plateia(M, menos: Array = [], sem_fiado := true) -> Array:
	var L := []
	for pid in M.npcs:
		if menos.has(pid) or (sem_fiado and pid == "fiado"): continue
		if is_instance_valid(M.npcs[pid]): L.append(M.npcs[pid])
	return L

static func todos_pulam(M, L: Array, texto := "", vezes := 2) -> void:
	for a in L:
		if texto != "" and randf() < 0.6: grita(M, a, texto, 0.9)
		pula(a, vezes, randf_range(8.0, 16.0))
	await M.wait(0.25 * vezes + 0.35)

## Câmera olha pra outro lugar (Vector2.INF devolve pro jogador).
static func olha(M, p := Vector2.INF, t := 0.5) -> void:
	if not liga(M): return
	M.cam_alvo = p
	await M.wait(t)

## Some com quem fugiu e traz de volta depois, com uma desculpa pequena.
static func volta(M, a, pos: Vector2, texto := "") -> void:
	if a == null or not is_instance_valid(a): return
	await vai(a, pos, 120.0)
	a.face("s")
	if texto != "": grita(M, a, texto, 1.1)

static func saida(M, a) -> Vector2:
	if M.map_id == "rua": return a.global_position + Vector2(430 if a.global_position.x < 1300 else -430, 0)
	return R(128, 252)
