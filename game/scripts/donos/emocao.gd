extends RefCounted
class_name Emocao
## ROSTOS QUE REAGEM (31/12/2026): o retrato troca pra susto, raiva ou choro conforme a fala, e dá um tranco na moldura.
## Só com sinal claro no texto: na dúvida, o rosto normal.
const ARTE := "res://assets/portraits/emo/%s_%s.png"
const CHORO := ["chorand", "chorou", "minha mãe", "me perdoa", "saudade", "coitado de mim", "eu só queria", "meu bigode", "buá", "me dá uma chance", "sozinho"]
const RAIVA := ["porra", "desgraç", "caloteiro", "mentiros", "ladrão", "vagabund", "some da minha", "fora daqui", "cala a boca", "cala essa", "safado", "ordinári", "te mato", "brabo", "bravo"]
const SUSTO := ["ai, meu deus", "ai meu deus", "me esconde", "socorro", "valha", "nossa senhora", "virgem", "misericórdia", "vixe", "ih.", "eita", "tá vindo", "corre!", "que susto"]

static func de(pid: String, texto: String) -> String:
	if preload("res://scripts/actor.gd").skin(pid) != pid: return ""      # Osvaldo sem bigode fica com o rosto dele
	var t := texto.to_lower(); var gritos := 0
	for p: String in texto.split(" ", false):
		var s := p.strip_edges().rstrip("!?.,:").lstrip("¡¿\"'")
		if s.length() >= 4 and s == s.to_upper() and s != s.to_lower(): gritos += 1
	var e := ""
	if CHORO.any(func(x: String) -> bool: return x in t): e = "choro"
	elif SUSTO.any(func(x: String) -> bool: return x in t) or "?!" in texto: e = "susto"
	elif RAIVA.any(func(x: String) -> bool: return x in t) and "!" in texto or gritos >= 2: e = "raiva"
	return e if e != "" and ResourceLoader.exists(ARTE % [pid, e]) else ""
static func arte(pid: String, e: String) -> String: return ARTE % [pid, e]

static func mexe(dlg: Control, e: String) -> void:
	var f: Control = dlg.port_frame; f.pivot_offset = f.size / 2.0; f.rotation = 0.0; f.scale = Vector2.ONE
	if e == "": return
	var tw := dlg.create_tween()
	match e:
		"susto": f.scale = Vector2(1.22, 1.22); tw.tween_property(f, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
		"raiva":
			for i in 5: tw.tween_property(f, "rotation", (0.07 if i % 2 == 0 else -0.07) * (1.0 - i / 5.0), 0.05)
			tw.tween_property(f, "rotation", 0.0, 0.05)
		"choro": tw.tween_property(f, "scale", Vector2(1.03, 0.95), 0.25); tw.tween_property(f, "scale", Vector2.ONE, 0.3)
