class_name Estouro
extends Control
## Balão de efeito solto na tela (PLOFT!, TUM!, AU AU!): desenha, salta e some sozinho.
var txt := ""
var cor := Color("ff5a3c")
var fs := 26
var dur := 0.95
var giro := 0.0
var _t := 0.0

static func solta(pai: Node, c: Vector2, texto: String, tam := 26, duracao := 0.95) -> Estouro:
	var e := Estouro.new()
	e.txt = texto; e.fs = tam; e.dur = duracao
	e.cor = MgUi.CORES_ESTOURO[absi(texto.hash()) % MgUi.CORES_ESTOURO.size()]
	e.giro = randf_range(-0.16, 0.16)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE; e.z_index = 30
	var tela := pai.get_viewport().get_visible_rect().size if pai.is_inside_tree() else Vector2(720, 405)
	var meia := texto.length() * tam * 0.4 + tam
	e.position = Vector2(clampf(c.x, meia, maxf(meia, tela.x - meia)), maxf(c.y, tam * 1.6)).round()
	pai.add_child(e)
	return e

func _process(d: float) -> void:
	_t += d
	if _t > dur: queue_free(); return
	position.y -= 12.0 * d
	queue_redraw()

func _draw() -> void:
	# a posição já é do nó: desenha em volta do zero, sem a trava de borda do MgUi
	MgUi.estouro(self, Vector2.ZERO, txt, fs, cor, _t, dur, "", giro, false)
