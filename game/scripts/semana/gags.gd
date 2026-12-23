extends RefCounted
## BAIRRO QUE ACONTECE SOZINHO (21/12/2026): enquanto você anda na rua, de vez em quando
## passa uma cena curta na tela, sem menu e sem parar o jogo (piada de fundo, 5 a 10 s).
## Piada que volta: o Fiado rouba uma coisa diferente por dia; no domingo acham a casinha dele.

const Actor := preload("res://scripts/actor.gd")
const RB := preload("res://scripts/semana/rubao.gd")
const AB := preload("res://scripts/semana/abertura.gd")

## dia -> o que o Fiado roubou (e de quem)
const FIADO_ROUBA := {
	2: ["um chinelo", "do Seu Firmino"], 3: ["o boné", "do Beto do Rolo"], 4: ["a chave 13", "do Tonhão"],
	5: ["o microfone", "do Bira FM"], 6: ["a peruca", "do Seu Dirceu"], 7: ["a calculadora", "do Beto, de novo"],
}

static var _espera := 12.0
static var _rodando := false

static func tick(M, delta: float) -> void:
	if not _rodando and not M.auto and M.state == "play" and GS.step == "semana": RB.zap_bom_dia(M)
	if _rodando or M.auto or M.map_id != "rua" or M.state != "play" or GS.step != "semana": return
	_espera -= delta
	if _espera > 0.0: return
	_espera = randf_range(35.0, 60.0)
	_rodando = true
	var qual: int = randi() % 4 if GS.current != "osvaldo" else randi() % 2
	if int(GS.f("gag_fiado_dia", 0)) != int(GS.f("dia", 2)): qual = 0   # o roubo do dia sempre aparece
	if qual == 2 and GS.current == "osvaldo": qual = 1
	# o Rubão passa de bicicleta uma vez por manhã e uma por tarde (de quarta em diante)
	var tn: int = int(GS.f("turno", 0))
	if tn < 2 and AB.aparece("rubao") and not GS.f("rubao_passou_%d_%d" % [int(GS.f("dia", 2)), tn], false) and int(GS.f("gag_fiado_dia", 0)) == int(GS.f("dia", 2)):
		qual = 9
	match qual:
		9: await RB.passa(M)
		3: await _jurema(M)
		0: await _fiado(M)
		1: await _genivaldo(M)
		_: await _cobranca(M)
	_rodando = false

static func _temp(M, pid: String, pos: Vector2) -> Node2D:
	var a = Actor.new()
	a.setup(pid)
	a.collision_layer = 0; a.collision_mask = 0
	M.map_data["ysort"].add_child(a)
	a.global_position = pos
	a.set_meta("cena", true)
	if M.npcs.has(pid) and is_instance_valid(M.npcs[pid]):   # o "de verdade" some enquanto o dublê passa
		M.npcs[pid].visible = false
		a.tree_exited.connect(func(): if M.npcs.has(pid) and is_instance_valid(M.npcs[pid]): M.npcs[pid].visible = true)
	return a

static func _corre(a, para: Vector2, spd: float) -> void:
	if is_instance_valid(a): await a.walk_to(para, spd)

static func _fiado(M) -> void:
	var d: int = int(GS.f("dia", 2))
	var r: Array = FIADO_ROUBA.get(d, FIADO_ROUBA[2])
	GS.setf("gag_fiado_dia", d)
	var y: float = M.player.global_position.y + 26.0
	var x0: float = M.player.global_position.x - 260.0
	var c := _temp(M, "fiado", Vector2(x0, y))
	var dono: String = {"2": "firmino", "3": "beto", "4": "tonhao", "5": "bira", "6": "dirceu", "7": "beto"}.get(str(d), "firmino")
	if dono == GS.current: dono = "firmino"
	var b := _temp(M, dono, Vector2(x0 - 50.0, y))
	Sfx.play("latido", -6)
	GS.toast.emit("O Fiado passou correndo com %s %s!" % [r[0], r[1]], "info")
	_corre(b, Vector2(x0 + 520.0, y), 110.0)
	await _corre(c, Vector2(x0 + 560.0, y), 150.0)
	_salva_roubo(String(r[0]) + " " + String(r[1]))
	if is_instance_valid(c): c.queue_free()
	await M.wait(1.2)
	if is_instance_valid(b): b.queue_free()

static func _genivaldo(M) -> void:
	var y: float = M.player.global_position.y - 30.0
	var x0: float = M.player.global_position.x + 240.0
	var g := _temp(M, "genivaldo", Vector2(x0, y))
	GS.toast.emit("Genivaldo, passando: \"Só mais uma... e depois mais uma...\"", "info")
	for i in 4:   # anda em zigue-zague, de bêbado
		await _corre(g, Vector2(x0 - 60.0 * (i + 1), y + (16.0 if i % 2 == 0 else -16.0)), 45.0)
	Sfx.play("tombo", -8)
	await M.wait(0.6)
	if is_instance_valid(g): g.queue_free()

static func _cobranca(M) -> void:
	var y: float = M.player.global_position.y + 30.0
	var x0: float = M.player.global_position.x + 280.0
	var n := _temp(M, "nelsinho", Vector2(x0, y))
	var o := _temp(M, "osvaldo", Vector2(x0 + 60.0, y))
	GS.toast.emit("Seu Osvaldo, correndo de sandália: \"NELSINHO! A CADERNETA!\"", "info")
	_corre(o, Vector2(x0 - 480.0, y), 95.0)
	await _corre(n, Vector2(x0 - 560.0, y), 135.0)
	if is_instance_valid(n): n.queue_free()
	await M.wait(1.0)
	if is_instance_valid(o): o.queue_free()

static func _jurema(M) -> void:
	var y: float = M.player.global_position.y + 28.0
	var x0: float = M.player.global_position.x - 300.0
	var n := _temp(M, "nelsinho", Vector2(x0 + 70.0, y))
	var j := _temp(M, "jurema", Vector2(x0, y))
	Sfx.grito("jurema", "radio")
	Palco.grita(M, j, "CADÊ MEU RÁDIO, INFELIZ DAS COSTA OCA?!", 2.2, Color("ff9d6b"))
	_corre(j, Vector2(x0 + 560.0, y), 125.0)
	await M.wait(0.6)
	Palco.grita(M, n, "É empréstimo!", 1.3)
	await _corre(n, Vector2(x0 + 660.0, y), 140.0)
	if is_instance_valid(n): n.queue_free()
	await M.wait(1.0)
	if is_instance_valid(j): j.queue_free()

static func _salva_roubo(t: String) -> void:
	var L: Array = GS.f("fiado_roubos", [])
	if not L.has(t): L.append(t)
	GS.setf("fiado_roubos", L)

## epílogo da piada: no domingo acham a casinha do Fiado
static func epilogo() -> String:
	var L: Array = GS.f("fiado_roubos", [])
	if L.size() < 2: return ""
	return "E NO FIM: acharam a casinha do Fiado. Lá dentro: %s. E o contrato do despejo do Beto, todo babado. Ninguém devolveu nada. O Fiado ganhou um osso de recompensa, que ele também roubou." % ", ".join(L)
