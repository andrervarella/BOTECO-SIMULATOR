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
	["bar", "Brega do balcão"], ["rua", "Rua do bairro"], ["oficina", "Oficina Deus Dará"],
	["praca", "Praça do coreto"], ["noite", "Noite no bar"], ["sofrencia", "Sofrência de corno"],
	["flashback", "Flashback anos 80"], ["flashback2", "Flashback: disco europeia 80"],
	["flashback3", "Flashback: dance anos 90"], ["flashback4", "Flashback: ítalo disco 80"], ["vaneirao", "Vaneirão do Gumercindo"], ["modao", "Modão romântico: Copo Americano"],
	["forro", "Forró malicioso"], ["brega", "Brega da madrugada"], ["truco", "Mesa de truco"],
]
var radio_pick := ""
var _wanted := ""

## Falas disponíveis por personagem (arquivos em assets/audio/vox/<pid>/<chave>.ogg).
const VOX := {
	"adilson": ["rico", "carro", "agoravai", "aideus", "truco", "seis", "denovo", "pendura", "ganhei"],
	"tonhao": ["pronto", "pordentro", "chave", "semana", "gelada", "montar", "junta"],
	"osvaldo": ["paga", "fiado", "folha", "balcao", "vassoura", "caderneta", "prefeito"],
	"nelsinho": ["qualfoi", "duvido", "cao", "sacanagem", "rolo", "cochicho"],
	"firmino": ["provoca", "truco", "seis", "cao", "aprende", "senta", "pagou"],
	"gumercindo": ["bah", "barbaridade", "discussao", "louco", "tche", "empresta"],
	"genivaldo": ["reflexivo", "maisuma", "meama", "sentimental", "teamo"],
	"bira": ["noar", "casal", "pausa", "urgente", "boletim"],
	"naldo": ["escondido", "coracao", "disco", "arranhado", "ex"],
	"beto": ["proposta", "doido", "caminhonete", "qualquer", "picareta"],
	"cotinha": ["psiu", "maior", "credo", "naofalei"],
	"severino": ["cade"],
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_a = _mk(-10.0); music_b = _mk(-80.0); ambience = _mk(-16.0); voice = _mk(-2.0)
	for i in 6:
		sfx_pool.append(_mk(-4.0))

func _mk(db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = db
	add_child(p)
	return p

func _load(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	_cache[path] = s
	return s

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
	var s := _load("res://assets/audio/music/%s.wav" % name)
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	var old := music_a
	music_a = music_b; music_b = old
	music_a.stream = s
	music_a.volume_db = -40.0
	if music_on:
		music_a.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(music_a, "volume_db", -10.0, 1.2)
	tw.tween_property(music_b, "volume_db", -60.0, 1.2)
	tw.chain().tween_callback(music_b.stop)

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
		ambience.volume_db = -16.0
	else:
		music_a.stop(); music_b.stop()
		ambience.volume_db = -80.0

## Nada de risada gravada: efeito de meme (trombone triste, apito, boing, bonk, ta-da...).
const MEME := {
	"risada": ["meme_boing", "meme_tada", "meme_bonk", "meme_boom"],
	"fracasso": ["meme_trombone", "meme_apito", "meme_scratch", "meme_grilo"],
}

func play(name: String, db := 0.0) -> void:
	if MEME.has(name):
		var op: Array = MEME[name]
		name = op[randi() % op.size()]
	var s := _load("res://assets/audio/sfx/%s.ogg" % name)
	if s == null:
		return
	for p in sfx_pool:
		if not p.playing:
			p.stream = s; p.volume_db = -4.0 + db; p.play(); return
	sfx_pool[0].stream = s; sfx_pool[0].play()

## Toca uma fala curta. key vazia = aleatória do personagem.
func say(pid: String, key := "") -> void:
	if not voices_on or not VOX.has(pid):
		return
	if key == "":
		key = VOX[pid][randi() % VOX[pid].size()]
	var s := _load("res://assets/audio/vox/%s/%s.ogg" % [pid, key])
	if s == null:
		return
	voice.stream = s
	voice.play()
	# abaixa a música enquanto fala
	var tw := create_tween()
	tw.tween_property(music_a, "volume_db", -20.0, 0.15)
	tw.tween_interval(maxf(0.3, s.get_length() - 0.2))
	tw.tween_property(music_a, "volume_db", -10.0, 0.4)
