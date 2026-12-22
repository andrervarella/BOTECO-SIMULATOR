extends CharacterBody2D
## Personagem (jogador ou NPC). Folha: 4 linhas (sul, leste, norte, oeste) x 5 colunas (parado + 4 passos).

const DIRS := ["s", "e", "n", "w"]
## Altura relativa (fichas: Adilson 1,83 m; Tonhão 1,64 m...). Escala aplicada ao sprite 64 px.
const SCALE := {
	"adilson": 1.0, "tonhao": 0.86, "osvaldo": 0.92, "nelsinho": 0.94, "firmino": 0.88,
	"gumercindo": 0.87, "genivaldo": 1.06, "beto": 0.97, "bira": 0.93, "naldo": 0.95, "fiado": 1.0, "zemaria": 0.9, "expedito": 0.95,
}

## Tamanho geral dos personagens no mapa (pedido do André: 20% maiores, o resto igual).
const TAM := 1.2

var pid := ""
var sprite: AnimatedSprite2D
var shadow: Sprite2D
var facing := "s"
var speed := 70.0
var is_player := false
var extra := Node2D.new()   # coisas carregadas (engradado etc.)
var bob_t := randf() * 1.6   # cada um começa num ponto do ciclo: ninguém respira junto
var bob_per := randf_range(1.4, 1.9)
var idle_bob := true

func setup(p: String) -> void:
	pid = p
	collision_layer = 1 if not is_player else 2
	collision_mask = 1
	var col := CollisionShape2D.new()
	var sh := CapsuleShape2D.new()
	sh.radius = 7.0 if p != "fiado" else 6.0
	sh.height = 18.0
	col.shape = sh
	col.rotation = PI / 2
	add_child(col)
	shadow = Sprite2D.new()
	shadow.texture = _shadow_tex()
	shadow.modulate = Color(0, 0, 0, 0.28)
	shadow.scale = Vector2(TAM, TAM)
	add_child(shadow)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = _frames(p)
	sprite.centered = true
	var sc: float = SCALE.get(p, 1.0) * TAM
	sprite.scale = Vector2(sc, sc)
	var cell := 48.0 if p == "fiado" else 64.0
	sprite.offset = Vector2(0, -cell / 2.0 + 2)
	_um_quadro = sprite.sprite_frames.get_frame_count("walk_s") <= 1
	add_child(sprite)
	add_child(extra)
	extra.position = Vector2(0, -62 * sc)
	play_idle()

static var _frame_cache := {}

static func skin(p: String) -> String:
	return "osvaldo_sem_bigode" if p == "osvaldo" and bool(GS.f("bigode_raspado", false)) else p

static func _frames(p: String) -> SpriteFrames:
	p = skin(p)
	if _frame_cache.has(p):
		return _frame_cache[p]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var path := "res://assets/chars/%s.png" % p
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	var cell := 48 if p == "fiado" else 64
	for i in DIRS.size():
		var d: String = DIRS[i]
		sf.add_animation("idle_" + d)
		sf.add_animation("walk_" + d)
		sf.set_animation_speed("walk_" + d, 8.0)
		sf.set_animation_speed("idle_" + d, 1.0)
		if tex == null:
			continue
		var cols := int(tex.get_width() / cell)
		var at := AtlasTexture.new(); at.atlas = tex; at.region = Rect2(0, i * cell, cell, cell)
		sf.add_frame("idle_" + d, at)
		for k in range(1, cols):
			var a2 := AtlasTexture.new(); a2.atlas = tex; a2.region = Rect2(k * cell, i * cell, cell, cell)
			sf.add_frame("walk_" + d, a2)
		if cols <= 1:
			sf.add_frame("walk_" + d, at)
	# animação de dança própria (ex.: Rubão do Passinho): assets/chars/<pid>_danca.png, uma linha de quadros 64x64
	var dp := "res://assets/chars/%s_danca.png" % p
	if ResourceLoader.exists(dp):
		var dt: Texture2D = load(dp)
		sf.add_animation("danca"); sf.set_animation_speed("danca", 7.0); sf.set_animation_loop("danca", true)
		for k in int(dt.get_width() / cell):
			var a3 := AtlasTexture.new(); a3.atlas = dt; a3.region = Rect2(k * cell, 0, cell, cell)
			sf.add_frame("danca", a3)
	_frame_cache[p] = sf
	return sf

