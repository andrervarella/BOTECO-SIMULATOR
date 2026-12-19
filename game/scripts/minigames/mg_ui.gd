class_name MgUi
## Botões dos minigames no mesmo acabamento dos controles do jogo: tampinha de cerveja
## (borda serrilhada, sombra, brilho), com ícone, rótulo e um anel pulsando para chamar o dedo.

## ci: quem desenha. pulse 0..1 (anel de chamada), flash 0..1 (acabou de apertar).
static func cap(ci: CanvasItem, p: Vector2, r: float, col: Color, flash := 0.0, pulse := 0.0, icon := "", label := "") -> void:
	var press := 1.0 - 0.08 * flash
	r *= press
	# anel de chamada (pulsa sozinho para mostrar que é pra apertar)
	if pulse > 0.0:
		var rr := r + 6.0 + 10.0 * pulse
		ci.draw_arc(p, rr, 0, TAU, 48, Color(UiTheme.YELLOW, 0.55 * (1.0 - pulse)), 3.0, true)
	var teeth := 21
	var pts := PackedVector2Array()
	for i in teeth * 2:
		var ang := TAU * i / (teeth * 2)
		pts.append(p + Vector2.from_angle(ang) * (r if i % 2 == 0 else r - maxf(3.0, r * 0.1)))
	var sh := PackedVector2Array()
	for q in pts: sh.append(q + Vector2(0, 4 * press))
	ci.draw_colored_polygon(sh, Color(0, 0, 0, 0.5))
	var base := col.lightened(flash * 0.35)
	ci.draw_colored_polygon(pts, base)
	var loop := pts.duplicate(); loop.append(pts[0])
	ci.draw_polyline(loop, base.darkened(0.5), 2.0, true)
	ci.draw_circle(p, r * 0.8, base.lightened(0.08))
	ci.draw_arc(p, r * 0.8, 0, TAU, 40, base.darkened(0.35), 2.0, true)
	ci.draw_arc(p, r * 0.68, PI * 1.05, PI * 1.6, 16, Color(1, 1, 1, 0.5), 3.0, true)
	ci.draw_arc(p, r - 1, 0, TAU, 48, Color(UiTheme.CREAM, 0.4 + flash * 0.6), 1.5, true)
	var ic := Color.WHITE
	var s := r * 0.42
	match icon:
		"left", "right":
			var d := -1.0 if icon == "left" else 1.0
			var tri := PackedVector2Array([p + Vector2(d * s, 0), p + Vector2(-d * s * 0.6, -s * 0.9), p + Vector2(-d * s * 0.6, s * 0.9)])
			ci.draw_colored_polygon(_off(tri, Vector2(0, 2)), Color(0, 0, 0, 0.5))
			ci.draw_colored_polygon(tri, ic)
		"hand":
			ci.draw_circle(p + Vector2(0, s * 0.2), s * 0.55, ic)
			ci.draw_rect(Rect2(p + Vector2(-s * 0.15, -s * 0.9), Vector2(s * 0.3, s * 0.9)), ic)
	if label != "":
		var f := ThemeDB.fallback_font
		var fs := int(clampf(r * 0.34, 10, 16))
		var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tp := p + Vector2(-w / 2, r + fs + 4)
		ci.draw_string_outline(f, tp, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
		ci.draw_string(f, tp, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.CREAM)

## Contorno brilhante pulsando em volta de algo tocável (ex.: o espetinho pronto).
static func glow_rect(ci: CanvasItem, r: Rect2, col: Color, t: float) -> void:
	var a := 0.45 + 0.4 * sin(t * 8.0)
	for i in 3:
		ci.draw_rect(r.grow(2 + i * 3), Color(col, a / (i + 1)), false, 2.0)

static func _off(pts: PackedVector2Array, o: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in pts: out.append(q + o)
	return out
