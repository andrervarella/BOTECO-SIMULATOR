extends SceneTree
## Carrega todos os scripts para detectar erros de parse.
func _init() -> void:
	var bad := 0
	for p in ["res://scripts/game_state.gd", "res://scripts/audio.gd", "res://scripts/actor.gd", "res://scripts/maps.gd",
			"res://scripts/story.gd", "res://scripts/main.gd", "res://scripts/ui/theme.gd", "res://scripts/ui/hud.gd",
			"res://scripts/ui/dialogue.gd", "res://scripts/ui/touch.gd", "res://scripts/ui/menus.gd",
			"res://scripts/minigames/conserto.gd", "res://scripts/minigames/atendimento.gd", "res://scripts/minigames/truco.gd"]:
		var s = load(p)
		if s == null or not s.can_instantiate():
			print("FALHOU: ", p); bad += 1
	print("scripts com erro: ", bad)
	quit(bad)
