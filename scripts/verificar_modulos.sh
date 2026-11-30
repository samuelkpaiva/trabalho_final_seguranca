#!/bin/bash
set -eu
# Verifica recursos visíveis no kernel compartilhado.
for recurso in ip_tables nf_tables nf_conntrack xt_hashlimit; do
  if [ -d "/sys/module/$recurso" ]; then echo "$recurso: visível"; else echo "$recurso: não visível (pode estar integrado ao kernel)"; fi
done
iptables --version
iptables -L -n
