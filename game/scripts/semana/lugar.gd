extends RefCounted
class_name Lugar
## MEU LUGAR NO BAR (25/12/2026): status do JOGADOR por tempo de jogo.
## Quanto mais tempo de boteco, melhor o lugar cativo no bar do Osvaldo: do engradado até a estátua.
## É só status: não dá dinheiro, XP nem vantagem. Nunca cai e não some ao começar jogo novo (arquivo próprio).
## Só conta tempo jogando de verdade: 45 s sem tocar na tela, o relógio para.

const PATH := "user://boteco_lugar.json"
const PARADO := 45.0        # segundos sem toque até parar de contar
const POS := Vector2(86, 237)   # embaixo da sinuca, à esquerda da porta (px do mapa do bar)
## [minutos, status, o lugar, o que o Osvaldo anotou na caderneta]
const NIVEIS := [
	[0, "Só Tô de Passagem", "Em pé no balcão", "Freguês novo. Tá em pé. Diz que não demora."],
	[10, "Vou Tomar Só Uma", "Engradado de cerveja", "Sentou no engradado e não reclamou. Suspeito."],
	[30, "Só Mais Uma e Eu Vou", "Banquinho calçado com papelão", "Falou que ia embora às oito. São dez. Ganhou banquinho."],
	[60, "Perdeu o Último Ônibus", "Cadeira remendada na fita", "A perna da cadeira tá na fita. A do freguês, quase."],
	[120, "Sabe a Senha do Wi-Fi", "Cadeira com almofada", "A almofada é da Dona Cotinha. Ela ainda tá procurando."],
	[180, "Jantou Amendoim Três Vezes", "Cadeira estofada com nome", "Botei o nome na cadeira. A lápis, que eu não sou bobo."],
	[300, "Recebe Carta no Bar", "Banco de carro no tijolo", "O Tonhão arrumou o banco. De qual carro, eu não perguntei."],
	[480, "Chega Antes do Dono", "Poltrona reclinável", "Cheguei pra abrir o bar e a poltrona já tava ocupada. Por dentro."],
	[720, "Consta no Inventário", "Trono de garrafa", "Contei o estoque: 40 garrafas, 3 mesas e esse freguês."],
	[960, "Dono do Bar, Menos no Papel", "Trono de ouro (tinta spray)", "Pediram fiado pro freguês. O freguês deu. Com o meu dinheiro."],
	[1200, "Patrimônio Tombado do Boteco", "Estátua", "A estátua bebe menos e não pede fiado. Prefiro ela."],
]
## Vistoria: o que se acha no lugar quando se olha de perto (muda a cada olhada).
const VISTORIA := [
	"Tem migalha de coxinha. A investigação aponta pro Genivaldo.",
	"Alguém guardou o lugar com um chinelo. Só um pé.",
	"O Fiado dormiu aqui. Deixou pelo de lembrança.",
	"Tem um bilhete: \"volto já\". É de março.",
	"Ainda tá quente. Melhor não perguntar.",
	"O Nelsinho tentou alugar esse lugar por hora. Tinha tabela.",
	"Acharam uma tampinha premiada. O prêmio venceu em 1998.",
	"O Beto passou e perguntou quanto quer nele.",
	"Dona Cotinha anotou quantas vezes você levantou. Foram poucas.",
	"Range quando senta. O lugar também.",
]
const VOLTOU := ["O Genivaldo sentou no seu lugar. O Osvaldo tirou no pano de prato.", "Seu lugar pegou poeira. O Fiado limpou. Com a barriga.",
	"Guardaram seu lugar com um chinelo. Pode sentar."]

static var seg := 0.0         # segundos jogados
static var visto := 0         # último nível já comemorado
static var ultimo := 0.0      # quando jogou pela última vez (unix)
static var teste := false     # cena de teste e robô: não grava
static var voltou := false    # ficou 8 h ou mais longe do boteco
static var _lido := false

