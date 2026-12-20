#!/usr/bin/env bash
#
# enumeracao.sh — Reconhecimento e enumeração do alvo
# Projeto DIO — Brute Force com Medusa e Kali Linux
# USO: ./enumeracao.sh <IP_DO_ALVO>
# Exemplo: ./enumeracao.sh 192.168.88.129
# Ambiente de laboratório controlado e autorizado APENAS.
#
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Uso: $0 <IP_DO_ALVO>"
  echo "Exemplo: $0 192.168.88.129"
  exit 1
fi

ALVO="$1"
OUTDIR="images"
mkdir -p "$OUTDIR"

echo "=============================================="
echo " [*] Iniciando enumeração do alvo: $ALVO"
echo "=============================================="

# ---- 1. Teste de conectividade ----
echo "[*] Testando conectividade (ping)..."
ping -c 3 "$ALVO" || { echo "[!] Alvo inacessível. Verifique a rede."; exit 1; }

# ---- 2. Varredura de portas e versões com Nmap ----
echo "[*] Executando varredura Nmap..."
nmap -sV -p 21,22,80,445,139 "$ALVO" -oN "$OUTDIR/nmap.txt"
echo "    -> Resultado salvo em $OUTDIR/nmap.txt"

# ---- 3. Enumeração SMB (usuários e compartilhamentos) ----
echo "[*] Enumerando usuários SMB com enum4linux..."
if command -v enum4linux >/dev/null 2>&1; then
  enum4linux -U "$ALVO" | tee "$OUTDIR/enum4linux.txt"
else
  echo "[!] enum4linux não encontrado. Tentando rpcclient (sessão nula)..."
  rpcclient -U "" -N "$ALVO" -c "enumdomusers" | tee "$OUTDIR/enum_smb_users.txt" || true
fi

echo "[*] Listando compartilhamentos SMB (sessão nula)..."
smbclient -L "//$ALVO" -N | tee "$OUTDIR/smb_shares.txt" || true

echo "=============================================="
echo " [+] Enumeração concluída. Veja a pasta '$OUTDIR/'."
echo "=============================================="
