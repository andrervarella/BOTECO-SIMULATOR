extends Node
## Música (com troca suave), efeitos e falas curtas dos personagens.

var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var ambience: AudioStreamPlayer
var voice: AudioStreamPlayer
var sfx_pool: Array = []
var current_music := ""
var music_on := true
var voices_on := true
var _cache := {}
## Rádio do Boteco: o jogador escolhe a música no menu. "" = automático (cada lugar tem a sua).
const RADIO := [
	["", "Automático (cada lugar a sua)"],
	["rubao80", "Rubão do Passinho: Italo Disco 80"], ["rubao90", "Rubão do Passinho: Eurodance 90"], ["rubao2000", "Rubão do Passinho: Freestyle 88"],
	["bar", "Brega do balcão"], ["rua", "Rua do bairro"], ["oficina", "Oficina Deus Dará"],
	["praca", "Praça do coreto"], ["noite", "Noite no bar"], ["sofrencia", "Sofrência de corno"],
	["flashback", "Flashback anos 80"], ["flashback2", "Flashback: disco europeia 80"],
	["flashback3", "Flashback: dance anos 90"], ["flashback4", "Flashback: ítalo disco 80"], ["vaneirao", "Vaneirão do Gumercindo"], ["modao", "Modão romântico: Copo Americano"], ["pagode", "Pagode: Feijoada no Fiado"], ["malandro", "Samba malandro: Olha o Malandro"],
	["brega2", "Brega romântico (instrumental)"], ["rancheira", "Sertanejo de rancheira (instrumental)"],
	["dupla_pendura", "Dupla caipira: Pendura Aí, Seu Osvaldo"], ["dupla_pendura2", "Dupla caipira: Pendura Aí (versão 2)"], ["forro_sanfona", "Forró de sanfona (instrumental)"], ["viola_pagode", "Pagode de viola (instrumental)"],
	["forro", "Forró malicioso"], ["brega", "Brega da madrugada"], ["truco", "Mesa de truco"],
]
var radio_pick := ""
## Música de cada personagem: ao conversar, toca o som da terra dele (o rádio escolhido manda mais).
const THEMES := {"padre": "igreja", "zuleide": "benzedeira", "lourival": "varzea", "uelinton": "motoboy", "gumercindo": "vaneirao", "nelsinho": "malandro", "tonhao": "forro", "cicero": "forro", "dirceu": "forro", "pastel": "forro",
	"firmino": "modao", "beto": "rancheira", "naldo": "brega", "genivaldo": "sofrencia", "cotinha": "pagode", "bira": "flashback", "zemaria": "pagode", "primas": "brega2", "obra": "sofrencia"}
var _theme_prev := ""
var _wanted := ""
var _xf: Tween
var _duck: Tween

