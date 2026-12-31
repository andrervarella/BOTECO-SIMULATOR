extends Node2D
class_name Chuva
## CHUVA NA RUA (31/12/2026): quinta de tarde e de noite. Uma chamada de desenho só pra todos os pingos; poça com anel de gota.
var M
var g: PackedVector3Array = []      # x, y (0..1 da tela), velocidade
var pp: Array = []
var t := 0.0
static func chove() -> bool:
	return GS.step == "semana" and int(GS.f("dia", 2)) == 4 and int(GS.f("turno", 0)) >= 1
static func poe(m) -> void:
	if m.auto or not (chove() or m.has_meta("chuva")): return
	if m.map_id == "rua":
		var c := Chuva.new(); c.M = m; c.name = "chuva"; c.z_index = 25; m.map_data["node"].add_child(c)
		Sfx.amb("amb_chuva")
	elif m.map_id == "oficina": Sfx.amb("amb_chuva")
func _ready() -> void:
	for i in (34 if M.leve else 80): g.append(Vector3(randf(), randf(), randf_range(0.8, 1.25)))
	for i in 6: pp.append([Vector2([330, 760, 1130, 1480, 1960, 2330][i], [560, 700, 520, 690, 560, 640][i]), randf() * 2.0, randf_range(26, 46)])
	var p := Pocas.new(); p.dono = self; p.z_index = -45; p.z_as_relative = true; add_child(p)
func _process(d: float) -> void:
	t += d; queue_redraw()
func _draw() -> void:
	if M.camera == null: return
	var vs: Vector2 = get_viewport_rect().size / M.camera.zoom; var o: Vector2 = to_local(M.camera.get_screen_center_position()) - vs / 2.0
	var L := PackedVector2Array(); var s := PackedVector2Array()
	for i in g.size():
		var p := g[i]; var y := fposmod(p.y + t * 1.9 * p.z, 1.0); var x := fposmod(p.x - t * 0.22 * p.z, 1.0)
		var a: Vector2 = o + Vector2(x, y) * vs; L.append(a); L.append(a + Vector2(-3.5, 17) * p.z)
		if i % 4 == 0 and y > 0.5: s.append(a + Vector2(-4, 18)); s.append(a + Vector2(1, 16))
	draw_rect(Rect2(o, vs), Color(0.20, 0.27, 0.42, 0.16)); draw_multiline(L, Color(0.82, 0.90, 1.0, 0.42), 1.0); if s.size() > 1: draw_multiline(s, Color(1, 1, 1, 0.5), 1.0)
class Pocas extends Node2D:
	var dono
	var q := 0
	func _process(_d: float) -> void:
		q += 1
		if q % 4 == 0: queue_redraw()      # poça muda 15 vezes por segundo, sobra
	func _draw() -> void:
		for p: Array in dono.pp:
			draw_set_transform(p[0], 0, Vector2(1, 0.32)); draw_circle(Vector2.ZERO, p[2], Color(0.36, 0.46, 0.62, 0.45)); draw_circle(Vector2(-4, -6), float(p[2]) * 0.7, Color(0.62, 0.74, 0.92, 0.25))
			var f := fposmod(dono.t * 1.4 + float(p[1]), 1.0); draw_arc(Vector2(sin(float(p[1]) * 9.0 + floorf(dono.t * 1.4 + float(p[1])) * 2.3) * float(p[2]) * 0.4, 0), 3.0 + 13.0 * f, 0, TAU, 14, Color(1, 1, 1, 0.6 * (1.0 - f)), 1.5)
		draw_set_transform(Vector2.ZERO)
