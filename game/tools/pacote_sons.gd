extends SceneTree
## Monta build/web_art/sons.pck com as vozes e músicas (o preset WebArtifact deixa elas de fora).
## godot --headless --path game -s res://tools/pacote_sons.gd
## Fica no pacote principal só o que toca no primeiro minuto (ver PRIMEIRO).
const PRIMEIRO := ["vox/narrador/", "vox/adilson/", "vox/nelsinho/", "music/bar.", "music/rua."]
## Na demo ficam só as vozes e músicas que ela usa (abre mais rápido): --demo
const DEMO_FORA := ["vox/vardeci/","vox/zemaria/","vox/dirceu/","vox/expedito/","vox/cicero/","vox/zuleide/","vox/padre/","vox/dico/","vox/lourival/","vox/uelinton/","vox/prefeito/","vox/rubao/","vox/paredao/","vox/jurandir/","vox/trigemeos/","vox/ovo/","vox/neide/","vox/katia/","vox/severino/",
	"music/rubao","music/forro","music/flashback","music/dupla","music/vaneirao","music/viola","music/rancheira","music/sofrencia","music/motoboy","music/igreja","music/modao","music/benzedeira","music/brega"]
var demo := "--demo" in OS.get_cmdline_user_args()
var pk := PCKPacker.new()
var n := 0
func _init() -> void:
	pk.pck_start("res://../build/%s/sons.pck" % ("web_demo" if demo else ("web_venda" if "--venda" in OS.get_cmdline_user_args() else "web_art")))
	for d in ["res://assets/audio/vox", "res://assets/audio/music"]: _pasta(d)
	pk.flush()
	print("sons no pacote: ", n)
	quit()
func _pasta(d: String) -> void:
	for s in DirAccess.get_directories_at(d): _pasta(d + "/" + s)
	for f in DirAccess.get_files_at(d):
		if not f.ends_with(".ogg.import"): continue
		var pula := false
		for q in PRIMEIRO: pula = pula or (d + "/" + f).contains(q)
		if demo:
			for q in DEMO_FORA: pula = pula or (d + "/" + f).contains(q)
		if pula: continue
		var cf := ConfigFile.new(); cf.load(d + "/" + f)
		var dst: String = cf.get_value("remap", "path", "")
		pk.add_file(d + "/" + f, d + "/" + f); pk.add_file(dst, dst); n += 1