## Falas disponíveis por personagem (arquivos em assets/audio/vox/<pid>/<chave>.ogg).
const VOX := {
	"adilson": ["rico", "carro", "agoravai", "aideus", "truco", "seis", "denovo", "pendura", "ganhei", "lascado", "x01", "x02", "v19_01", "v19_02", "v19_03", "v19_04", "v19_05", "v19_06", "v19_07", "v19_08", "v19_09", "v19_10", "v19_11", "v19_12", "v19_13", "v19_14", "v19_15", "v19_16", "v19_17", "v19_18", "v19_19", "v19_20", "v19_21", "v19_22", "v19_23", "v19_24", "v19_25", "f_agoravai"],
	"tonhao": ["pronto", "pordentro", "chave", "semana", "gelada", "montar", "junta", "pede", "x21", "x22", "x23", "v19_01", "v19_02", "v19_03", "v19_04", "v19_05", "v19_06", "v19_07", "v19_08", "v19_09", "v19_10", "v19_11", "v19_12", "v19_13", "v19_14", "v19_15", "v19_16", "v19_17", "v19_18", "v19_19", "v19_20", "v19_21", "v19_22", "v19_23", "v19_24", "v19_25", "v19_26", "v19_27", "v19_28", "v19_29", "v19_30", "v19_31", "v19_32", "v19_33", "v19_34"],
	"osvaldo": ["paga", "fiado", "folha", "balcao", "vassoura", "caderneta", "prefeito", "x07", "x08", "x09", "x10", "x11", "x12", "x13", "x14", "x15", "v19_01", "v19_02", "v19_03", "v19_04", "v19_05", "v19_06", "v19_07", "v19_08", "v19_09", "v19_10", "v19_11", "v19_12", "v19_13", "v19_14", "v19_15", "v19_16", "v19_17", "v19_18", "v19_19", "v19_20", "v19_21", "v19_22", "v19_23", "v19_24", "v19_25", "v19_26", "v19_27", "v19_28", "v19_29", "v19_30"],
	"ovo": ["olha", "caipira", "cobra"],
	"nelsinho": ["qualfoi", "duvido", "cao", "sacanagem", "rolo", "cochicho", "pede", "clube", "magrela", "tonhao", "x04", "x05", "x06", "f_cao", "f_duvido", "f_sacanagem", "mega"],
	"firmino": ["provoca", "truco", "seis", "cao", "aprende", "senta", "pagou", "pede", "adilson", "tonhao", "osvaldo", "x16", "x17", "x18", "x19", "f_aprende", "f_provoca", "lc_ok", "lc_no"],
	"gumercindo": ["bah", "barbaridade", "discussao", "louco", "tche", "empresta", "pede", "x30", "f_bah", "f_barbaridade", "f_discussao", "lc_ok", "lc_no"],
	"genivaldo": ["reflexivo", "maisuma", "sentimental", "pede", "dezconto", "x25", "x26", "x27", "f_reflexivo", "lc_ok", "lc_no"],
	"bira": ["noar", "casal", "pausa", "urgente", "boletim", "x29", "f_casal", "f_alo"],
	"naldo": ["escondido", "coracao", "disco", "arranhado", "ex", "pede", "lc_ok", "lc_no"],
	"beto": ["proposta", "doido", "caminhonete", "qualquer", "picareta", "aviso", "medindo", "fica", "capinhas", "x24", "f_caminhonete", "f_doido", "f_proposta", "lc_ok", "lc_no"],
	"cotinha": ["psiu", "maior", "credo", "naofalei", "x03"],
	"cicero": ["cade"], "dirceu": ["n01"], "tico": ["n01"],
	"jurandir": ["oi0", "oi1", "oi2", "menu", "trato"],
	"prefeito": ["p0", "p1", "p2", "p3", "p4", "menu"],
	"padre": ["oi0", "oi1", "oi2", "menu", "confessa", "tchau"],
	"zuleide": ["oi0", "oi1", "menu", "p0", "p1", "p2", "p3", "p4", "p5", "conchas", "tchau"],
	"lourival": ["convite", "joelho", "boa", "menu", "tatica", "prelecao", "pos0", "pos1"],
	"uelinton": ["oi0", "oi1", "menu", "tchau"],
	"dico": ["oi_adilson", "oi_tonhao", "oi_osvaldo", "s0", "s1", "s2", "s3", "menu", "fiscal", "estoque", "velorio", "praca"],
	"paredao": ["fechada", "barrado", "oi_adilson", "oi_tonhao", "oi_osvaldo", "porta", "passa", "cochila", "socio", "chamou", "janela", "calcada"],
	"neide": ["oi0", "oi1", "oi2", "menu", "anotado", "fiado"],
	"katia": ["oi0", "oi1", "patrao", "engracado", "namorado"],
	"vardeci": ["oi_adilson", "oi_tonhao", "oi_osvaldo", "desc0", "desc1", "desc2", "desc3", "desc4", "desc5", "desc6", "desc7", "mat0", "mat1", "mat2", "mat3", "mat4", "pok0", "pok1", "pfa0", "pfa1", "entrega", "pronta", "almoco", "rede", "intencao", "supervisiono", "loja", "comissao", "tj_perf0", "tj_perf1", "tj_perf2", "tj_ok0", "tj_ok1", "tj_ok2", "tj_caiu0", "tj_caiu1", "tj_caiu2"],
	"expedito": ["oi_adilson", "oi_tonhao", "oi_osvaldo", "bordao1", "bordao2", "bordao3", "menu", "manda", "atencao", "paga1", "paga2", "desmente", "pauta", "fusca", "parado", "plantao"],
	"zemaria": ["bicicleta_s", "bicicleta_p", "carona_s", "carona_p", "coxa_s", "coxa_p", "chiclete_s", "chiclete_p", "mangueira_s", "mangueira_p", "sentar_s", "sentar_p", "come_s", "come_p", "gargalo_s", "gargalo_p", "laje_s", "laje_p", "traseira_s", "traseira_p", "rosca_s", "rosca_p", "bisnaga_s", "bisnaga_p", "espeto_s", "espeto_p", "sosia_s", "sosia_p", "bananeira_s", "bananeira_p", "caderneta_s", "caderneta_p", "fusca_s", "fusca_p", "cafe_s", "cafe_p", "passarinho_s", "passarinho_p", "mandioca_s", "mandioca_p", "saideira_s", "saideira_p", "r_empate", "r_sacar", "r_quebrar", "r_caiu", "zoa"],
}

