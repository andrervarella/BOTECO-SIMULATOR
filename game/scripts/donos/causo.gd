extends RefCounted
class_name Causo
## CAUSO DO DIA (31/12/2026): um desafio curto por dia, igual pra todo mundo. A primeira tentativa vale; depois é treino.
## O dia vira à meia-noite de Brasília. Guarda só no aparelho (user://causo.json).
const ARQ := "user://causo.json"
const MG := "res://scripts/minigames/%s.gd"
## [título, história, minigame, argumentos, conta]
const L := [
	["FUGA DO CARNÊ", "O Expedito achou o Adilson. Ao vivo.", "cobrador", [], "cobrador"],
	["GOLEIRO DE RESSACA", "O goleiro faltou. O Genivaldo só veio buscar uma gelada.", "goleiro", [], "goleiro"],
	["CAPINHA NA PRESSÃO", "Três celulares, um Beto e nenhuma garantia.", "bancada", [3], "bancada"],
	["MARMITA NO GRAU", "A Dona Neusa pediu comida. O Uélinton ofereceu emoção.", "grau", [], "grau"],
	["CERVEJA NA CABEÇA", "O garçom faltou. O garçom nunca existiu.", "equilibra", [], "equilibra"],
	["BALCÃO SEM DÓ", "Seis fregueses, um Osvaldo e o Fiado de olho na estufa.", "balcao", [3, 6], "balcao"],
	["LAÇO DO CÍCERO", "O Fiado aprendeu a desviar. O Cícero não.", "laco", [], "laco"],
	["PÊNALTI NA VÁRZEA", "Valendo a rodada e o respeito.", "penalti", [3], "penalti"],
	["BANDEJA DO SAMBA", "Quarenta pessoas dançando entre o balcão e a mesa.", "bandeja", [], "bandeja"],
	["MASSA NA PAREDE", "O Vardeci almoçou. A parede não espera.", "massa", [], "massa"]]
## [condição, dificuldade, bebida]
const COND := [["DIA NORMAL", 0.0, 0], ["DEPOIS DA SEGUNDA", 0.1, 1], ["DE RESSACA", 0.4, 0], ["CASA CHEIA", 0.55, 0], ["ABENÇOADO PELO PADRE", -0.3, 0], ["DEPOIS DA TERCEIRA", 0.2, 2]]
const NOTA := [[90, "LENDA DO BAIRRO", "O bairro parou pra ver. O Bira narrou errado, mas narrou."], [70, "ORGULHO DO BAR", "O Osvaldo quase sorriu. Quase."], [45, "DÁ PRO GASTO", "Ninguém aplaudiu. Também ninguém foi embora."],
	[20, "VERGONHA MÉDIA", "A Dona Cotinha viu. Então todo mundo viu."], [-1, "MANCHETE CERTA", "O Expedito já tá escrevendo. Com foto."]]

static func dia() -> int: return int((Time.get_unix_time_from_system() - 10800.0) / 86400.0)
static func data() -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system() - 10800.0)); return "%02d/%02d" % [d["day"], d["month"]]
## Anda pela lista sem repetir antes de passar por todos.
static func de(n: int) -> Dictionary:
	var c: Array = L[(n * 3) % L.size()]; var k: Array = COND[(n * 5 + int(n / 7.0)) % COND.size()]
	return {"n": n, "t": c[0], "h": c[1], "mg": c[2], "args": c[3], "conta": c[4], "cond": k[0], "hc": k[1], "beb": k[2]}
static func cria(c: Dictionary) -> Control:
	seed(int(c["n"]) * 7919)      # mesma sequência de sorte pra todo mundo
	return load(MG % c["mg"]).new.callv(c["args"])

