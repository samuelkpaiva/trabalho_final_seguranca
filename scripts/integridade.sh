#!/bin/bash
set -eu
umask 077
base=/estado/baseline.sha256
log=/estado/integridade.log
# Compara os hashes dos arquivos e também as regras em execução, ignorando contadores.
case ${1:-verificar} in
 iniciar)
  test ! -e "$base" || { echo 'Baseline existente; revise antes de substituir.'; exit 1; }
  sha256sum /etc/passwd /etc/shadow /estado/firewall.rules > "$base"
  echo 'Baseline criada.' ;;
 verificar)
  if sha256sum -c "$base" && diff -q <(iptables-save | sed -E '/^#/d; s/\[[0-9]+:[0-9]+\]/[0:0]/g') <(sed -E '/^#/d; s/\[[0-9]+:[0-9]+\]/[0:0]/g' /estado/firewall.rules); then
    echo "$(date -Is) OK" >> "$log"
  else
    echo "$(date -Is) ALERTA: integridade alterada" | tee -a "$log"; exit 1
  fi ;;
 *) exit 2 ;;
esac