## Volume por canal (0..1), salvo em user://opcoes.cfg.
## Sem buses criados em tempo de execução: no navegador do celular (modo "samples" do Godot web)
## bus novo não é registrado e o som some. Aqui o volume é somado direto em cada player.
const CANAIS := {"Master": "Volume geral", "Musica": "Música e ambiente", "Efeitos": "Efeitos sonoros", "Vozes": "Vozes"}
var volumes := {"Master": 1.0, "Musica": 0.8, "Efeitos": 1.0, "Vozes": 1.0}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_extra_ok = not (OS.has_feature("web") and not ResourceLoader.exists("res://assets/audio/music/pagode.ogg"))
	music_a = _mk(-10.0); music_b = _mk(-80.0); ambience = _mk(-11.0); voice = _mk(-2.0)
	for i in 6:
		sfx_pool.append(_mk(-4.0))
	var cf := ConfigFile.new()
	if cf.load("user://opcoes.cfg") == OK:
		for k in volumes: volumes[k] = clampf(float(cf.get_value("volume", k, volumes[k])), 0.0, 1.0)
	_apply_volumes()

## Ganho em dB de um canal (já com o volume geral).
func g(canal: String) -> float:
	var v: float = float(volumes.get(canal, 1.0)) * float(volumes["Master"])
	return linear_to_db(maxf(v, 0.0001)) if v > 0.001 else -80.0

func _apply_volumes() -> void:
	if music_a and music_a.playing: music_a.volume_db = -10.0 + g("Musica")
	if ambience: ambience.volume_db = (-11.0 if music_on else -80.0) + g("Musica")

func set_volume(canal: String, v: float, salvar := true) -> void:
	volumes[canal] = clampf(v, 0.0, 1.0)
	_apply_volumes()
	if salvar:
		var cf := ConfigFile.new()
		cf.load("user://opcoes.cfg")
		for k in volumes: cf.set_value("volume", k, volumes[k])
		cf.save("user://opcoes.cfg")