static func pontos(c: Dictionary, r: Dictionary) -> int:
	var v := 0.0
	match String(c["conta"]):
		"cobrador": v = 0.55 + clampf(float(r.get("folga", 0.0)) / 15.0, 0, 1) * 0.35 + (0.1 if int(r.get("tombos", 0)) == 0 else 0.0) if r.get("win", false) else 0.05 * float(r.get("score", 0))
		"goleiro": v = float(r.get("defesas", 0)) / 5.0
		"bancada": v = float(r.get("vendidos", 0)) / 3.0 * 0.7 + float(r.get("score", 0)) / 3.0 * 0.3
		"grau": v = float(r.get("marmitas", 0)) / 3.0 * 0.6 + clampf(float(r.get("emocao", 0.0)), 0, 1) * 0.4
		"equilibra": v = float(r.get("pct", 0.0))
		"balcao": v = float(r.get("ok", 0)) / maxf(1.0, float(r.get("total", 1))) * 0.8 + float(r.get("perfeitos", 0)) / maxf(1.0, float(r.get("total", 1))) * 0.2
		"laco": v = (0.7 if r.get("win", false) else 0.1 * float(r.get("score", 0))) + clampf(0.3 - 0.06 * float(r.get("erros", 0)), 0, 0.3) * (1.0 if r.get("win", false) else 0.0)
		"penalti": v = float(r.get("gols", 0)) / 3.0
		"bandeja": v = float(r.get("copos", 0)) / 6.0 * 0.6 + clampf(float(r.get("cerveja", 0.0)), 0, 1) * 0.4
		"massa": v = clampf(float(r.get("cobertura", 0.0)), 0, 1) * 0.6 + clampf(float(r.get("reto", 0.0)), 0, 1) * 0.4
	return clampi(int(round(v * 100.0)), 0, 100)
static func nota(p: int) -> Array:
	for n in NOTA: if p >= int(n[0]): return n
	return NOTA[-1]

static func guardado() -> Dictionary:
	var f := FileAccess.open(ARQ, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	return d if d is Dictionary else {}
static func valeu(n: int) -> bool: return int(guardado().get("dia", 0)) == n
static func guarda(n: int, p: int) -> void:
	if valeu(n): return
	var g := guardado(); var s := int(g.get("seq", 0)) + 1 if int(g.get("dia", 0)) == n - 1 else 1
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"dia": n, "pts": p, "seq": s, "melhor": maxi(p, int(g.get("melhor", 0)))}))

# ------------------------------------------------------------------ telas
static func abre(menus) -> void:
	var M = menus.main; var n := dia(); var c := de(n); var g := guardado(); var ja := valeu(n)
	var W: Control = menus._dim(0.0); _fundo(W)
	var vs: Vector2 = W.get_viewport_rect().size; var x := vs.x * 0.5
	Zap._t(W, "CAUSO DO DIA  •  %s" % data(), Rect2(20, 14, vs.x - 40, 28), 20, UiTheme.CREAM)
	Zap._t(W, c["t"], Rect2(20, 44, vs.x - 40, 58), 44, UiTheme.YELLOW)
	Zap._t(W, c["h"], Rect2(60, 104, vs.x - 120, 50), 20, UiTheme.CREAM, false)
	Zap._t(W, "Hoje: " + String(c["cond"]), Rect2(20, 158, vs.x - 40, 30), 22, UiTheme.ORANGE)
	if ja:
		var nt := nota(int(g["pts"])); Zap._t(W, "Você fez %d de 100: %s" % [int(g["pts"]), nt[1]], Rect2(20, 200, vs.x - 40, 34), 24, UiTheme.GREEN)
		Zap._t(W, "%s Amanhã tem outro." % ("%d dias seguidos!" % int(g["seq"]) if int(g["seq"]) > 1 else "Uma tentativa por dia vale."), Rect2(20, 236, vs.x - 40, 26), 17, UiTheme.CREAM, false)
	else: Zap._t(W, "É o mesmo desafio pra todo mundo hoje.\nA primeira tentativa é a que vale.", Rect2(20, 200, vs.x - 40, 56), 19, UiTheme.CREAM, false)
	var av := Zap._t(W, "", Rect2(20, 270, vs.x - 40, 26), 16, UiTheme.YELLOW, false)
	var y := vs.y - 60.0
	if ja:
		menus._btn(W, "MANDAR PRO GRUPO", func(): Zap.manda(M, cartao(c, int(g["pts"])), convite(c, int(g["pts"])), av), 220).position = Vector2(x - 325, y)
		menus._btn(W, "Treinar", func(): joga(menus, c), 200).position = Vector2(x - 95, y)
	else: menus._btn(W, "VALENDO!", func(): joga(menus, c), 270).position = Vector2(x - 165, y)
	menus._btn(W, "Voltar", menus.open_title, 160).position = Vector2(x + 115, y)

