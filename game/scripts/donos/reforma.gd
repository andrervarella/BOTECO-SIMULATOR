extends Node2D
class_name Reforma
## O BAR MELHORA COM A LATA (31/12/2026): começa caindo aos pedaços; a cada faixa da lata some um estrago e aparece um capricho.
## (As doações do mutirão continuam à parte.) Tudo em pontos da sala de 256x256.
const DP := preload("res://scripts/semana/despejo.gd")
const FAIXA := [50.0, 100.0, 150.0, 200.0, 250.0]
const FRASE := ["Parou a goteira. O balde se aposentou.", "Tamparam a rachadura. A aranha pegou as coisas dela e foi.", "Levaram o lixo. O Fiado protestou.", "Trocaram a lâmpada que piscava. Ninguém acreditou na cor da parede.", "BAR SALVO! Tem até troféu no balcão."]
## [desenho na folha, posição do pé, tamanho, parede?]
const RUIM := [[[4, Vector2(146, 146), 34, false], [0, Vector2(146, 143), 24, false]], [[1, Vector2(182, 40), 26, true], [2, Vector2(26, 34), 26, true]], [[3, Vector2(232, 124), 30, false]], []]
const BOM := [[], [[8, Vector2(236, 226), 28, false]], [[12, Vector2(122, 58), 20, true]], [[9, Vector2(182, 36), 20, true]], [[10, Vector2(110, 58), 18, true], [13, Vector2(26, 36), 20, true]]]

var t := 0.0
var pisca := false
var gota: Array = []

static func nivel() -> int:
	var n := 0
	for f in FAIXA: if DP.lata() >= f: n += 1
	return n
static func poe(M) -> void:
	if M.map_id != "bar" or GS.step != "semana" or M.auto: return
	var r := Reforma.new(); r.name = "reforma"; r.z_index = 1; r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; M.map_data["node"].add_child(r)
	var n := nivel(); r._monta(n, M.map_data["ysort"])
	var v := int(GS.f("reforma_visto", 0))
	if n > v:
		GS.setf("reforma_visto", n); GS.toast.emit(FRASE[n - 1], "level")

func _monta(n: int, ys: Node2D) -> void:
	for i in RUIM.size(): if n <= i: for p in RUIM[i]: _poe(p, ys)
	for i in BOM.size(): if n > i: for p in BOM[i]: _poe(p, ys)
	pisca = n < 4
	if n < 1: gota = [Vector2(146, 128)]
	set_process(pisca or not gota.is_empty())

func _poe(p: Array, ys: Node2D) -> void:
	var a := AtlasTexture.new(); a.atlas = load("res://assets/donos/reforma.png"); a.region = Rect2(int(p[0]) * 64, 0, 64, 64)
	var s := Sprite2D.new(); s.texture = a; s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; s.scale = Vector2.ONE * (float(p[2]) * 1.5 / 64.0); s.offset = Vector2(0, -30)
	s.position = (p[1] as Vector2) * 1.5
	if int(p[0]) == 4: s.offset = Vector2.ZERO; s.z_index = -2; add_child(s)      # poça é chão
	elif p[3]: add_child(s)
	else: ys.add_child(s)

func _process(d: float) -> void:
	t += d; queue_redraw()
func _draw() -> void:
	for g: Vector2 in gota:
		var f := fposmod(t / 1.3, 1.0); var y := lerpf(18.0, g.y, f * f) * 1.5
		if f < 0.93: draw_rect(Rect2(g.x * 1.5 - 1, y, 2, 5), Color(0.6, 0.8, 1.0, 0.8))
	if pisca:      # lâmpada ruim: o bar escurece um tantinho de vez em quando
		var q := fposmod(t, 6.5)
		if (q > 4.9 and q < 4.98) or (q > 5.1 and q < 5.3) or (q > 5.36 and q < 5.4): draw_rect(Rect2(0, 0, 384, 384), Color(0.05, 0.04, 0.08, 0.28))
