class_name Impacto
## Impacto pastelão (aprendizados 1.3 e 8.2): congela o jogo por poucos milissegundos no tombo/porrada.
## Sem esse "hit stop" a pancada bate como balão. O tempo volta a 1 sempre, mesmo com vários impactos juntos.

## Força de cada onomatopeia (1 = pancada normal). As maiores congelam e tremem mais.
const FORCA := {"TUM!": 1.0, "PLOFT!": 1.0, "BONK!": 1.0, "BOING!": 0.6, "AU AU!": 0.0, "CATAPLOFT!": 1.6, "KABUM!": 2.0}

static var _ativos := 0
static var base := 1.0      # velocidade normal do jogo agora (o Olhar de Dono baixa)

## Congela o jogo por `seg` segundos de tempo real (tempo do jogo a 5%).
static func hit_stop(arvore: SceneTree, seg := 0.06) -> void:
	if seg <= 0.0 or arvore == null: return
	_ativos += 1
	Engine.time_scale = 0.05
	await arvore.create_timer(seg, true, false, true).timeout
	_ativos -= 1
	if _ativos <= 0:
		_ativos = 0
		Engine.time_scale = base

## Quanto tempo congelar para uma palavra (0 = não congela, ex.: latido).
static func pausa_de(texto: String) -> float:
	return 0.045 * float(FORCA.get(texto, 1.0))
