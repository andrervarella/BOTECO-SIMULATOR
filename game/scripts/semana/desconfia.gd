extends PanelContainer
class_name Desconfia
## DESCONFIÔMETRO: a paciência do freguês sempre à vista enquanto o Tonhão inventa desculpa.

var barra: ProgressBar
var rot: Label
var cheio: StyleBoxFlat

static func abre(M, titulo: String, v: int) -> Desconfia:
	if M.auto: return null
	var d := Desconfia.new()
	d.add_theme_stylebox_override("panel", UiTheme.tex("panel", 12, 12, 6, 12, 8))
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	M.overlay.add_child(d)
	var vb := VBoxContainer.new(); vb.mouse_filter = Control.MOUSE_FILTER_IGNORE; d.add_child(vb)
	d.rot = UiTheme.label(titulo, 15, UiTheme.YELLOW, 4); vb.add_child(d.rot)
	d.barra = ProgressBar.new(); d.barra.show_percentage = false; d.barra.custom_minimum_size = Vector2(230, 14); d.barra.max_value = 100
	d.cheio = StyleBoxFlat.new(); d.cheio.set_corner_radius_all(4)
	d.barra.add_theme_stylebox_override("fill", d.cheio)
	vb.add_child(d.barra)
	d.offset_left = 10; d.offset_top = 74   # do lado esquerdo: as respostas ficam na direita
	d.cheio.bg_color = _cor(v); d.barra.value = v
	return d

static func _cor(v: float) -> Color:
	return UiTheme.GREEN if v < 45 else (UiTheme.ORANGE if v < 75 else UiTheme.RED)

func vai(v: int) -> void:
	var tw := create_tween()
	tw.tween_property(barra, "value", float(mini(v, 100)), 0.5).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(cheio, "bg_color", _cor(v), 0.4)
	pivot_offset = size / 2
	var t2 := create_tween()
	for i in 6: t2.tween_property(self, "rotation", 0.03 if i % 2 == 0 else -0.03, 0.05)
	t2.tween_property(self, "rotation", 0.0, 0.05)
