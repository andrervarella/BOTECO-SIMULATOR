extends Node2D
class_name Vida
## BAIRRO QUE VIVE SOZINHO (23/12/2026): os trigêmeos do Tonhão jogam bola na pracinha, os pombos comem
## no coreto e voam quando você chega, e o povo solta uma frase curta quando você passa perto.
## Nada disso gasta ação, abre menu ou para o jogo.

const P := preload("res://scripts/semana/palco.gd")
const Actor := preload("res://scripts/actor.gd")
const CAMPO := [Vector2(840, 668), Vector2(940, 722), Vector2(1080, 676)]
const POMBOS := [Vector2(2070, 668), Vector2(2110, 752), Vector2(2190, 660), Vector2(2230, 746), Vector2(1330, 628), Vector2(1362, 640)]
const PAPO := {
	"genivaldo": ["Hic!", "Só mais uma..."], "bira": ["Som, som, testando...", "É da Bira FM!"], "gumercindo": ["Bah...", "Que mate bueno."],
	"firmino": ["Uai...", "Cadê meus óculo?"], "nelsinho": ["Psiu, relógio?", "Paguei ontem!"], "naldo": ["Lá lá láááá...", "Ela voltaaaa..."],
	"dirceu": ["No meu tempo...", "Bando de vagabundo."], "jurandir": ["Essa lata é minha!"], "expedito": ["URGENTE!", "Fonte segura!"],
	"prefeito": ["Conto com seu voto!", "Vamos asfaltar!"], "padre": ["Paz e quermesse!"], "lourival": ["MARCA! MARCA!"], "uelinton": ["Tô chegando, chefe!"],
	"cicero": ["Olha o espeto!"], "tico": ["Caiu do caminhão!"], "zuleide": ["Sai, quebranto!"], "dico": ["Égua!"],
}
var M
var kids: Array = []
var bola: Sprite2D
var com := 0
var espera := 1.0
var voando := false
var b0: Vector2
var b1: Vector2
var bt := 0.0
var pombos: Array = []   # [sprite, casa, estado, t, vel]
var fala_t := 5.0

static func poe(m) -> void:
	if m.auto: return
	var v := Vida.new(); v.name = "vida"; v.M = m
	m.map_data["node"].add_child(v)
	v._monta()

func _monta() -> void:
	var ys: Node2D = M.map_data["ysort"]
	if GS.minutes < 18 * 60:
		for i in 3:
			var a = Actor.new(); a.setup("trigemeo%d" % (i + 1)); a.collision_layer = 0; a.collision_mask = 0
			ys.add_child(a); a.global_position = CAMPO[i]; a.face(["e", "n", "w"][i]); kids.append(a)
		bola = P.objeto(M, "bola", CAMPO[0] + Vector2(16, -2), 13.0)
	for p in POMBOS:
		var s := P.objeto(M, "pombo", p, 22.0)
		s.flip_h = randf() < 0.5
		pombos.append([s, p, "chao", randf() * 3.0, Vector2.ZERO])

func _process(d: float) -> void:
	if M.player == null or not M.player.is_inside_tree(): return
	var pl: Vector2 = M.player.global_position
	_pombos(d, pl)
	if not kids.is_empty(): _bola(d, pl)
	fala_t -= d
	if fala_t <= 0.0 and M.state == "play":
		fala_t = randf_range(6.0, 11.0)
		var perto := []
		for pid in M.npcs:
			if PAPO.has(pid) and is_instance_valid(M.npcs[pid]) and M.npcs[pid].visible and M.npcs[pid].global_position.distance_to(pl) < 230.0 and pid != M.near_id: perto.append(pid)
		if not perto.is_empty():
			var q: String = perto[randi() % perto.size()]
			P.grita(M, M.npcs[q], PAPO[q][randi() % PAPO[q].size()], 1.6)

func _bola(d: float, pl: Vector2) -> void:
	if voando:
		bt += d / 0.75
		var k := minf(bt, 1.0)
		bola.global_position = b0.lerp(b1, k) - Vector2(0, sin(k * PI) * 44.0)
		bola.rotation += d * 9.0
		# bolada no jogador que passa no meio da pelada
		if M.state == "play" and k > 0.25 and k < 0.85 and Vector2(bola.global_position.x, b0.lerp(b1, k).y).distance_to(pl) < 26.0:
			Sfx.play("meme_bonk", -4)
			P.pula(M.player.sprite, 1, 6.0)
			P.grita(M, kids[(com + 2) % 3], "Foi mal, tio!", 1.4)
			Sfx.grito("trigemeos", "tio%d" % ((com + 2) % 3 + 1), 1.0)
			b0 = bola.global_position; bt = 0.0; b1 = kids[(com + 1) % 3].global_position + Vector2(10, -2)
		if k >= 1.0:
			voando = false; com = (com + 1) % 3; espera = randf_range(0.35, 1.1)
		return
	espera -= d
	if espera <= 0.0:
		var de = kids[com]; var para = kids[(com + 1) % 3]
		if randf() < 0.3:   # quem vai receber corre pra outro canto
			var alvo: Vector2 = CAMPO[(com + 1) % 3] + Vector2(randf_range(-40, 40), randf_range(-14, 14))
			if not para._andando: para.walk_to(alvo, 90.0)
			b1 = alvo + Vector2(10, -2)
		else: b1 = para.global_position + Vector2(10, -2)
		de.face_to(b1); b0 = bola.global_position; bt = 0.0; voando = true
		if de.global_position.distance_to(pl) < 260.0: Sfx.play("chute_gol", -20)
		if randf() < 0.12:
			var q: int = randi() % 4
			P.grita(M, de, ["TOCA!", "É MINHA!", "GOOOL!", "Foi mão!"][q], 1.0)
			var longe: float = de.global_position.distance_to(pl)   # de longe some: criança gritando sem parar cansa
			if longe < 300.0 and M.state == "play": Sfx.grito("trigemeos", ["toca", "minha", "gol", "mao"][q] + str(com + 1), -3.0 - longe / 25.0)

func _pombos(d: float, pl: Vector2) -> void:
	for b in pombos:
		var s: Sprite2D = b[0]
		b[3] += d
		match String(b[2]):
			"chao":
				s.offset.y = 1.5 if fmod(b[3], 1.7) < 0.18 or fmod(b[3], 2.9) > 2.7 else 0.0   # bica o chão
				if pl.distance_to(s.global_position) < 62.0:
					b[2] = "voa"; b[3] = 0.0; b[4] = Vector2(signf(s.global_position.x - pl.x + 0.1) * randf_range(120, 200), -randf_range(150, 220))
					s.flip_h = b[4].x < 0; s.z_index = 6
			"voa":
				s.texture = load(P.PROP % ("pombo_v1" if fmod(b[3], 0.18) < 0.09 else "pombo_v2"))
				s.global_position += b[4] * d
				if b[3] > 3.0: b[2] = "fora"; b[3] = 0.0; s.visible = false
			"fora":
				if b[3] > 7.0 and pl.distance_to(b[1]) > 170.0:
					b[2] = "chao"; b[3] = 0.0; s.texture = load(P.PROP % "pombo"); s.global_position = b[1]; s.visible = true; s.z_index = 0
