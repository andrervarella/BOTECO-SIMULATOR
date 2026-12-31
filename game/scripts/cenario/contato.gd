extends RefCounted
class_name Contato
## SOMBRA DE CONTATO (31/12/2026): oval em dois tons, sem borrão (miolo escuro onde o pé encosta, borda mais clara).
## A largura acompanha o pé de cada um: o Tonhão pesa mais no chão que o Nelsinho. Uma textura só para todo mundo.
const LARGURA := {"adilson": 0.95, "nelsinho": 0.95, "gumercindo": 1.05, "rubao": 1.05, "fiado": 0.75, "osvaldo": 1.25, "tonhao": 1.45, "bira": 1.3, "cicero": 1.25,
	"lourival": 1.25, "expedito": 1.25, "zemaria": 1.25, "dirceu": 1.2, "naldo": 1.35, "genivaldo": 1.15, "jurema": 1.3, "trigemeo1": 0.8, "trigemeo2": 0.8, "trigemeo3": 0.8}
const LARGURA_FREGUES := [1.3, 1.0, 1.0]
static var _tx: ImageTexture
static func de(pid: String) -> float: return LARGURA.get(pid, 1.1)
static func sombra() -> ImageTexture:
	if _tx: return _tx
	var img := Image.create(28, 10, false, Image.FORMAT_RGBA8)
	for y in 10:
		for x in 28:
			var a := pow((x - 13.5) / 14.0, 2) + pow((y - 4.5) / 5.0, 2); var b := pow((x - 13.5) / 10.0, 2) + pow((y - 4.0) / 3.0, 2)
			if b <= 1.0: img.set_pixel(x, y, Color(0.05, 0.03, 0.08, 0.46))
			elif a <= 1.0: img.set_pixel(x, y, Color(0.05, 0.03, 0.08, 0.24))
	_tx = ImageTexture.create_from_image(img); return _tx
