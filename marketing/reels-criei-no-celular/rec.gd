extends SceneTree
# -- nome dur [args]
var mg: Control; var nome := ""; var ult := ""; var fr := 0
func _initialize() -> void: _vai()
func _vai() -> void:
	await process_frame; await process_frame
	var A := OS.get_cmdline_user_args(); nome = A[0]
	root.size = Vector2i(1708, 788); root.content_scale_size = Vector2i(854, 394)
	var GS = root.get_node("GS"); GS.set("current", "tonhao"); GS.set("demo", true)
	var Sfx = root.get_node("Sfx")
	var U = load("res://scripts/ui/theme.gd")
	if U and U.has_method("instala"): U.instala()
	var M := "res://scripts/minigames/"
	match nome:
		"conserto": mg = load(M + "conserto.gd").new("Consertar o Del Rey (velas)", 3, 3)
		"penalti": mg = load(M + "penalti.gd").new(0, 5, 3)
		"apartar": mg = load(M + "apartar.gd").new("naldo", "gumercindo", 3)
		"desculpa": mg = load(M + "desculpa.gd").new("beto", 3)
		"balcao": mg = load(M + "balcao.gd").new(3, 6, false, "")
		_: mg = load(M + nome + ".gd").new()
	mg.set("autoplay", not (A.size() > 2 and A[2] == "nao"))
	root.add_child(mg); mg.size = Vector2(854, 394)
	var t := 0.0
	while t < float(A[1]):
		await process_frame
		fr += 1; t = fr / 30.0
		var v = Sfx.voice
		var k: String = v.stream.resource_path.get_file() if v.playing and v.stream else ""
		if k != ult:
			ult = k
			if k != "": print("VOZ %.2f %s" % [t, v.stream.resource_path.replace("res://assets/audio/vox/", "")])
	quit()
