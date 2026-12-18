extends Node
## Estado compartilhado do mundo: protagonistas, flags, fiado, horário, conquistas, save.

signal changed
signal xp_gained(pid: String, amount: int, reason: String)
signal level_up(pid: String, level: int, perk: String)
signal money_changed(pid: String, delta: float)
signal toast(text: String, kind: String)

const SAVE_PATH := "user://boteco_save.json"

## Curva de XP (hipótese de protótipo, ver docs de balanceamento): XP acumulado para cada nível.
const LEVELS := [0, 100, 250, 450, 700, 1000, 1400]

const NAMES := {
	"adilson": "Adilson", "tonhao": "Tonhão", "osvaldo": "Seu Osvaldo", "nelsinho": "Nelsinho Caô",
	"firmino": "Seu Firmino", "gumercindo": "Gumercindo", "genivaldo": "Genivaldo 51", "beto": "Beto do Rolo",
	"bira": "Bira FM", "naldo": "Naldo Serenata", "fiado": "Fiado", "narrador": "",
}

## Atributo que sobe a cada nível e o que muda no jogo.
const PERKS := {
	"adilson": ["labia", "Lábia +1: o DUVIDO! convence mais"],
	"tonhao": ["gambiarra", "Gambiarra +1: faixa de acerto do conserto maior"],
	"osvaldo": ["paciencia", "Paciência +1: fregueses esperam mais"],
}

const ATTR_NAMES := {
	"labia": "Lábia", "malandragem": "Malandragem", "paquera": "Paquera", "gambiarra": "Gambiarra",
	"marra": "Marra", "negociacao": "Negociação", "resenha": "Resenha", "paciencia": "Paciência",
}

var current := "adilson"
var chars := {}
var flags := {}
var step := "a1_intro"
var minutes := 14 * 60   # 14:00
var fiado := {}
var achievements: Array = []
var log_choices: Array = []

func _ready() -> void:
	new_game()

func new_game() -> void:
	current = "adilson"
	step = "a1_intro"
	minutes = 14 * 60
	flags = {}
	achievements = []
	log_choices = []
	chars = {
		"adilson": {"xp": 0, "level": 1, "money": 12.5, "rep": 0, "inv": ["Chave do Del Rey", "Mala"],
			"attrs": {"labia": 2, "malandragem": 1, "paquera": 1}},
		"tonhao": {"xp": 0, "level": 1, "money": 30.0, "rep": 0, "inv": ["Macacão sujo"],
			"attrs": {"gambiarra": 3, "labia": 2, "marra": 2}},
		"osvaldo": {"xp": 0, "level": 1, "money": 150.0, "rep": 10, "inv": ["Caderneta de fiado", "Toalha"],
			"attrs": {"negociacao": 3, "resenha": 2, "paciencia": 2}},
	}
	fiado = {"Tonhão": 85.0, "Genivaldo 51": 147.5, "Nelsinho Caô": 62.0, "Adilson": 0.0}
	changed.emit()

func c(pid: String = "") -> Dictionary:
	return chars[pid if pid != "" else current]

func attr(pid: String, a: String) -> int:
	return int(chars[pid]["attrs"].get(a, 0))

func level_for(xp: int) -> int:
	var lv := 1
	for i in range(LEVELS.size()):
		if xp >= LEVELS[i]:
			lv = i + 1
	return lv

func xp_progress(pid: String) -> Array:
	var ch: Dictionary = chars[pid]
	var lv: int = ch["level"]
	var lo: int = LEVELS[min(lv - 1, LEVELS.size() - 1)]
	var hi: int = LEVELS[min(lv, LEVELS.size() - 1)]
	if hi == lo:
		hi = lo + 1
	return [ch["xp"] - lo, hi - lo]

func add_xp(amount: int, reason: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	var ch: Dictionary = chars[pid]
	ch["xp"] += amount
	xp_gained.emit(pid, amount, reason)
	toast.emit("+%d XP  %s" % [amount, reason], "xp")
	var nl := level_for(ch["xp"])
	while ch["level"] < nl:
		ch["level"] += 1
		var perk: Array = PERKS[pid]
		ch["attrs"][perk[0]] = int(ch["attrs"].get(perk[0], 0)) + 1
		level_up.emit(pid, ch["level"], perk[1])
		toast.emit("%s subiu para o nível %d! %s" % [NAMES[pid], ch["level"], perk[1]], "level")
	changed.emit()

func add_money(delta: float, pid: String = "", reason: String = "") -> void:
	if pid == "":
		pid = current
	chars[pid]["money"] = snappedf(chars[pid]["money"] + delta, 0.01)
	money_changed.emit(pid, delta)
	if reason != "":
		toast.emit(("%s %s" % [brl(delta, true), reason]).strip_edges(), "money" if delta >= 0 else "loss")
	changed.emit()

func add_rep(delta: int, pid: String = "", reason: String = "") -> void:
	if pid == "":
		pid = current
	chars[pid]["rep"] = clampi(chars[pid]["rep"] + delta, -100, 100)
	if reason != "":
		toast.emit("Reputação %s%d  %s" % ["+" if delta >= 0 else "", delta, reason], "rep" if delta >= 0 else "loss")
	changed.emit()

func give(item: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	if not chars[pid]["inv"].has(item):
		chars[pid]["inv"].append(item)
		toast.emit("Item: %s" % item, "item")
		changed.emit()

func take(item: String, pid: String = "") -> void:
	if pid == "":
		pid = current
	chars[pid]["inv"].erase(item)
	changed.emit()

func has(item: String, pid: String = "") -> bool:
	if pid == "":
		pid = current
	return chars[pid]["inv"].has(item)

func achieve(name: String) -> void:
	if not achievements.has(name):
		achievements.append(name)
		toast.emit("Conquista: %s" % name, "achv")
		changed.emit()

func record(text: String) -> void:
	log_choices.append({"who": NAMES[current], "text": text})

func f(key: String, def = false):
	return flags.get(key, def)

func setf(key: String, val = true) -> void:
	flags[key] = val
	changed.emit()

func advance_time(mins: int) -> void:
	minutes += mins
	changed.emit()

func clock() -> String:
	return "%02d:%02d" % [int(minutes / 60) % 24, minutes % 60]

static func brl(v: float, signed := false) -> String:
	var neg := v < 0
	var a := absf(v)
	var s := ("%.2f" % a).replace(".", ",")
	return ("-" if neg else ("+" if signed else "")) + "R$ " + s

# ---------- Save ----------
func save_game() -> void:
	var data := {"current": current, "chars": chars, "flags": flags, "step": step, "minutes": minutes,
		"fiado": fiado, "achievements": achievements, "log": log_choices, "v": 1}
	var fh := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if fh:
		fh.store_string(JSON.stringify(data))

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func load_game() -> bool:
	if not has_save():
		return false
	var fh := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(fh.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return false
	current = data["current"]; chars = data["chars"]; flags = data["flags"]; step = data["step"]
	minutes = int(data["minutes"]); fiado = data["fiado"]; achievements = data["achievements"]
	log_choices = data.get("log", [])
	for pid in chars:
		chars[pid]["level"] = int(chars[pid]["level"]); chars[pid]["xp"] = int(chars[pid]["xp"])
		chars[pid]["rep"] = int(chars[pid]["rep"])
	changed.emit()
	return true

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
