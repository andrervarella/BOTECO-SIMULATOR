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
	for q in pts: sh.append(q + Vector2(0, 5))
	ci.draw_colored_polygon(_off(sh, Vector2(0, 2)), Color(0, 0, 0, 0.35))
	ci.draw_colored_polygon(sh, col.darkened(0.6))   # degrau do relevo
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

## Cenário em tela cheia ("cover", sem distorcer). Devolve [escala, deslocamento] para converter
## coordenadas da imagem (ex.: 688x384) em coordenadas de tela: tela = desl + img * escala.
static func cover(ci: CanvasItem, tex: Texture2D, W: float, H: float, mod := Color.WHITE) -> Array:
	var k := maxf(W / tex.get_width(), H / tex.get_height())
	var off := Vector2((W - tex.get_width() * k) / 2.0, (H - tex.get_height() * k) / 2.0)
	ci.draw_texture_rect(tex, Rect2(off, Vector2(tex.get_width(), tex.get_height()) * k), false, mod)
	return [k, off]

## Maior letra que ainda cabe na largura (nunca abaixo de 12).
static func cabe(txt: String, larg: float, fs: int) -> int:
	while fs > 12 and ThemeDB.fallback_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > larg: fs -= 1
	return fs

## Faixa escura translúcida para o texto do HUD do minigame ficar legível sobre o cenário.
static func faixa(ci: CanvasItem, y: float, h: float, W: float, a := 0.55) -> void:
	ci.draw_rect(Rect2(0, y, W, h), Color(0.05, 0.03, 0.02, a))
	ci.draw_rect(Rect2(0, y + h - 2, W, 2), Color(UiTheme.YELLOW, 0.35))

## Balão de fala desenhado (para o comentário do personagem dentro da cena).
static func balao(ci: CanvasItem, ponta: Vector2, txt: String, maxw := 260.0, fs := 13) -> void:
	var f := ThemeDB.fallback_font
	var linhas: Array = []
	var cur := ""
	for w in txt.split(" "):
		var tst := (cur + " " + w).strip_edges()
		if f.get_string_size(tst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > maxw and cur != "":
			linhas.append(cur); cur = w
		else: cur = tst
	linhas.append(cur)
	var lw := 0.0
	for l in linhas: lw = maxf(lw, f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var bw := lw + 20; var bh := linhas.size() * (fs + 4) + 14
	var r := Rect2(ponta.x - bw / 2, ponta.y - bh - 12, bw, bh)
	r.position.x = clampf(r.position.x, 6, ci.get_viewport_rect().size.x - bw - 6)
	ci.draw_rect(r.grow(2), Color(0.12, 0.07, 0.04))
	ci.draw_rect(r, Color("fff6e0"))
	ci.draw_colored_polygon(PackedVector2Array([ponta, ponta + Vector2(-8, -14), ponta + Vector2(8, -14)]), Color("fff6e0"))
	var y := r.position.y + 8 + fs
	for l in linhas:
		ci.draw_string(f, Vector2(r.position.x + 10, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.15, 0.08, 0.04))
		y += fs + 4

## Selo de sequência ("x3!") que pulsa no canto: n = acertos seguidos, t = tempo desde o último acerto.
static func combo(ci: CanvasItem, c: Vector2, n: int, t: float) -> void:
	if n < 2 or t > 1.6: return
	var f := ThemeDB.fallback_font
	var k := 1.0 + 0.5 * maxf(0.0, 1.0 - t * 4.0)
	var fs := int((22 + mini(n, 6) * 3) * k)
	var txt := "x%d!" % n
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var a := clampf(1.6 - t, 0.0, 1.0)
	var col := Color(UiTheme.YELLOW, a) if n < 4 else Color(1.0, 0.45, 0.2, a)
	ci.draw_string_outline(f, c - Vector2(w / 2, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.15, 0.05, 0.02, a))
	ci.draw_string(f, c - Vector2(w / 2, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	var sub: String = ["", "", "EMBALOU!", "TÁ VOANDO!", "PEGANDO FOGO!", "LENDA DO BAIRRO!"][mini(n, 5)]
	var w2 := f.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	ci.draw_string_outline(f, c + Vector2(-w2 / 2, 16), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(0.15, 0.05, 0.02, a))
	ci.draw_string(f, c + Vector2(-w2 / 2, 16), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(UiTheme.CREAM, a))
