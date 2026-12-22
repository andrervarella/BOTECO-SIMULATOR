extends RefCounted
## ABERTURA GRADUAL (21/12/2026): o bairro aparece aos poucos, uma leva por dia.
## Terça só tem o povo do bar e da história principal; o resto chega dia a dia.
## Quem não chegou ainda não aparece no mapa e o lugar dele fica fechado com uma plaquinha.

## pid -> dia em que aparece (2 = terça ... 7 = domingo). Quem não está aqui aparece desde terça.
const LIBERA := {
	"expedito": 3, "padre": 3, "zuleide": 3, "lourival": 3, "rubao": 3,
	"uelinton": 4, "dico": 4, "dirceu": 4,
	"prefeito": 5, "cicero": 5, "tico": 5,
}

## dia -> anúncio curto (uma linha) de quem chegou.
const CHEGOU := {
	3: "CHEGOU NO BAIRRO: Expedito do Plantão, Padre Quirino, Dona Zuleide, Seu Lourival e o Rubão do Passinho (de bicicleta)",
	4: "CHEGOU NO BAIRRO: Uélinton das entregas, Seu Zizico da vendinha e Seu Dirceu",
	5: "CHEGOU NO BAIRRO: Prefeito Zé Promessa (em campanha), Cícero do espetinho e Tico Desapego",
}

## Plaquinha de quem ainda não chegou (se o jogador tocar no lugar).
const PLACA := {
	"dico": "Plaquinha na porta da vendinha: 'FECHADO PRA BALANÇO. A BALANÇA QUEBROU. VOLTO QUINTA. ASS: ZIZICO'.",
	"mercearia": "Plaquinha na porta da vendinha: 'FECHADO PRA BALANÇO. A BALANÇA QUEBROU. VOLTO QUINTA. ASS: ZIZICO'.",
}

static func dia() -> int: return int(GS.f("dia", 2))

static func aparece(pid: String) -> bool:
	if GS.step != "semana": return true
	return dia() >= int(LIBERA.get(pid, 2))

static func anuncia() -> void:
	var d := dia()
	if CHEGOU.has(d) and int(GS.f("chegou_aviso", 0)) != d:
		GS.setf("chegou_aviso", d)
		GS.toast.emit(String(CHEGOU[d]), "level")
