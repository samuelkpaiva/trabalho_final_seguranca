#!/bin/bash
set -eu
/opt/hcd/hardening.sh
/opt/hcd/roteamento.sh
# Primeiro início protegido por padrão; modo aberto somente para teste isolado.
if [ -f /estado/firewall.rules ]; then
  iptables-restore < /estado/firewall.rules
elif [ "$LAB_SEM_FIREWALL" != 1 ]; then
  /opt/hcd/firewall.sh
fi
/usr/sbin/sshd -E /var/log/hcd-ssh.log
/opt/hcd/https.sh
while true; do
  sleep 30
  if [ -f /estado/baseline.sha256 ]; then /opt/hcd/integridade.sh verificar || true; fi
done