static var _sh: ImageTexture
static func _shadow_tex() -> ImageTexture:
	if _sh:
		return _sh
	var img := Image.create(24, 8, false, Image.FORMAT_RGBA8)
	for y in 8:
		for x in 24:
			var dx := (x - 11.5) / 12.0
			var dy := (y - 3.5) / 4.0
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, Color.WHITE)
	_sh = ImageTexture.create_from_image(img)
	return _sh

func face(d: String) -> void:
	facing = d
	play_idle()

func face_to(pos: Vector2) -> void:
	var v := pos - global_position
	facing = _dir_of(v)
	play_idle()

static func _dir_of(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "e" if v.x > 0 else "w"
	return "s" if v.y > 0 else "n"

func play_idle() -> void:
	if sprite:
		sprite.play("idle_" + facing)

## Montado na bike: sentado no banco, de lado (a bike só tem vista lateral), pedalando.
var _um_quadro := false
var _ginga := 0.0
var _andando := false
var riding := false
var _pedal_t := 0.0

func move_dir(v: Vector2, spd: float) -> void:
	velocity = v * spd
	if riding:
		if absf(v.x) > 0.05:
			facing = "e" if v.x > 0 else "w"
		elif facing != "e" and facing != "w":
			facing = "e"
		if sprite.animation != "idle_" + facing:
			sprite.play("idle_" + facing)
		var b := get_node_or_null("bike") as Sprite2D
		if v.length() > 0.05:
			_pedal_t += get_physics_process_delta_time() * spd * 0.12
		if b and b.has_meta("pedal"):
			# quadro da pedalada: linha 0 indo pra direita, linha 1 pra esquerda; parado fica no quadro 0
			b.frame = (8 if facing == "w" else 0) + (int(_pedal_t * 1.6) % 8 if v.length() > 0.05 else 0)
		elif b:
			b.flip_h = facing == "w"
		move_and_slide()
		return
	if v.length() > 0.05:
		facing = _dir_of(v)
		var anim := "walk_" + facing
		if sprite.animation != anim or not sprite.is_playing():
			sprite.play(anim)
		sprite.speed_scale = clampf(spd / 70.0, 0.7, 2.2)
	else:
		if not sprite.animation.begins_with("idle"):
			play_idle()
	move_and_slide()

func _process(delta: float) -> void:
	# respiração sutil para não ficar estático
	if sprite and riding:
		sprite.position.y = -9.0 + (-1.0 if fmod(_pedal_t, 2.0) < 1.0 else 0.0)
	elif sprite and idle_bob and sprite.animation.begins_with("idle"):
		bob_t += delta
		sprite.position.y = -1.0 if fmod(bob_t, bob_per) < bob_per * 0.5 else 0.0   # pixel inteiro, sem tremer
	elif sprite:
		sprite.position.y = 0
	# quem só tem um desenho por direção ginga e dá passinhos, pra não parecer que desliza
	if sprite and _um_quadro and not riding:
		var mexe: bool = _andando or velocity.length() > 4.0
		if mexe:
			_ginga += delta * 11.0
			sprite.rotation = sin(_ginga) * 0.075
			sprite.position.y = -absf(sin(_ginga)) * 2.2
		elif sprite.rotation != 0.0:
			sprite.rotation = 0.0
	z_index = 0

## Caminha até um ponto (para cenas). Use com await.
func walk_to(target: Vector2, spd := 70.0) -> void:
	var guard := 0
	var passeio := has_meta("passeando")
	while global_position.distance_to(target) > 3.0 and guard < 600:
		if passeio and (not has_meta("passeando") or has_meta("cena") or get_tree().current_scene.state != "play"):
			_andando = false; play_idle(); return
		var v := (target - global_position).normalized()
		facing = _dir_of(v)
		if sprite.animation != "walk_" + facing or not sprite.is_playing():
			sprite.play("walk_" + facing)
		_andando = true
		global_position += v * spd * get_physics_process_delta_time()
		guard += 1
		await get_tree().physics_frame
	global_position = target
	_andando = false
	play_idle()
