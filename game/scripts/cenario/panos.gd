extends RefCounted
class_name Panos
## COISA QUE BALANÇA (31/12/2026): toalha da mesa, cortina de fita na porta, roupa no varal e bandeirinha.
## Pano = 1 sprite com shader (nenhum código por quadro). Bandeirinha = 3 quadros, 7 vezes por segundo, só quando está na tela.
const K := 1.5
const ART := "res://assets/cenario/%s.png"

static func poe(M) -> void:
	var root: Node2D = M.map_data["node"]
	if M.leve: para.bind(M).call_deferred()
	if M.map_id == "rua": _rua(root)
	elif M.map_id == "bar":
		# por cima do desenho do chão e por baixo de todo mundo
		var t := pano(root, "toalha", Vector2(179.5, 175) * K, K, 2.0, 26.0, 1.3); root.move_child(t, root.get_node("ysort").get_index())

## Modo leve (celular fraco): os panos ficam parados no lugar.
static func para(M) -> void:
	for s in M.map_data["node"].find_children("*", "Sprite2D", true, false):
		if s.material is ShaderMaterial and s.material.shader.resource_path.ends_with("balanco.gdshader"): s.material = null
	for c in M.map_data["node"].find_children("*", "Node2D", true, false): if c is Corda: c.n_para()

static func pano(pai: Node, nome: String, pos: Vector2, esc: float, amp: float, preso := 0.0, vel := 1.6, tira := 0.0) -> Sprite2D:
	var s := Sprite2D.new(); s.name = nome; s.texture = load(ART % nome); s.centered = false; s.position = pos; s.scale = Vector2(esc, esc)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var m := ShaderMaterial.new(); m.shader = load("res://assets/cenario/balanco.gdshader")
	for p in [["amp", amp], ["preso", preso], ["vel", vel], ["tira", tira], ["fase", fmod(pos.x * 0.013, TAU)]]: m.set_shader_parameter(p[0], p[1])
	s.material = m; pai.add_child(s); return s

static func _rua(root: Node2D) -> void:
	var g := Node2D.new(); g.name = "panos"; g.z_index = -1; root.add_child(g)      # na frente das casas, atrás das pessoas
	pano(g, "cortina", Vector2(623, 234), K, 2.0, 3.0, 1.4, 3.0)
	# varal do poste até o portão da casa da praça
	var a := Vector2(1624, 252); var b := Vector2(1892, 262)
	var c := Corda.new(); c.a = a; c.b = b; c.barriga = 12.0; g.add_child(c)
	var roupa := ["listrada", "samba", "vestido", "regata", "bermuda"]
	for i in roupa.size():
		var k := (i + 0.6) / roupa.size(); var t: Texture2D = load(ART % ("roupa_" + roupa[i]))
		var p := c.ponto(k); pano(g, "roupa_" + roupa[i], p + Vector2(-t.get_width() / 2.0, -4), 1.0, 3.0, 5.0, 1.5)
	for f in [[Vector2(298, 240), Vector2(408, 206), 16.0, 7, -1], [Vector2(466, 236), Vector2(676, 236), 7.0, 13, -1], [Vector2(2110, 250), Vector2(2248, 236), 14.0, 9, -1]]:
		var x := Corda.new(); x.a = f[0]; x.b = f[1]; x.barriga = f[2]; x.n = f[3]; x.z_index = int(f[4]) + 1; g.add_child(x)

class Corda extends Node2D:
	var a: Vector2
	var b: Vector2
	var barriga := 14.0
	var n := 0           # quantas bandeirinhas (0 = só a corda, pro varal)
	var t := randf() * 9.0
	var tick := 0.0
	static var _tx: Texture2D
	func ponto(k: float) -> Vector2: return (a.lerp(b, k) + Vector2(0, 4.0 * barriga * k * (1.0 - k))).round()
	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if _tx == null: _tx = load("res://assets/cenario/bandeirinhas.png")
		if n == 0: set_process(false); return
		var v := VisibleOnScreenNotifier2D.new(); v.rect = Rect2(a, Vector2.ZERO).expand(b).grow(30.0); add_child(v)
		v.screen_entered.connect(set_process.bind(true)); v.screen_exited.connect(set_process.bind(false)); set_process(false)
	func n_para() -> void:
		for v in get_children(): v.queue_free()
		set_process(false)
	func _process(d: float) -> void:
		t += d; tick += d
		if tick >= 0.14: tick = 0.0; queue_redraw()
	func _draw() -> void:
		var pts := PackedVector2Array()
		for i in 13: pts.append(ponto(i / 12.0))
		draw_polyline(pts, Color("2a1a14"), 1.5)
		for i in n:
			var v: float = sin(t * 1.7 - i * 0.7) * (0.6 + 0.4 * sin(t * 0.37))
			var q := 0 if v < -0.35 else (2 if v > 0.35 else 1)
			draw_texture_rect_region(_tx, Rect2(ponto((i + 0.5) / n) - Vector2(8, 1), Vector2(16.5, 19.5)), Rect2(q * 11, (i % 5) * 13, 11, 13))
