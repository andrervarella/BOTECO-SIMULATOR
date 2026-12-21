class_name BarFundo
## Fundo do bar com o NOSSO elenco (21/12/2026): o salão vazio (balcao_vazio_bg.png) e os fregueses
## do bairro animados nas mesas: balançam, viram pro balcão quando algo acontece, pulam de alegria
## num acerto e se assustam num desastre. Usado pelo balcão e pelo apartar.

const BG := "res://assets/ui/minigames/balcao_vazio_bg.png"
## lugares no cenário (coordenadas da imagem 688x384): pé do personagem e escala relativa
const LUGARES := [Vector2(172, 282), Vector2(372, 287), Vector2(566, 287), Vector2(462, 252), Vector2(250, 250)]
const ESCALA := [1.05, 1.08, 1.08, 0.85, 0.85]
const ELENCO := ["firmino", "genivaldo", "naldo", "gumercindo", "nelsinho", "zemaria", "bira", "beto", "padre", "tonhao", "lourival", "expedito", "dirceu", "jurandir", "uelinton", "tico", "adilson", "dico"]

static var _tex := {}

static func tex(pid: String) -> Texture2D:
	if not _tex.has(pid):
		var p := "res://assets/chars/%s.png" % pid
		_tex[pid] = load(p) if ResourceLoader.exists(p) else null
	return _tex[pid]

## escolhe quem fica nas mesas (sem repetir quem está no balcão)
static func sorteia(fora: Array, n := 4) -> Array:
	var L: Array = ELENCO.duplicate()
	for f in fora: L.erase(f)
	L.shuffle()
	return L.slice(0, mini(n, L.size()))

## reacao: "" normal, "festa" (pulam), "susto" (tremem e olham pro balcão); r_t = tempo desde a reação
static func desenha(ci: CanvasItem, k: float, off: Vector2, t: float, quem: Array, reacao := "", r_t := 9.0) -> void:
	for i in mini(quem.size(), LUGARES.size()):
		var pid: String = quem[i]
		var tx := tex(pid)
		if tx == null: continue
		var pe: Vector2 = off + LUGARES[i] * k
		var sc: float = ESCALA[i] * k
		var cell := 64.0
		# vira de lado de vez em quando (conversa), olha pro balcão quando algo acontece
		var fase := fmod(t * 0.35 + i * 1.7, 4.0)
		var row := 0
		if reacao == "" or r_t > 1.2:
			row = [0, 1, 0, 3][int(fase)]
		var bob := -1.0 if fmod(t + i * 0.37, 1.4) < 0.7 else 0.0
		var dx := 0.0
		if r_t < 1.2:
			match reacao:
				"festa": bob -= absf(sin(r_t * 14.0)) * 10.0 * (1.2 - r_t)
				"susto": dx = sin(r_t * 50.0) * 3.0 * (1.2 - r_t)
		var col := 0
		if row != 0 and fmod(t * 2.0 + i, 3.0) < 0.6: col = int(t * 8.0) % 5    # gesticula
		var r := Rect2(pe.x - cell * sc / 2 + dx, pe.y - cell * sc + bob * sc, cell * sc, cell * sc)
		ci.draw_circle(pe + Vector2(0, -2 * sc), 12 * sc, Color(0, 0, 0, 0.25))
		ci.draw_texture_rect_region(tx, r, Rect2(col * cell, row * cell, cell, cell))
		if reacao == "festa" and r_t < 1.0 and i % 2 == 0:
			var f := ThemeDB.fallback_font
			ci.draw_string_outline(f, r.position + Vector2(r.size.x * 0.2, -2), "ÊÊÊ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color(0, 0, 0, 0.8))
			ci.draw_string(f, r.position + Vector2(r.size.x * 0.2, -2), "ÊÊÊ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.YELLOW)
		elif reacao == "susto" and r_t < 1.0 and i % 2 == 1:
			var f2 := ThemeDB.fallback_font
			ci.draw_string_outline(f2, r.position + Vector2(r.size.x * 0.25, -2), "UÉ?!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color(0, 0, 0, 0.8))
			ci.draw_string(f2, r.position + Vector2(r.size.x * 0.25, -2), "UÉ?!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiTheme.CREAM)
