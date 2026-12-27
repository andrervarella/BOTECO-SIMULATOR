class_name VardeciRede
## O Vardeci deitado na rede (27/12/2026): a rede balança o tempo todo e ele fala, ri, se assusta ou cochila. Usado no tijolo e na conversa da obra.
## Folha vardeci_rede.png: 9 quadros de 256; linhas 0 fala, 1 ri, 2 susto, 3 cochila. Canto dela no cenário (688x384): 432,64.

const FOLHA := "res://assets/ui/minigames/vardeci_rede.png"
const CANTO := Vector2(432, 64)
const LINHA := {"fala": 0, "ri": 1, "susto": 2, "cochila": 3}

var humor := "cochila"
var ht := 0.0
var t := 0.0
var emb := 1.0                 # embalo da rede: cresce quando ele ri ou se assusta

static func falando() -> bool:
	return Sfx.voice != null and Sfx.voice.playing and Sfx.voice.stream != null and String(Sfx.voice.stream.resource_path).contains("/vardeci/")

func sente(h: String) -> void: humor = h; ht = 0.0; emb = 2.4 if h in ["ri", "susto"] else maxf(emb, 1.3)

func passo(d: float) -> void:
	t += d; ht += d; emb = lerpf(emb, 1.0, d * 0.6)
	if falando(): if humor == "cochila": sente("fala")
	elif humor != "cochila" and ht > 1.6: sente("cochila"); emb = minf(emb, 1.3)

func _quadro() -> int:
	var f := falando()
	match humor:
		"fala": return [1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2][int(t * 8.0) % 14] if f else 0
		"ri", "susto": return mini(int(ht * 11.0), 5) if ht < 0.5 else 5 + int(t * 9.0) % 4
	return [0, 1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2, 1][int(t * 3.0) % 16]

func desenha(ci: CanvasItem, k: float, off: Vector2) -> void:
	var tex := Vivo.tx(FOLHA)
	if tex == null: return
	var q := _quadro(); var r: int = LINHA[humor]; var o := off + CANTO * k; var s := sin(t * 1.7); var c := sin(t * 1.7 - 0.5)
	var px := 0.0      # a rede é presa nas duas pontas: o meio anda mais
	for i in 32:
		var x0 := i * 8.0; var x1 := x0 + 8.0; var w := sin(PI * clampf((x0 + 4.0 - 74.0) / 182.0, 0.0, 1.0)); var w1 := sin(PI * clampf((x1 + 4.0 - 74.0) / 182.0, 0.0, 1.0))
		var d1 := 3.4 * emb * c * w1
		ci.draw_texture_rect_region(tex, Rect2(o.x + (x0 + px) * k, o.y + 2.6 * emb * s * w * k, (8.0 + d1 - px) * k + 0.6, 256.0 * k), Rect2(q * 256 + x0, r * 256, 8, 256))
		px = d1
	if humor == "cochila" and not falando():
		var f := ThemeDB.fallback_font
		for i in 3:
			var u := fposmod(t * 0.35 + i / 3.0, 1.0); var p := o + Vector2(134 + 18 * u + sin(u * 6.0) * 4.0, 76 - 40 * u) * k; var fs := int((8 + 8 * u) * k)
			ci.draw_string_outline(f, p, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.7 * (1.0 - u))); ci.draw_string(f, p, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 1.0 - u))

## Onde fica a ponta do balão (acompanha a cabeça).
func boca(k: float, off: Vector2) -> Vector2: return off + (CANTO + Vector2(118, 84) + Vector2(3.4 * emb * sin(t * 1.7 - 0.5), 2.6 * emb * sin(t * 1.7)) * 0.7) * k

## A obra inteira viva: passarinho, rádio tocando, fumaça lá longe, Fiado cavando na areia.
static func obra(ci: CanvasItem, k: float, off: Vector2, tt: float) -> void:
	Vivo.passaros(ci, k, off, tt, 52.0); Vivo.fumaca(ci, off + Vector2(402, 184) * k, k, tt, Color(0.35, 0.28, 0.30), 6, 60.0)
	Vivo.notas(ci, off + Vector2(505, 262) * k, k, tt); Vivo.poeira(ci, Rect2(40, 150, 430, 180), k, off, tt)

## A conversa da obra: mesmo lugar do minigame, com ele vivo na rede.
class Cena extends Control:
	var vd := VardeciRede.new()
	var fu: Vivo.Fundo
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fu = Vivo.fundo(self, load("res://assets/ui/minigames/obra_vazia.png"), "obra_vazia")
	func _process(d: float) -> void: vd.passo(d); queue_redraw()
	func _draw() -> void:
		var kk: Array = Vivo.cobre(fu, size.x, size.y); var k: float = kk[0]; var off: Vector2 = kk[1]
		off.y = maxf(size.y - 384.0 * k, off.y - 40.0); fu.poe(off, k)
		VardeciRede.obra(self, k, off, vd.t); vd.desenha(self, k, off); Vivo.fiado(self, 330.0, 200.0, 440.0, 1.0, k, off, vd.t + 4.0)
