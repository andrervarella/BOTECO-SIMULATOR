extends Control
class_name Teatrinho
## TEATRINHO (27/12/2026): todo desfecho que não tem ilustração ganha uma ceninha animada do lado do texto.
## Lê o próprio cartão: quem é citado vira ator, e a palavra mais forte decide a ação. Nada é lido parado.

const ACOES := [["briga", "brigas?|brigou|brigando|brigaram|socos?|apanhou|apanhar|tapas?|vassouradas?|bolo voou"], ["tombo", "caiu|caiu de cara|tropeçou|tombo|desmaiou|rolou|escorregou|derrubou|afundou"],
	["fuga", "fugiu|foge|correu|correndo|saiu voando|disparou|perseguiu|perseguição"], ["danca", "dança|dançou|dançaram|dançando|sambou|samba|pagode|passinho|rebolou|valsa|baile"],
	["foto", "fotos?|filmou|postou|vídeo|manchete"], ["choro", "chorou|chorando|lágrimas?|soluçou|soluçando"], ["bebe", "cervejas?|pinga|chopes?|goles?|bebeu|gelada|saideira"],
	["grito", "gritou|berrou|ao vivo|microfone|bira fm|berro|anunciou"], ["grana", "r\\$|pagou|dinheiro|gorjeta|troco|moedas?|lucro|cobrou"], ["festa", "palmas|aplaudiu|aplaudiram|aplaudido|campeão|campeã|comemorou|venceu|ganhou|abraçou|abraçaram"]]
## Finais e casos em que a leitura automática erra o ator ou o clima: [ação, elenco].
const FIXO := {"A chave": ["calmo", ["osvaldo", "beto"]], "Perdeu de novo": ["susto", ["osvaldo", "gumercindo"]], "Guerra santa na oficina": ["susto", ["padre"]], "Caminho aberto": ["calmo", []], "Concha de costas": ["calmo", []],
	"O Tonhão pagou!": ["grana", ["firmino", "tonhao", "genivaldo"]], "Pesca urbana": ["choro", ["jurandir", "cicero"]], "Caiu na semifinal": ["papo", ["", "gumercindo"]], "Hércules de chinelo": ["papo", []], "A OBRA ACABOU!": ["festa", ["adilson"]],
	"Penitência": ["papo", ["", "padre"]], "Sábado de sofrência": ["danca", ["adilson"]]}
const NEGA := ["sem", "ninguém", "não", "nem", "quase", "ia", "tentou", "nunca", "nenhuma", "nenhum"]
static var _re := {}
static func _acha(txt: String, padrao: String) -> Array:
	if not _re.has(padrao): _re[padrao] = RegEx.create_from_string("(?<![a-zà-ÿ])(?:%s)(?![a-zà-ÿ])" % padrao)
	return (_re[padrao] as RegEx).search_all(txt)
const NOMES := {"adilson": ["Adilson"], "tonhao": ["Tonhão"], "osvaldo": ["Osvaldo"], "nelsinho": ["Nelsinho"], "firmino": ["Firmino"], "genivaldo": ["Genivaldo"], "gumercindo": ["Gumercindo"], "beto": ["Beto"],
	"naldo": ["Naldo"], "bira": ["Bira"], "zemaria": ["Zé Maria"], "expedito": ["Expedito"], "uelinton": ["Uélinton"], "jurandir": ["Jurandir"], "dico": ["Zizico"], "padre": ["Padre"], "prefeito": ["Prefeito"], "lourival": ["Lourival"],
	"nalva": ["Nalva"], "rosi": ["Rosimeire"], "dirceu": ["Dirceu"], "cicero": ["Cícero"], "tico": ["Tico"], "rubao": ["Rubão"], "jurema": ["Jurema"]}
const FUNDO := {"rua": ["calcada_bg", 0.915], "bar": ["balcao_vazio_bg", 0.785], "oficina": ["desc_oficina", 0.95]}

var elenco := []               # até 3
var acao := "papo"
var cao := false
var bom := true
var t := 0.0
var _bg: Texture2D
var _chao := 0.93

