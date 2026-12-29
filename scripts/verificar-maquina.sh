#!/usr/bin/env bash
# Verificação da máquina para o projeto Sentinela Linux.
# SOMENTE LEITURA: este script não instala, não altera e não apaga nada.
# Uso: bash scripts/verificar-maquina.sh

set -u

echo "=== Sentinela Linux — verificação da máquina (somente leitura) ==="
echo

echo "--- Sistema ---"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  echo "Distribuição : ${PRETTY_NAME:-desconhecida}"
else
  echo "Distribuição : não identificada (/etc/os-release ausente)"
fi
echo "Kernel       : $(uname -r)  (mínimo recomendado: 5.8)"
echo "Arquitetura  : $(uname -m)"
echo "Hostname     : $(hostname)"
echo

echo "--- CPU e memória ---"
echo "Núcleos      : $(nproc 2>/dev/null || echo '?')  (mínimo: 2, confortável: 4)"
if command -v free >/dev/null 2>&1; then
  free -h | awk 'NR==1 || /Mem:/ || /Swap:/'
  echo "               (mínimo: 4 GB livres, confortável: 8 GB)"
fi
echo

echo "--- Disco ---"
df -h / 2>/dev/null | awk 'NR==1 || NR==2'
echo "               (mínimo: 20 GB livres, confortável: 40 GB)"
echo

echo "--- Virtualização ---"
if command -v systemd-detect-virt >/dev/null 2>&1; then
  echo "Ambiente     : $(systemd-detect-virt 2>/dev/null || echo 'não detectado')"
else
  echo "Ambiente     : não foi possível detectar"
fi
echo

echo "--- Ferramentas já presentes (só conferência) ---"
for cmd in git curl wget docker kubectl helm; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "$cmd: instalado ($(command -v "$cmd"))"
  else
    echo "$cmd: não instalado (normal nesta fase)"
  fi
done
echo

echo "--- Acesso sudo (sem pedir senha) ---"
if sudo -n true 2>/dev/null; then
  echo "sudo: disponível sem senha nesta sessão"
elif id -nG 2>/dev/null | tr ' ' '\n' | grep -qxE 'sudo|wheel|admin'; then
  echo "sudo: usuário pertence ao grupo administrativo (senha será pedida ao usar)"
else
  echo "sudo: verificar — usuário não está em grupo administrativo conhecido"
fi
echo

echo "=== Fim. Nenhuma alteração foi feita. ==="
echo "Guarde esta saída e mostre para decidirmos: máquina real ou VM."