static func _fundo(W: Control) -> void:
	var a := "res://assets/ui/title_keyart.png"
	if ResourceLoader.exists(a): Zap._i(W, load(a), Rect2(Vector2.ZERO, W.get_viewport_rect().size))
	Zap._c(W, Rect2(Vector2.ZERO, W.get_viewport_rect().size), Color(0.07, 0.04, 0.03, 0.88))

static func joga(menus, c: Dictionary) -> void:
	var M = menus.main; menus._clear(); GS.new_game()      # só na memória: o jogo salvo não muda
	var antes := GS.sem_salvar; GS.sem_salvar = true
	GS.setf("causo", {"hc": c["hc"], "beb": c["beb"]}); M._conta("causo")
	var r: Dictionary = await M.run_minigame(cria(c))
	randomize(); GS.setf("causo", {}); GS.sem_salvar = antes
	var p := pontos(c, r); var treino := valeu(int(c["n"]))
	if not treino: guarda(int(c["n"]), p); M._conta("causo-fim")
	M.touch.hide(); M.hud.hide(); M.state = "title"; Sfx.music("bar"); Sfx.play("vitoria" if p >= 70 else ("tumtss" if p >= 20 else "meme_trombone"), -4)
	if treino: GS.toast.emit("Treino: %d de 100. O que vale é a primeira." % p, "info")
	abre(menus)
	if treino:
		var l := Zap._t(menus.layer, "Treino: %d de 100" % p, Rect2(20, 270, menus.layer.get_viewport_rect().size.x - 40, 26), 18, UiTheme.BLUE); l.z_index = 1

static func quad(p: int) -> String: return "🟩".repeat(int(p / 20.0)) + "⬜".repeat(5 - int(p / 20.0))
static func convite(c: Dictionary, p: int) -> String:
	return "Causo do Dia %s\n%s, %s\n%s %d de 100: %s\nDuvido você fazer melhor:" % [data(), c["t"], c["cond"], quad(p), p, nota(p)[1]]
static func cartao(c: Dictionary, p: int) -> Control:
	var P := Control.new(); P.theme = UiTheme.make(); P.size = Vector2(1080, 1350); var n := nota(p)
	Zap._i(P, load("res://assets/ui/title_keyart.png"), Rect2(0, 0, 1080, 1350)); Zap._c(P, Rect2(0, 0, 1080, 1350), Color(0.07, 0.04, 0.03, 0.84))
	Zap._t(P, "CAUSO DO DIA  •  %s" % data(), Rect2(40, 60, 1000, 80), 56, UiTheme.CREAM); Zap._t(P, c["t"], Rect2(40, 150, 1000, 230), 104, UiTheme.YELLOW)
	Zap._t(P, "Hoje: " + String(c["cond"]), Rect2(40, 390, 1000, 70), 50, UiTheme.ORANGE)
	Zap._t(P, str(p), Rect2(40, 470, 1000, 330), 300, Color.WHITE); Zap._t(P, "DE 100", Rect2(40, 800, 1000, 70), 54, UiTheme.CREAM)
	for i in 5: Zap._c(P, Rect2(290 + i * 104, 890, 84, 84), Color("38a84e") if p >= (i + 1) * 20 else Color("5a4a3a"))
	Zap._t(P, n[1], Rect2(40, 1000, 1000, 100), 78, UiTheme.GREEN); Zap._t(P, n[2], Rect2(80, 1095, 920, 110), 40, UiTheme.CREAM, false)
	Zap._t(P, "BOTECO SIMULATOR  •  duvido você fazer melhor", Rect2(40, 1240, 1000, 70), 38, UiTheme.YELLOW)
	return P