static func monta(titulo: String, texto: String, quem: String, mapa: String, saldo: int) -> Teatrinho:
	var n := Teatrinho.new(); n.custom_minimum_size = Vector2(284, 160); n.clip_contents = true; n.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tudo := titulo + " " + texto; var b := tudo.to_lower(); n.bom = saldo >= 0; n.cao = "Fiado" in texto
	n.elenco = [quem]
	var achou := []
	for pid: String in NOMES:
		if pid == quem: continue
		for nm: String in NOMES[pid]:
			var i := tudo.find(nm)
			if i >= 0: achou.append([i, pid])
	achou.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for x: Array in achou:
		if n.elenco.size() < 3 and ResourceLoader.exists("res://assets/chars/%s.png" % x[1]): n.elenco.append(x[1])
	# vale a palavra que aparece por último: é na tirada final que está a graça. Palavra negada ("sem briga", "ninguém chorou") não conta.
	var ult := -1; var luto := not _acha(b, "velório|viúva|defunto|caixão|enterro|falecido").is_empty()
	for a: Array in ACOES:
		if luto and a[0] in ["festa", "danca"]: continue
		for m: RegExMatch in _acha(b, a[1]):
			var i := m.get_start(); var antes := b.substr(maxi(0, i - 30), mini(30, i)).strip_edges().split(" "); var neg := false
			for w in antes.slice(maxi(0, antes.size() - 2)): neg = neg or w in NEGA
			if not neg and i > ult: ult = i; n.acao = a[0]
	# quem faz a ação é o último citado antes dela ("o Firmino chorou" = Firmino chorando); "você" é o jogador
	if ult >= 0 and n.acao != "grana":
		var suj := -1; var qual: String = quem
		for pid: String in NOMES:
			for nm: String in NOMES[pid]:
				var i := tudo.rfind(nm, ult) if ult > 0 else -1
				if i > suj and pid in n.elenco: suj = i; qual = pid
		if b.rfind("você", ult) > suj: qual = quem
		n.elenco.erase(qual); n.elenco.push_front(qual)
	if n.elenco.size() < 2 and n.acao in ["briga", "papo", "grana"]: n.acao = "grana" if n.acao == "grana" else ("calmo" if n.bom else "susto")
	if FIXO.has(titulo):
		n.acao = FIXO[titulo][0]; var el := []
		for p: String in FIXO[titulo][1]: el.append(quem if p == "" else p)
		if not el.is_empty(): n.elenco = el
	var f: Array = FUNDO.get(mapa, FUNDO["rua"]); n._bg = load("res://assets/ui/minigames/%s.png" % f[0]); n._chao = f[1]
	return n

func _process(d: float) -> void:
	t += d; queue_redraw()

