extends RefCounted
class_name Zap
## MANDAR PRO GRUPO (31/12/2026): cartão 1080x1350 com a manchete ou o Causo do Dia. Abre o compartilhar do celular;
## se o navegador não deixar, copia o convite; se nem isso, avisa pra tirar print.

static func link() -> String:
	return String(JavaScriptBridge.eval("(window.DEMO_LINK||location.href.split('?')[0])", true)) if OS.has_feature("web") else ""

## Desenha `cartao` numa folha e manda. `aviso` recebe a resposta.
static func manda(M, cartao: Control, texto: String, aviso: Label) -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(1080, 1350); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	M.add_child(vp); vp.add_child(cartao)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image(); vp.queue_free()
	if not OS.has_feature("web"):
		img.save_jpg("user://manchete.jpg", 0.88)
		if is_instance_valid(aviso): aviso.text = "Imagem salva: %s" % ProjectSettings.globalize_path("user://manchete.jpg")
		return
	JavaScriptBridge.eval("window.__zap_ok='';(async function(b,t){var link=window.DEMO_LINK||location.href.split('?')[0];try{var s=atob(b),u=new Uint8Array(s.length);for(var i=0;i<s.length;i++)u[i]=s.charCodeAt(i);var f=new File([u],'boteco-simulator.jpg',{type:'image/jpeg'});if(navigator.canShare&&navigator.canShare({files:[f],text:t+link})){await navigator.share({files:[f],text:t+link});window.__zap_ok='foi';return;}}catch(e){if(e&&e.name==='AbortError'){window.__zap_ok='foi';return;}}try{await navigator.share({text:t,url:link});window.__zap_ok='foi';return;}catch(e){if(e&&e.name==='AbortError'){window.__zap_ok='foi';return;}}try{await navigator.clipboard.writeText(t+link);window.__zap_ok='copiou';}catch(e){try{var a=document.createElement('textarea');a.value=t+link;document.body.appendChild(a);a.select();window.__zap_ok=document.execCommand('copy')?'copiou':'nao';a.remove();}catch(z){window.__zap_ok='nao';}}})('%s',%s)" % [Marshalls.raw_to_base64(img.save_jpg_to_buffer(0.86)), JSON.stringify(texto + " ")], true)
	for i in 60:
		await M.get_tree().create_timer(0.25).timeout
		var r := String(JavaScriptBridge.eval("window.__zap_ok", true))
		if r == "": continue
		if is_instance_valid(aviso): aviso.text = {"foi": "", "copiou": "Texto copiado! Cole no grupo e mande um print junto.", "nao": "Tire um print desta tela e mande no grupo."}.get(r, "")
		return

static func _t(p: Control, s: String, r: Rect2, fs: int, col: Color, titulo := true, meio := true) -> Label:
	var l := UiTheme.label(s, fs, col, 0); l.add_theme_color_override("font_color", col); l.add_theme_font_size_override("font_size", fs)
	if titulo and UiTheme.title_font(): l.add_theme_font_override("font", UiTheme.title_font())
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if meio else HORIZONTAL_ALIGNMENT_LEFT
	l.position = r.position; l.size = r.size; p.add_child(l); return l
static func _c(p: Control, r: Rect2, col: Color) -> void:
	var c := ColorRect.new(); c.color = col; c.position = r.position; c.size = r.size; p.add_child(c)
static func _i(p: Control, tx: Texture2D, r: Rect2, modo := TextureRect.STRETCH_KEEP_ASPECT_COVERED, mod := Color.WHITE) -> void:
	var cx := Control.new(); cx.clip_contents = true; cx.position = r.position; cx.size = r.size; p.add_child(cx)
	var t := TextureRect.new(); t.texture = tx; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = modo; t.size = r.size; t.modulate = mod
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; cx.add_child(t)

## A primeira página do LINGUARUDO, pra mandar no grupo.
static func jornal(manchete: String, sub: String, art: String, quem: String, dia: String) -> Control:
	var P := Control.new(); P.theme = UiTheme.make(); P.size = Vector2(1080, 1350); var TI := Color("2a2018")
	_c(P, Rect2(0, 0, 1080, 1350), Color("efe4c8")); _t(P, "O LINGUARUDO", Rect2(40, 34, 1000, 130), 104, Color("7a1e1e"))
	_c(P, Rect2(40, 172, 1000, 6), Color("6a5638")); _t(P, "EDIÇÃO DE %s  •  R$ 1,00. Fiado, só amanhã." % dia, Rect2(40, 182, 1000, 48), 30, Color("6a5638")); _c(P, Rect2(40, 234, 1000, 3), Color("6a5638"))
	_t(P, manchete.to_upper(), Rect2(40, 248, 1000, 250), 92 if manchete.length() < 20 else (74 if manchete.length() < 30 else 60), TI)
	_c(P, Rect2(60, 510, 960, 500), TI)
	if art != "" and ResourceLoader.exists(art): _i(P, load(art), Rect2(66, 516, 948, 488), TextureRect.STRETCH_KEEP_ASPECT_COVERED, Color(0.97, 0.9, 0.77))
	else:
		_c(P, Rect2(66, 516, 948, 488), Color("b9a988"))
		var e := "res://assets/portraits/emo/%s_susto.png" % quem; if not ResourceLoader.exists(e): e = "res://assets/portraits/%s.png" % quem
		if ResourceLoader.exists(e): _i(P, load(e), Rect2(66, 516, 948, 488), TextureRect.STRETCH_KEEP_ASPECT_CENTERED, Color(0.97, 0.9, 0.77))
	_t(P, sub, Rect2(60, 1022, 960, 150), 44 if sub.length() < 75 else 34, TI, false)
	_c(P, Rect2(0, 1190, 1080, 160), Color("7a1e1e")); _t(P, "BOTECO SIMULATOR", Rect2(40, 1200, 1000, 76), 62, UiTheme.YELLOW); _t(P, "E a sua, qual foi a manchete de hoje?", Rect2(40, 1276, 1000, 56), 38, UiTheme.CREAM)
	return P
