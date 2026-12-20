#!/bin/bash
# Robô de teste das cenas novas: roda cada cena em modo demo (sem toque), com escolhas diferentes,
# e conta erro de script. Uso: bash tools/testa_cenas.sh [caminho do godot]
# Não substitui teste no celular: só garante que nenhuma cena quebra.
G=${1:-/home/claude/tools/godot}
cd "$(dirname "$0")/../game" || exit 1
TOTAL=0
for c in padre zuleide lourival uelinton jogo velorio vassoura disjuntor ovo zap caderneta evpagode evforro evcamp louco firmino1 firmino2 firmino3 vendinha prefeito goleiro penalti bingo buzios pensao camptruco fugasarg conserto louconel loucofir loucogum loucogen louconal loucobet vaneirao evcamp; do
  for pk in "" "--picks=1,1,1,1,1,1" "--picks=0,0,0,0,0,0" "--picks=2,2,2,2,2,2" "--picks=3,1,0,2,1,0"; do
    n=$(timeout 150 "$G" --headless --fixed-fps 30 --quit-after 3200 --path . -- --demo --cena=$c $pk 2>&1 | grep -c "SCRIPT ERROR")
    if [ "$n" != "0" ]; then echo "ERRO em $c $pk: $n"; TOTAL=$((TOTAL+n)); fi
  done
done
echo "cenas testadas; erros de script: $TOTAL"