func _mk(db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = db
	add_child(p)
	return p

var _mus_rec: Array = []
func _load(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	if s != null or _extra_ok: _cache[path] = s   # som que ainda está baixando não fica marcado como "não existe"
	return s

## NAVEGADOR (23/12): o jogo abre primeiro e as vozes + músicas chegam logo depois, em segundo plano
## (tools/pacote_sons.gd monta o arquivo; a página baixa e entrega em /tmp/sons.pck).
const EXTRA := "/tmp/sons.pck"
var _extra_ok := true
var _extra_t := 0.0
func _process(d: float) -> void:
	if _extra_ok: set_process(false); return
	_extra_t += d
	if _extra_t < 0.5: return
	_extra_t = 0.0
	if not FileAccess.file_exists(EXTRA): return
	_extra_ok = true
	if ProjectSettings.load_resource_pack(EXTRA, false):
		print("SONS OK")
		var w := _wanted
		# a música pedida (lugar ou rádio) ainda não tinha chegado: toca agora
		var q: String = radio_pick if radio_pick != "" else w
		if w != "" and not _cache.has("res://assets/audio/music/%s.ogg" % q): current_music = "__"; music(w)

## Olhar de Dono: o bar cala a boca, a música some e volta.
func volume_musica_baixa(on: bool) -> void:
	if music_a == null: return
	if _xf and _xf.is_valid(): _xf.kill(); music_b.stop()
	_xf = create_tween().set_ignore_time_scale(true)
	_xf.tween_property(music_a, "volume_db", (-34.0 if on else -10.0) + g("Musica"), 0.25)

func set_radio(pick: String) -> void:
	radio_pick = pick
	var w := _wanted
	current_music = "__"
	music(w)

func music(name: String) -> void:
	_wanted = name
	if radio_pick != "" and name != "":
		name = radio_pick
	if name == current_music:
		return
	current_music = name
	var s := _load("res://assets/audio/music/%s.ogg" % name)   # OGG mono leve (antes WAV)
	if s == null:
		return
	# só a faixa atual e a anterior ficam na memória: no navegador cada música vira PCM inteiro (pesa no celular)
	var mp := "res://assets/audio/music/%s.ogg" % name
	_mus_rec.erase(mp); _mus_rec.append(mp)
	while _mus_rec.size() > 2:
		_cache.erase(_mus_rec.pop_front())
	if s is AudioStreamOggVorbis:
		s.loop = true
	# troca rápida de música: mata o fade anterior, senão ele continua abaixando a música nova
	if _xf and _xf.is_valid():
		_xf.kill()
	var old := music_a
	music_a = music_b; music_b = old
	music_a.stream = s
	music_a.volume_db = -40.0
	if music_on:
		music_a.play()
	var saindo := music_b
	_xf = create_tween().set_parallel(true)
	_xf.tween_property(music_a, "volume_db", -10.0 + g("Musica"), 1.2)
	_xf.tween_property(saindo, "volume_db", -60.0, 1.2)
	_xf.chain().tween_callback(func(): if saindo != music_a: saindo.stop())

func theme(pid: String) -> void:
	if radio_pick != "":
		return
	if pid == "":
		if _theme_prev != "":
			var p := _theme_prev
			_theme_prev = ""
			music(p)
		return
	var t: String = THEMES.get(pid, "")
	if t == "" or t == current_music:
		return
	if _theme_prev == "":
		_theme_prev = _wanted
	music(t)

func amb(name: String) -> void:
	var s := _load("res://assets/audio/sfx/%s.ogg" % name) if name != "" else null
	if s == null:
		ambience.stop(); return
	if s is AudioStreamOggVorbis:
		s.loop = true
	if ambience.stream != s:
		ambience.stream = s
		ambience.play()

func set_music_on(v: bool) -> void:
	music_on = v
	if v:
		if music_a.stream: music_a.play()
		ambience.volume_db = -16.0 + g("Musica")
	else:
		music_a.stop(); music_b.stop()
		ambience.volume_db = -80.0

## Nada de risada gravada: efeito de meme (trombone triste, apito, boing, bonk, ta-da...).
const MEME := {
	"risada": ["meme_boing", "meme_tada", "meme_bonk", "meme_boom"],
	"fracasso": ["meme_trombone", "meme_apito", "meme_scratch", "meme_grilo"],
}

## Onomatopeia pastelão: alguns efeitos soltam uma palavra na tela (ver main.gd _onomato).
signal onomato(texto: String)
const ONOMATO := {
	"soco_mesa": "TUM!", "tombo": "PLOFT!", "cadeira": "CATAPLOFT!", "meme_bonk": "BONK!",
	"meme_boing": "BOING!", "latido": "AU AU!", "meme_boom": "KABUM!",
}

## Vibração do celular por tipo de som (ms). Impacto curto e seco; vitória mais longa.
const VIBRA := {"meme_bonk": 40, "soco_mesa": 45, "tacada": 20, "cacapa": 25, "garrafa": 12, "cadeira": 50, "tombo": 70, "chute_gol": 30,
	"moedas": 15, "combo": 25, "fracasso": 90, "levelup": 60, "vitoria": 80, "meme_boom": 70, "carta": 8, "derrama": 30, "desliza": 10, "xp": 10}

func play(name: String, db := 0.0) -> void:
	if MEME.has(name):
		var op: Array = MEME[name]
		name = op[randi() % op.size()]
	var s := _load("res://assets/audio/sfx/%s.ogg" % name)
	if s == null:
		return
	if ONOMATO.has(name): onomato.emit(ONOMATO[name])
	if VIBRA.has(name) and not DisplayServer.get_name() == "headless":   # tremidinha no celular: o toque "sente" o impacto
		Input.vibrate_handheld(int(VIBRA[name]))
	# o mesmo som duas vezes soa falso: tom sorteado a cada toque (±7%)
	var tom := randf_range(0.93, 1.07)
	for p in sfx_pool:
		if not p.playing:
			p.stream = s; p.volume_db = -4.0 + db + g("Efeitos"); p.pitch_scale = tom; p.play(); return
	sfx_pool[0].stream = s; sfx_pool[0].pitch_scale = tom; sfx_pool[0].play()

## Risada curta de plateia logo depois que a fala atual termina (piada do Zé Maria).
func plateia_depois(extra := 0.15) -> void:
	var t := extra
	if voice and voice.playing and voice.stream:
		t += maxf(0.0, voice.stream.get_length() - voice.get_playback_position())
	get_tree().create_timer(t).timeout.connect(func(): play(["plateia1", "plateia2"][randi() % 2], -2))

## Toca uma fala curta. key vazia = aleatória do personagem.
## Manifesto das falas gravadas por texto (21/12): vox/falas.json = {pid: {texto exato do balão: chave}}.
var _falas := {}
func vox_do_texto(pid: String, text: String) -> String:
	if _falas.is_empty():
		var f := FileAccess.open("res://assets/audio/vox/falas.json", FileAccess.READ)
		_falas = {"_": true}
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary: _falas.merge(d)
	var m = _falas.get(pid)
	return String(m.get(text, "")) if m is Dictionary else ""

## Grito de rua (gente que passa): toca por cima, sem cortar a conversa nem abaixar a música.
func grito(pid: String, key: String, db := 0.0) -> void:
	if not voices_on: return
	var s := _load("res://assets/audio/vox/%s/%s.ogg" % [pid, key])
	if s == null: return
	for p in sfx_pool:
		if not p.playing: p.stream = s; p.volume_db = -4.0 + db + g("Vozes"); p.pitch_scale = 1.0; p.play(); return

## Corta a fala que está tocando (o texto na tela mudou pra outra versão).
func cala() -> void:
	if voice and voice.playing: voice.stop()

func say(pid: String, key := "") -> void:
	if not voices_on or (not VOX.has(pid) and key == ""):
		return
	if key == "":
		key = VOX[pid][randi() % VOX[pid].size()]
	var s := _load("res://assets/audio/vox/%s/%s.ogg" % [pid, key])
	if s == null:
		return
	voice.stream = s
	voice.volume_db = -2.0 + g("Vozes")
	voice.play()
	# abaixa a música enquanto fala
	if _duck and _duck.is_valid(): _duck.kill()
	if _xf and _xf.is_running(): return      # no meio de uma troca de música não abaixa
	var alvo := music_a
	_duck = create_tween()
	_duck.tween_property(alvo, "volume_db", -20.0 + g("Musica"), 0.15)
	_duck.tween_interval(maxf(0.3, s.get_length() - 0.2))
	_duck.tween_property(alvo, "volume_db", -10.0 + g("Musica"), 0.4)