static func carrega() -> void:
	if _lido: return
	_lido = true
	if teste or not FileAccess.file_exists(PATH): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(d) != TYPE_DICTIONARY: return
	seg = maxf(0.0, float(d.get("seg", 0.0))); ultimo = float(d.get("ultimo", 0.0))
	visto = clampi(int(d.get("visto", 0)), 0, nivel())
	voltou = ultimo > 0.0 and Time.get_unix_time_from_system() - ultimo > 28800.0

static func grava() -> void:
	if teste: return
	ultimo = Time.get_unix_time_from_system()
	var fh := FileAccess.open(PATH, FileAccess.WRITE)
	if fh: fh.store_string(JSON.stringify({"seg": seg, "visto": visto, "ultimo": ultimo}))

static func nivel_de(s: float) -> int:
	var n := 0
	for i in NIVEIS.size():
		if s >= float(NIVEIS[i][0]) * 60.0: n = i
	return n
static func nivel() -> int: return nivel_de(seg)
static func status() -> String: return String(NIVEIS[nivel()][1])
static func arte(n: int) -> Texture2D: return load("res://assets/ui/lugar/lugar_%d.png" % n) if n > 0 else FlowUi.icone("cerveja")

static func tempo(s := -1.0) -> String:
	var m := int((seg if s < 0.0 else s) / 60.0)
	if m < 60: return "%d min" % m
	return "%dh" % (m / 60) if m % 60 == 0 else "%dh %02dmin" % [m / 60, m % 60]

## Quanto da barra até o próximo lugar já encheu (0 a 1).
static func fracao() -> float:
	var n := nivel()
	if n >= NIVEIS.size() - 1: return 1.0
	var a := float(NIVEIS[n][0]) * 60.0; var b := float(NIVEIS[n + 1][0]) * 60.0
	return clampf((seg - a) / (b - a), 0.0, 1.0)

static func proximo() -> String:
	var n := nivel()
	if n >= NIVEIS.size() - 1: return "Não tem lugar melhor. Só se o Osvaldo te der a chave."
	return "Falta%s %s de boteco pra virar \"%s\"" % ["" if _falta(n) == 1 else "m", tempo(_falta(n) * 60.0), NIVEIS[n + 1][1]]
static func _falta(n: int) -> int: return maxi(1, ceili((float(NIVEIS[n + 1][0]) * 60.0 - seg) / 60.0))

static func barra(larg: float, de: float, ate: float, M: Node = null) -> ProgressBar:
	var pb := ProgressBar.new(); pb.show_percentage = false; pb.custom_minimum_size = Vector2(larg, 14)
	pb.max_value = 1.0; pb.step = 0.001; pb.value = de; pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fu := StyleBoxFlat.new(); fu.bg_color = Color("2a1608"); fu.set_corner_radius_all(4); fu.set_border_width_all(2); fu.border_color = Color("8a5a32")
	var ch := StyleBoxFlat.new(); ch.bg_color = UiTheme.YELLOW; ch.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", fu); pb.add_theme_stylebox_override("fill", ch)
	if M and ate > de: pb.ready.connect(func(): pb.create_tween().tween_property(pb, "value", ate, 0.9).set_delay(0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD))
	return pb

## Subiu de lugar: cartão com o móvel novo, o status e a anotação do Osvaldo.
static func comemora(M) -> void:
	var n := nivel()
	visto = n; grava()
	if M.map_id == "bar" and M.map_data.has("node"): Maps.poe_lugar(M.map_data["node"])
	Sfx.play("meme_tada", -4)
	var N: Array = NIVEIS[n]
	var corpo := [barra(300, 0.0, 1.0, M), FlowUi.tit("SEU LUGAR NO BAR", 14, Color("8ee07f")), FlowUi.tit(String(N[2]), 19, UiTheme.CREAM, 5),
		FlowUi.txt("Caderneta do Osvaldo:\n\"%s\"" % N[3], 16, UiTheme.CREAM, 310)]
	await FlowUi._cartao(M, "%s DE BOTECO" % tempo(float(N[0]) * 60.0).to_upper(), UiTheme.CREAM, String(N[1]), FlowUi.img(arte(n), 128), corpo, proximo())

