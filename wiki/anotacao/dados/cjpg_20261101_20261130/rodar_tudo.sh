#!/usr/bin/env bash
# Termina a anotação da base e monta a base para análise, sem depender da sessão.
cd /home/jose/projetos/Esmat_II
B=wiki/anotacao/dados/cjpg_20261101_20261130
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
echo "início: $(date)"
# 1. espera o lote em andamento (se ainda estiver vivo)
while pgrep -f "anotar_llm.py $B" > /dev/null; do sleep 30; done
echo "lote anterior encerrado: $(date)"
# 2. anota o restante; 3. repete duas vezes para refazer os erros
for rodada in 1 2 3; do
  echo "== rodada $rodada: $(date)"
  uv run wiki/anotacao/scripts/anotar_llm.py $B --concorrencia 16
done
# 4. base para análise
echo "== estruturação: $(date)"
Rscript wiki/anotacao/scripts/estruturar_base.R $B
echo "fim: $(date)"
