class_name Campo
extends RefCounted
## Campo de várzea vivo (23/12/2026): o mesmo cenário nos dois minigames (Genivaldo no gol e pênalti).
## Fundo sem gente parada; a torcida do bairro é sprite animado: torce, fica tensa, comemora pulando e bota a mão na cabeça.
## Coordenadas em pixels da imagem 688x384. Escala de gente: goleiro em pé dá ~3/4 da altura do gol.

const BG := "res://assets/ui/minigames/campo_vazio.png"
const GOL := Rect2(221, 136, 252, 118)
const MARCA := Vector2(344, 306)
const GENTE_ESC := 0.82          # px da imagem por px do sprite dos goleiros
## quem torce na beira do campo: linha na folha torcida.png, x, pé, escala, espelha
const TORCIDA := [[1, 72.0, 252.0, 0.66, false], [0, 122.0, 248.0, 0.66, true], [2, 178.0, 250.0, 0.64, true], [3, 508.0, 248.0, 0.66, false], [4, 560.0, 252.0, 0.66, false], [5, 618.0, 255.0, 0.68, false]]
## quem subiu no muro do outro lado: só da cintura pra cima
const MURO := [["zuleide", 98.0, 133.0], ["padre", 152.0, 132.0], ["bira", 199.0, 137.0], ["uelinton", 494.0, 137.0], ["cicero", 546.0, 136.0], ["jurandir", 590.0, 137.0]]

var k := 1.0
var off := Vector2.ZERO
var humor := "torce"             # torce | tenso | festa | triste
var ht := 0.0
var _t := 0.0
var _tx := {}
var _papel: Array = []
var _cao_x := 40.0
var _cao_dir := 1.0

func _init() -> void:
	for q in [["bg", BG], ["torcida", "res://assets/ui/minigames/torcida.png"], ["fiado", "res://assets/chars/fiado.png"], ["bola", "res://assets/ui/minigames/bola_gira.png"]]:
		if ResourceLoader.exists(q[1]): _tx[q[0]] = load(q[1])
	for m in MURO:
		var c := "res://assets/chars/%s.png" % m[0]
		if ResourceLoader.exists(c): _tx[m[0]] = load(c)

func sente(h: String) -> void:
	humor = h; ht = 0.0
	if h == "festa":
		for i in 46: _papel.append({"p": Vector2(randf_range(40, 215) if i % 2 == 0 else randf_range(478, 645), randf_range(120, 200)), "v": Vector2(randf_range(-26, 26), randf_range(-95, -30)), "t": -randf() * 0.7, "c": [Color("ffd24a"), Color("3fbf5f"), Color("fff2dc"), Color("e0483a")][i % 4]})

func passo(d: float) -> void:
	_t += d; ht += d
	for q in _papel: q["t"] = float(q["t"]) + d; if float(q["t"]) > 0.0: q["v"] = Vector2(q["v"]) + Vector2(0, 85) * d; q["p"] = Vector2(q["p"]) + Vector2(q["v"]) * d + Vector2(sin(_t * 9.0 + float(q["t"]) * 5.0) * 0.6, 0)
	_papel = _papel.filter(func(q): return float(q["t"]) < 2.4)
	# o Fiado passeia na linha de fundo; na festa ele dispara
	var v := 150.0 if humor == "festa" else (0.0 if humor == "triste" else 26.0)
	_cao_x += _cao_dir * v * d
	if _cao_x > 205.0: _cao_dir = -1.0
	elif _cao_x < 52.0: _cao_dir = 1.0

## Câmera: o gol no meio e grande; "foco" (px da imagem) e "zoom" 0..1 aproximam a cena.
func prepara(W: float, H: float, foco := Vector2.ZERO, zoom := 0.0) -> void:
	k = maxf(W / 688.0, H / 384.0) * 1.06 * (1.0 + 0.5 * zoom)
	off = Vector2(W / 2 - 344.0 * k, H - 44.0 - 330.0 * k)
	if zoom > 0.0: off = off.lerp(Vector2(W / 2, H * 0.52) - foco * k, zoom)
	off = Vector2(clampf(off.x, W - 688.0 * k, 0.0), clampf(off.y, H - 384.0 * k, 0.0))

func p(v: Vector2) -> Vector2: return off + v * k
func gol() -> Rect2: return Rect2(p(GOL.position), GOL.size * k)

func _q(i: int) -> Array:       # [linha extra, quadro, pulo] de cada torcedor
	var fa := i * 0.37
	match humor:
		"festa":
			var u := maxf(0.0, ht - fa * 0.25)
			return [0, mini(int(u * 14.0), 4) if u < 0.36 else 4 + int(u * 9.0) % 5, absf(sin(u * 7.0 + fa)) * 13.0]
		"triste": return [1, mini(int(maxf(0.0, ht - fa * 0.2) * 10.0), 8) if ht < 1.4 else 7 + int(_t * 2.0 + fa) % 2, 0.0]
		"tenso": return [1, 3, absf(sin(_t * 16.0 + fa)) * 1.5]
	if i == 5: return [0, [3, 8, 3, 7][int(_t * 3.0) % 4], 0.0]
	# torcendo: a maior parte do tempo balança; de vez em quando puxa um grito com os braços pra cima
	var c := fmod(_t + i * 1.3, 5.2)
	if c < 1.3: return [0, [3, 4, 5, 6, 7, 8, 5, 4][int(c * 8.0) % 8], absf(sin(c * 8.0)) * 6.0]
	return [0, [0, 1, 2, 1][int(_t * 4.0 + fa * 3.0) % 4], 0.0]

