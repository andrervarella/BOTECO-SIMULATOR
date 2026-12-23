extends StyleBox
class_name RelevoBox
## Botão em alto-relevo (22/12/2026, pedido do André): contorno escuro, "degrau" embaixo, face clara com brilho
## em cima e sombra no chão. Regra da interface: o que é TOCÁVEL usa isto; o que é só informação fica plano e escuro.
## Desenhado por vetor (nítido em qualquer celular), sem PNG.

var face := Color("f2a52e")
var degrau := 5.0
var raio := 9
var apertado := false
var apagado := false

static func novo(cor: Color, press := false, off := false, cl := 12.0, ct := 6.0, cr := 12.0, cb := 8.0, r := 9, deg := 5.0) -> RelevoBox:
	var s := RelevoBox.new()
	s.face = cor; s.apertado = press; s.apagado = off; s.raio = r; s.degrau = deg
	s.content_margin_left = cl; s.content_margin_right = cr
	# apertado: a face desce e o texto desce junto
	var d := deg - 2.0 if press else 0.0
	s.content_margin_top = ct + d; s.content_margin_bottom = maxf(1.0, cb - d)
	return s

func _flat(ci: RID, r: Rect2, c: Color, cr: int, tr := -1) -> void:
	if r.size.x <= 0 or r.size.y <= 0: return
	var f := StyleBoxFlat.new()
	f.bg_color = c; f.set_corner_radius_all(maxi(0, cr)); f.anti_aliasing_size = 0.6
	if tr >= 0:
		f.corner_radius_bottom_left = tr; f.corner_radius_bottom_right = tr
	f.draw(ci, r)

func _draw(ci: RID, rect: Rect2) -> void:
	var r := rect
	_flat(ci, Rect2(r.position + Vector2(0, 2.5), r.size), Color(0, 0, 0, 0.38), raio)          # sombra no chão
	if apertado:
		r.position.y += degrau - 2.0; r.size.y -= degrau - 2.0
	var deg := 2.0 if apertado else degrau
	var esc := face.darkened(0.72); esc.a = 1.0
	_flat(ci, r, esc, raio)                                                                      # contorno
	var m := r.grow(-1.8)
	_flat(ci, m, face.darkened(0.38), raio - 2)                                                  # degrau
	var t := Rect2(m.position, m.size - Vector2(0, deg))
	_flat(ci, t, face.lightened(0.0 if apagado else 0.42), raio - 2)                             # filete claro
	var f := Rect2(t.position + Vector2(0.8, 1.6), t.size - Vector2(1.6, 1.6))
	_flat(ci, f, face.darkened(0.08) if apertado else face, raio - 3)                            # face
	if not apagado and not apertado:
		_flat(ci, Rect2(f.position + Vector2(1.5, 0.5), Vector2(f.size.x - 3, f.size.y * 0.42)), Color(1, 1, 1, 0.13), raio - 4, 3)   # brilho
