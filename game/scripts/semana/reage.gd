extends RefCounted
class_name Reage
## O BAIRRO REAGE (22/12/2026): depois do cartão de desfecho, quem está perto comenta num balãozinho.
## Só enfeite: não para o jogo, não pede toque e não muda número nenhum.

const P := preload("res://scripts/semana/palco.gd")
const RUIM := {
	"firmino": ["Ê, trem feio, sô!", "Eu vi, uai!"], "genivaldo": ["Conta de novo!", "Hic! Coitado."], "nelsinho": ["Filmei, rapá!", "Essa eu vendo!"],
	"gumercindo": ["Barbaridade!", "Que fiasco, tchê!"], "naldo": ["Isso dá música!", "Rima com vexame!"], "beto": ["Compro o vídeo!", "Ôrra, meu!"],
	"zemaria": ["KKKKKK!", "Tá batizado!"], "tonhao": ["Oxe!", "Podia ser eu."], "osvaldo": ["Vai pra caderneta.", "Eu não vi nada."], "adilson": ["Eita!", "Dessa vez não fui eu!"],
	"bira": ["Foi AO VIVO!"], "expedito": ["URGENTE!"], "dirceu": ["No meu tempo não tinha isso."], "fiado": ["Au?"], "padre": ["Misericórdia."],
	"zuleide": ["Eu avisei."], "tico": ["Isso vende!"], "cicero": ["Vixe!"], "jurandir": ["Perdeu, catei!"], "dico": ["Égua!"], "uelinton": ["Deu ruim, tio!"], "lourival": ["CARTÃO VERMELHO!"], "prefeito": ["Não fui eu!"],
}
const BOM := {
	"firmino": ["Êta, minino bão!", "Esse aprendeu, sô!"], "genivaldo": ["Um brinde!", "Eu te amo, piá!"], "nelsinho": ["Aí, moral!", "Ensinei tudo!"],
	"gumercindo": ["Tri bom!", "Bagual!"], "naldo": ["Essa merece refrão!"], "beto": ["Bem legal, fii!"], "zemaria": ["Respeitei."], "tonhao": ["Boa, meu rei!"],
	"osvaldo": ["Hoje o copo é cheio."], "adilson": ["Aí sim!"], "bira": ["Aplausos da Bira FM!"], "expedito": ["EXCLUSIVO!"], "dirceu": ["Hum. Razoável."],
	"fiado": ["Au!"], "padre": ["Aleluia!"], "zuleide": ["Tava nos búzios."], "tico": ["Isso não tem preço. Tem, sim."], "cicero": ["Arretado!"], "dico": ["Pai d'égua!"], "uelinton": ["Brabo, tio!"], "lourival": ["GOLAÇO!"], "prefeito": ["Obra da minha gestão!"],
}

static func depois(M, net: int, quem: String) -> void:
	if GS.step != "semana" or not P.liga(M) or net == 0: return
	var T: Dictionary = BOM if net > 0 else RUIM
	var perto := []
	for pid in M.npcs:
		var a = M.npcs[pid]
		if pid == quem or not T.has(pid) or not is_instance_valid(a) or not a.visible: continue
		if a.global_position.distance_to(M.player.global_position) < 330.0: perto.append(pid)
	perto.shuffle()
	for i in mini(2, perto.size()):
		await M.wait(0.35 if i == 0 else 0.7)
		if not is_instance_valid(M) or not M.npcs.has(perto[i]): return
		var L: Array = T[perto[i]]
		var a = M.npcs[perto[i]]
		P.grita(M, a, L[Variado.sorteia(("rb_" if net > 0 else "rr_") + perto[i], L.size())], 1.7)
		if not a._andando: P.pula(a.sprite, 1, 5.0)