func desenha(ci: CanvasItem) -> void:
	if _tx.has("bg"): ci.draw_texture_rect(_tx["bg"], Rect2(off, Vector2(688, 384) * k), false)
	# em cima do muro
	for i in MURO.size():
		var m: Array = MURO[i]
		if not _tx.has(m[0]): continue
		var pul := 0.0
		match humor:
			"festa": pul = absf(sin(ht * 8.0 + i)) * 12.0
			"triste": pul = -7.0 * minf(1.0, ht * 3.0)
			"tenso": pul = -2.0
			_: pul = 2.0 * sin(_t * 3.0 + i * 1.7)
		var alt := 32.0 + pul           # quanto aparece acima do muro
		ci.draw_texture_rect_region(_tx[m[0]], Rect2(p(Vector2(float(m[1]) - 32.0, float(m[2]) - alt)), Vector2(64, alt) * k), Rect2(0, 1, 64, alt), Color(0.86, 0.80, 0.78))
	# bandeira do Unidos do Fiado
	for b in [[212.0, 136.0], [482.0, 138.0]]:
		var pe := Vector2(b[0], float(b[1]) + 8.0); var amp := 5.0 if humor == "festa" else 2.2
		ci.draw_line(p(pe), p(pe + Vector2(0, -44)), Color("2a1a10"), 3.4 * k); ci.draw_line(p(pe), p(pe + Vector2(0, -44)), Color("8a5a2c"), 1.8 * k)
		var dir := -1.0 if float(b[0]) < 344.0 else 1.0
		for f in 3:
			var cima := PackedVector2Array(); var baixo := PackedVector2Array()
			for s in 7:
				var o := sin(_t * (11.0 if humor == "festa" else 5.0) - s * 0.9) * amp * s / 6.0
				cima.append(p(pe + Vector2(dir * s * 6.0, -44.0 + f * 7.0 + o))); baixo.append(p(pe + Vector2(dir * s * 6.0, -37.0 + f * 7.0 + o)))
			baixo.reverse(); cima.append_array(baixo)
			ci.draw_colored_polygon(cima, [Color("2f8f46"), Color("f2c14e"), Color("2f8f46")][f])
	# beira do campo
	if _tx.has("torcida"):
		for i in TORCIDA.size():
			var g: Array = TORCIDA[i]; var a := _q(i)
			var e: float = float(g[3]) * k; var pe2 := p(Vector2(g[1], g[2]))
			_elipse(ci, pe2, 24.0 * k * (1.0 - float(a[2]) * 0.02), 5.0 * k)
			var r := Rect2(pe2.x - 80.0 * e, pe2.y - 139.0 * e - float(a[2]) * k, 160.0 * e, 144.0 * e)
			if g[4]: r.size.x = -r.size.x
			ci.draw_texture_rect_region(_tx["torcida"], r, Rect2(int(a[1]) * 160, (int(g[0]) * 2 + int(a[0])) * 144, 160, 144))
	if _tx.has("fiado"):
		var fx: Texture2D = _tx["fiado"]
		var pc := p(Vector2(_cao_x, 268.0)); var h := 46.0 * k
		var anda := humor != "triste"
		_elipse(ci, pc, 15.0 * k, 4.0 * k)
		ci.draw_texture_rect_region(fx, Rect2(pc.x - h / 2, pc.y - h * 0.9 - (absf(sin(ht * 9.0)) * 6.0 * k if humor == "festa" else 0.0), h, h), Rect2((1 + int(_t * (14.0 if humor == "festa" else 7.0)) % 4 if anda else 0) * 48, (1 if _cao_dir > 0.0 else 3) * 48, 48, 48))
	for q in _papel:
		if float(q["t"]) > 0.0: ci.draw_rect(Rect2(p(q["p"]), Vector2(3.2, 2.2 + absf(sin(float(q["t"]) * 9.0)) * 2.0) * k), Color(q["c"], clampf(2.4 - float(q["t"]), 0, 1)))

func _elipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, a := 0.36) -> void:
	var o := PackedVector2Array()
	for i in 18: o.append(c + Vector2(cos(TAU * i / 18.0) * rx, sin(TAU * i / 18.0) * ry))
	ci.draw_colored_polygon(o, Color(0, 0, 0, a))

## Bola de verdade: 12 quadros girando. r em px da imagem.
func bola(ci: CanvasItem, c: Vector2, r: float, giro: float) -> void:
	if _tx.has("bola"): ci.draw_texture_rect_region(_tx["bola"], Rect2(p(c) - Vector2(r, r) * k * 1.06, Vector2(r, r) * k * 2.12), Rect2(posmod(int(giro), 12) * 64, 0, 64, 64))
func sombra(ci: CanvasItem, c: Vector2, r: float) -> void: _elipse(ci, p(c), r * k, r * 0.3 * k)

## Rede estufando onde a bola entrou (f 1..0).
func rede(ci: CanvasItem, c: Vector2, f: float) -> void:
	if f <= 0.0: return
	for i in 4: ci.draw_arc(p(c), (7.0 + i * 8.0 + (1.0 - f) * 15.0) * k, 0, TAU, 26, Color(1, 1, 1, 0.42 * f * (1.0 - i * 0.2)), 1.6 * k, true)
