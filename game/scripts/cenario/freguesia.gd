extends Node2D
class_name Freguesia
## FREGUESES DE FUNDO (31/12/2026): montados na hora com 3 cabeças x 3 corpos x 3 camisas (27 pessoas) de UM atlas só.
## São só cenário: não conversam, não têm colisão e não entram em M.npcs. Quem tem nome sempre tem a vez: se um
## personagem da história chega no lugar deles, eles somem. Arte e recorte: arte-fonte/figurantes.py
const TAM := 1.2                       # mesmo tamanho dos personagens
const FRENTE := 0
const LADO := 1
const COSTAS := 2
const PESCOCO := [[Vector2(32, 24), Vector2(32, 25), Vector2(32, 24)], [Vector2(32, 22), Vector2(33, 22), Vector2(32, 21)], [Vector2(32, 18), Vector2(32, 19), Vector2(32, 18)]]
static func R(x: float, y: float) -> Vector2: return Vector2(x * 1.5, y * 1.5)

## [pé, vista, espelhado, corta na linha (0 = corpo inteiro), das horas, até, ordem de chegada]
static func lugares(mapa: String) -> Array:
	if mapa == "bar": return [
		[R(118, 89), COSTAS, false, 0, 9.0, 24.0], [R(196, 176), FRENTE, false, 40, 10.0, 24.0], [R(228, 203), LADO, true, 0, 11.0, 24.0],
		[R(224, 103), COSTAS, false, 0, 14.0, 24.0], [R(78, 90), FRENTE, false, 0, 16.5, 24.0], [R(165, 203), LADO, false, 0, 16.5, 24.0], [R(196, 213), COSTAS, false, 40, 17.0, 24.0]]
	if mapa == "rua": return [
		[Vector2(2314, 704), LADO, false, 0, 10.0, 24.0], [Vector2(2388, 704), LADO, true, 0, 10.0, 24.0],
		[Vector2(438, 366), FRENTE, false, 0, 16.5, 24.0], [Vector2(572, 368), FRENTE, false, 0, 17.5, 24.0]]
	return []

var M
var gente: Array = []
var ver := 0.0

static func poe(m) -> void:
	if m.auto: return
	var f := Freguesia.new(); f.name = "freguesia"; f.M = m; m.map_data["node"].add_child(f); f._monta()

func _monta() -> void:
	var h: float = GS.minutes / 60.0; var rng := RandomNumberGenerator.new()
	rng.seed = hash([M.map_id, GS.f("dia", 1), int(h / 5.0), GS.step if GS.step != "semana" else ""])      # a turma muda por dia e por turno, não a cada porta
	var saco := range(27)
	for i in range(26, 0, -1):
		var j := rng.randi_range(0, i); var x: int = saco[i]; saco[i] = saco[j]; saco[j] = x
	var ant := -1
	for l in lugares(M.map_id):
		if h < l[4] or h >= l[5]: continue
		var c := 0
		while c < saco.size() - 1 and int(saco[c]) / 9 == ant: c += 1       # vizinhos nunca com a mesma cabeça
		var id: int = saco.pop_at(c); ant = id / 9
		var p := Fregues.new(); p.cab = id / 9; p.corpo = (id / 3) % 3; p.camisa = id % 3; p.vista = l[1]; p.espelho = l[2]; p.corta = l[3]
		p.position = l[0]; M.map_data["ysort"].add_child(p); gente.append(p)
	_vez(true)

func _process(d: float) -> void:
	ver -= d
	if ver <= 0.0: ver = 0.2; _vez(false)

## Quem tem nome tem a vez. O jogador passando na frente só deixa o figurante meio transparente.
func _vez(ja: bool) -> void:
	for p in gente:
		if not is_instance_valid(p): continue
		var a := 1.0
		for pid in M.npcs:
			var n = M.npcs[pid]
			if is_instance_valid(n) and n.visible and _perto(n.global_position, p.global_position, 30.0, 22.0): a = 0.0; break
		if a > 0.0 and M.player and M.player.is_inside_tree() and _perto(M.player.global_position, p.global_position, 26.0, 16.0): a = 0.35
		p.alvo = a
		if ja: p.modulate.a = a; p.visible = a > 0.0
static func _perto(a: Vector2, b: Vector2, rx: float, ry: float) -> bool: return absf(a.x - b.x) < rx and absf(a.y - b.y) < ry

class Fregues extends Node2D:
	var cab := 0
	var corpo := 0
	var camisa := 0
	var vista := 0
	var espelho := false
	var corta := 0
	var alvo := 1.0
	var pose := 0          # 0 copo no peito, 1 bebendo, 2 gesticulando
	var rindo := false
	var dy := 0            # cabeça sobe e desce em pixel inteiro
	var t := randf_range(0.5, 4.0)
	var r := randf() * 3.0
	static var _tx: Texture2D
	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; scale = Vector2(-TAM if espelho else TAM, TAM)
		if _tx == null: _tx = load("res://assets/cenario/figurantes.png")
		if corta == 0:
			var s := Sprite2D.new(); s.texture = M_SOMBRA.sombra(); s.show_behind_parent = true; s.scale = Vector2(M_SOMBRA.LARGURA_FREGUES[corpo], 1.0); s.position = Vector2(4 if vista == LADO else 0, 0); add_child(s)
		var v := VisibleOnScreenNotifier2D.new(); v.rect = Rect2(-34, -66, 68, 70); add_child(v)
		v.screen_entered.connect(set_process.bind(true)); v.screen_exited.connect(set_process.bind(false))
	func _process(d: float) -> void:
		if modulate.a != alvo: modulate.a = move_toward(modulate.a, alvo, d * 4.0); visible = modulate.a > 0.01
		t -= d; r += d
		var n := 0
		if rindo: n = -1 if fmod(r, 0.22) < 0.11 else 0
		else: n = -1 if fmod(r, 1.9) < 0.95 else 0
		if t <= 0.0:
			rindo = false
			if pose != 0: pose = 0; t = randf_range(2.0, 5.5)
			else:
				var q := randf()
				if q < 0.45: pose = 1; t = randf_range(0.8, 1.3)
				elif q < 0.72: pose = 2; t = randf_range(0.9, 1.6)
				else: rindo = true; t = randf_range(0.9, 1.6)
			queue_redraw()
		if n != dy: dy = n; queue_redraw()
	func _cel(i: int, dx := 0.0, dy2 := 0.0) -> void:
		var h := float(corta) if corta > 0 else 64.0
		draw_texture_rect_region(_tx, Rect2(-32 + dx, (-float(corta) if corta > 0 else -62.0) + dy2, 64, h), Rect2((i % 12) * 64, (i / 12) * 64, 64, h))
	func _draw() -> void:
		_cel(vista * 27 + corpo * 9 + cab * 3 + camisa)
		var o: Vector2 = PESCOCO[vista][corpo] - PESCOCO[vista][cab]
		_cel(81 + vista * 3 + cab, o.x, o.y + dy)
		if vista < 2:
			var g := pose
			_cel(90 + vista * 27 + corpo * 9 + cab * 3 + g, 0.0, (1.0 if pose == 2 and dy == 0 else 0.0) if pose != 1 else float(dy))
const M_SOMBRA := preload("res://scripts/cenario/contato.gd")