func _sheet(pid: String, p: Vector2, row: int, col: int, e := 1.0, rot := 0.0, esq := Vector2.ONE) -> void:
	var nome := pid
	if pid == "osvaldo" and bool(GS.f("bigode_raspado", false)): nome = "osvaldo_sem_bigode"
	var tex := Vivo.tx("res://assets/chars/%s.png" % nome)
	if tex == null: return
	var s := 1.45 * e; Vivo.elipse(self, p, 13.0 * s, 3.4 * s)
	draw_set_transform(p, rot, esq); draw_texture_rect_region(tex, Rect2(-32.0 * s, -62.0 * s, 64.0 * s, 64.0 * s), Rect2(mini(col, int(tex.get_width() / 64.0) - 1) * 64, row * 64, 64, 64)); draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg:
		var k := maxf(W / _bg.get_width(), H / _bg.get_height()) * 1.35; var bw := _bg.get_width() * k; var bh := _bg.get_height() * k
		draw_texture_rect(_bg, Rect2((W - bw) * (0.5 + 0.06 * sin(t * 0.4)), H - bh * _chao - 6.0 + 0.0 * H, bw, bh), false, Color(0.86, 0.84, 0.88))
	var y := H - 12.0; var c := fposmod(t, 3.0); var a: String = elenco[0]; var b: String = elenco[1] if elenco.size() > 1 else ""; var x := W * (0.36 if b != "" else 0.5); var xb := W * 0.66
	if elenco.size() > 2: _sheet(elenco[2], Vector2(W * 0.88, y - 8), 3, 0, 0.86, 0.0, Vector2(1, 1.0 + 0.02 * sin(t * 5.0)))
	var r := 1.0 + 0.02 * sin(t * 4.0); var anda := 1 + int(t * 9.0) % 4
	match acao:
		"briga":
			var g := 6.0 * sin(t * 34.0) if c > 0.7 and c < 2.2 else 0.0
			_sheet(a, Vector2(x + 14 + g, y), 1, anda if c < 0.7 else 0); _sheet(b, Vector2(xb - 14 - g, y), 3, anda if c < 0.7 else 0)
			if c > 0.7 and c < 2.2:
				for i in 6: draw_circle(Vector2(W * 0.51 + cos(t * 9.0 + i) * 24.0, y - 40 + sin(t * 11.0 + i * 2.0) * 16.0), 13.0 + 4.0 * sin(t * 13.0 + i), Color(0.95, 0.93, 0.88, 0.92))
				MgUi.estouro(self, Vector2(W * 0.51, y - 66), ["POF!", "PLAFT!", "TUM!"][int(t * 1.5) % 3], 22, Color("ff5a3c"), fposmod(c - 0.7, 0.75), 0.75)
		"tombo":
			var cai := clampf((c - 0.7) / 0.18, 0.0, 1.0) if c < 2.5 else 0.0
			_sheet(a, Vector2(lerpf(W * 0.12, x, clampf(c / 0.7, 0, 1)), y - 6.0 * sin(cai * PI)), 1, anda if c < 0.7 else 0, 1.0, cai * 1.5)
			if c > 0.9 and c < 2.5:
				for i in 3: _estrela(Vector2(x + 48 + cos(t * 6.0 + i * 2.1) * 18.0, y - 34 + sin(t * 6.0 + i * 2.1) * 6.0), 5.0)
			if b != "": _sheet(b, Vector2(xb + 14, y - (absf(sin(t * 9.0)) * 7.0 if c > 0.9 else 0.0)), 3, 0)
		"fuga":
			var fx := fposmod(t * 120.0, W + 160.0) - 60.0; _sheet(a, Vector2(fx, y - absf(sin(t * 16.0)) * 4.0), 1, anda)
			if b != "": _sheet(b, Vector2(fx - 74, y - absf(sin(t * 16.0 + 1.0)) * 4.0), 1, anda)
			for i in 3: Vivo.elipse(self, Vector2(fx - 24 - i * 11, y - 3 - i * 2), 7.0 - i, 4.0 - i, 0.22)
		"danca":
			var i := 0
			for q: String in elenco.slice(0, 2): _sheet(q, Vector2(x if i == 0 else xb, y - absf(sin(t * 7.0 + i)) * 9.0), [0, 1, 0, 3][int(t * 3.0 + i) % 4], anda, 1.0, 0.10 * sin(t * 7.0)); i += 1
			Vivo.notas(self, Vector2(W * 0.5, y - 84), 1.0, t)
		"foto":
			_sheet(a, Vector2(x, y), 0, 0, 1.0, 0.0, Vector2(1, r))
			if b != "": _sheet(b, Vector2(xb, y), 0, 0, 1.0, 0.0, Vector2(1, r))
			if c > 1.0 and c < 1.35: draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, 1.0 - (c - 1.0) / 0.35))
			draw_rect(Rect2(10, 10, W - 20, H - 20), Color(1, 1, 1, 0.55), false, 2.0); draw_circle(Vector2(24, 24), 5.0, Color(1, 0.15, 0.1, 0.5 + 0.5 * sin(t * 6.0)))
		"choro":
			_sheet(a, Vector2(x + sin(t * 30.0), y), 0, 0, 1.0, 0.0, Vector2(1, 0.96))
			for i in 6: var u := fposmod(t * 1.1 + i / 6.0, 1.0); var s := -1.0 if i % 2 == 0 else 1.0; draw_circle(Vector2(x + s * (8.0 + 22.0 * u), y - 66 - 16.0 * sin(u * PI) + 50.0 * u * u), 3.0, Color("7fd0ff", 1.0 - u * 0.5))
			if b != "": _sheet(b, Vector2(xb, y), 3, 0, 1.0, 0.0, Vector2(1, r))
		"bebe":
			var i := 0
			for q: String in elenco.slice(0, 2):
				var px := x if i == 0 else xb; var up := clampf(sin(t * 2.4 + i * 1.6), 0.0, 1.0); _sheet(q, Vector2(px, y), 1 if i == 0 else 3, 0, 1.0, (-0.10 if i == 0 else 0.10) * up)
				_copo(Vector2(px + (19 if i == 0 else -19), y - 36 - 22.0 * up), (-0.9 if i == 0 else 0.9) * up); i += 1
		"grito":
			_sheet(a, Vector2(x, y), 1 if b != "" else 0, 0, 1.0, 0.03 * sin(t * 40.0))
			for i in 3: var u := fposmod(t * 1.2 + i / 3.0, 1.0); draw_arc(Vector2(x + 18, y - 62), 12.0 + 40.0 * u, -0.6, 0.6, 12, Color(UiTheme.YELLOW, 1.0 - u), 4.0, true)
			if b != "": _sheet(b, Vector2(xb + 8.0 * clampf(sin(t * 3.0), 0, 1), y), 3, 0, 1.0, 0.12)
		"grana":
			_sheet(a, Vector2(x, y), 1 if b != "" else 0, 0, 1.0, 0.0, Vector2(1, r))
			if b != "": _sheet(b, Vector2(xb, y), 3, 0, 1.0, 0.0, Vector2(1, 2.0 - r))
			for i in 4:
				var u := fposmod(t * 0.8 + i / 4.0, 1.0); var de := Vector2(xb if bom and b != "" else x, y - 44); var ate := Vector2(x, y - 44) if bom and b != "" else Vector2(xb if b != "" else x + 60, y - (44 if b != "" else 90))
				var q := de.lerp(ate, u) - Vector2(0, 34.0 * sin(u * PI)); draw_circle(q, 6.0, Color("6a4410")); draw_circle(q, 4.8, Color("ffcf3a")); draw_circle(q - Vector2(1.4, 1.4), 1.5, Color("fff3b0"))
		"festa":
			var i := 0
			for q: String in elenco.slice(0, 2): _sheet(q, Vector2(x if i == 0 else xb, y - absf(sin(t * 6.5 + i * 0.8)) * 13.0), 0, 0); i += 1
			for j in 14: var u := fposmod(t * 0.5 + j * 0.071, 1.0); draw_rect(Rect2(fposmod(j * 53.0 + 10.0 * sin(t * 3.0 + j), W), H * u, 4, 6), [Color("ffd23d"), Color("ff5a3c"), Color("2fb457"), Color("2fa8ff")][j % 4])
		"calmo":      # sozinho com a vida: respira, olha pros lados
			_sheet(a, Vector2(x, y), [0, 0, 3, 0, 1][int(t * 0.8) % 5], 0, 1.0, 0.0, Vector2(1, r))
			if b != "": _sheet(b, Vector2(xb, y), 3, 0, 1.0, 0.0, Vector2(1, 2.0 - r))
		"susto":
			_sheet(a, Vector2(x + 1.6 * sin(t * 42.0), y), 0, 0)
			if b != "": _sheet(b, Vector2(xb, y), 3, 0, 1.0, 0.0, Vector2(1, r))
			MgUi.estouro(self, Vector2(x + 34, y - 88), "!", 30, UiTheme.YELLOW, fposmod(t, 1.2), 1.2)
		_:
			_sheet(a, Vector2(x, y), 1 if b != "" else 0, 0, 1.0, 0.0, Vector2(1, 1.0 + 0.03 * sin(t * 9.0) * float(c < 1.5)))
			if b != "": _sheet(b, Vector2(xb, y), 3, 0, 1.0, 0.0, Vector2(1, 1.0 + 0.03 * sin(t * 9.0) * float(c >= 1.5)))
			var p := Vector2(x if c < 1.5 or b == "" else xb, y - 98); draw_circle(p, 13.0, Color("2a130a")); draw_circle(p, 11.0, Color("fff8e6"))
			for i in 3: draw_circle(p + Vector2(-6 + i * 6, 0.0 - 2.0 * absf(sin(t * 6.0 + i))), 1.9, Color("3a2012"))
	if cao: Vivo.fiado(self, y + 6.0, -30.0, W + 30.0, 1.05, 1.0, Vector2.ZERO, t, 62.0)
	draw_rect(Rect2(0, 0, W, H), Color(0.16, 0.08, 0.04, 0.9), false, 3.0)

func _copo(p: Vector2, rot: float) -> void:
	draw_set_transform(p, rot, Vector2.ONE); draw_rect(Rect2(-5, -8, 10, 15), Color("2a130a")); draw_rect(Rect2(-4, -7, 8, 13), Color("f2b632")); draw_rect(Rect2(-4, -8, 8, 4), Color("fff8e6")); draw_set_transform(Vector2.ZERO)
func _estrela(c: Vector2, r: float) -> void:
	var o := PackedVector2Array()
	for i in 10: o.append(c + Vector2.from_angle(TAU * i / 10.0 - PI / 2.0) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(o, Color("ffd93b"))
