extends "res://scripts/minigames/balcao.gd"
## ATENDIMENTO: turno curto (5 fregueses) do mesmo balcão. Uma dinâmica só de servir no jogo inteiro (23/12/2026).
## Mantém o construtor antigo (só a paciência) e o resultado {ok, total, money}.

func _init(p_pac: int) -> void:
	super(p_pac, 5)