## Olhar o próprio lugar no bar.
static func olha(M) -> void:
	var n := nivel(); var N: Array = NIVEIS[n]
	if M.auto: print("  MEU LUGAR: ", N[1]); return
	Sfx.play("cadeira", -4)
	var corpo := [FlowUi.tit(String(N[2]), 19, UiTheme.CREAM, 5), barra(300, 0.0, fracao(), M), FlowUi.txt(proximo(), 15, Color("8ee07f"), 310),
		FlowUi.txt(VISTORIA[Variado.sorteia("lugar", VISTORIA.size())], 16, UiTheme.CREAM, 310)]
	await FlowUi._cartao(M, "MEU LUGAR • %s DE BOTECO" % tempo().to_upper(), UiTheme.CREAM, String(N[1]), FlowUi.img(arte(n), 128), corpo, "")

## Ficha: faixa com o lugar, o status e a barra.
static func faixa_ficha() -> Control:
	var pc := PanelContainer.new(); pc.add_theme_stylebox_override("panel", UiTheme.tex("panel_gold", 8, 8, 6, 8, 6))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); pc.add_child(h)
	h.add_child(FlowUi.img(arte(nivel()), 64))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); h.add_child(v)
	for x in [FlowUi.tit("MEU LUGAR NO BAR • %s" % tempo(), 13, UiTheme.CREAM), FlowUi.tit(status(), 17, UiTheme.YELLOW)]:
		x.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; x.custom_minimum_size = Vector2(262, 0); v.add_child(x)
	v.add_child(barra(262, fracao(), fracao()))
	var p := FlowUi.txt(proximo(), 13, UiTheme.CREAM, 262); p.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(p)
	return pc

## Relógio: conta só com a pessoa jogando e chama o cartão quando ninguém está falando.
class Relogio extends Node:
	var M
	var parado := 0.0
	var _ms := 0
	var _g := 0.0
	var _sessao := 0.0
	var _avisou := false
	var _livre := 0.0
	var _voltou := false
	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		_ms = Time.get_ticks_msec()
	func _input(_e: InputEvent) -> void: parado = 0.0
	func _notification(q: int) -> void:
		if q in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST] and is_inside_tree() and not M.auto and not M.demo and Lugar._lido: Lugar.grava()
	func _process(_d: float) -> void:
		var agora := Time.get_ticks_msec()
		var dt := minf((agora - _ms) / 1000.0, 1.0); _ms = agora   # tempo real: nem câmera lenta nem aba escondida contam
		if M.auto or M.demo: return
		passo(dt)
	func passo(dt: float) -> void:
		Lugar.carrega()
		if M.touch and M.touch.stick != Vector2.ZERO: parado = 0.0   # dedo parado no direcional também é jogar
		parado += dt
		if M.state != "title" and parado < Lugar.PARADO:
			Lugar.seg += dt; _sessao += dt; _g += dt
			if _g > 20.0: _g = 0.0; Lugar.grava()
		_livre = _livre + dt if M.state == "play" and not M._mostrando_nivel and M._niveis.is_empty() and GS.step != "a1_cueca" else 0.0
		if _livre < 1.2: return
		if Lugar.nivel() > Lugar.visto: _mostra(); return
		if not _voltou:
			_voltou = true
			if Lugar.voltou and Lugar.visto > 0: GS.toast.emit(Lugar.VOLTOU[randi() % Lugar.VOLTOU.size()], "rep")
		if not _avisou and _sessao > 7200.0:
			_avisou = true; GS.toast.emit("Duas horas direto! O Osvaldo mandou você ir em casa jantar. O lugar fica guardado.", "rep")
	func _mostra() -> void:
		_livre = 0.0
		M.state = "busy"; M.touch.release_all()
		var s: int = M.sessao
		await Lugar.comemora(M)
		if s == M.sessao and M.state == "busy": M.state = "play"; M.refresh_objective()
