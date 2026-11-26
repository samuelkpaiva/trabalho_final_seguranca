#!/bin/bash
set -eu
# A chave privada permanece no volume do cliente interno.
install -d -m 700 /root/.ssh
if [ ! -f /root/.ssh/id_ed25519 ]; then
  ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/id_ed25519
fi
# Somente o cliente interno possui o volume de intercambio.
if [ -d /ssh-publica ]; then
  # Deriva a chave publica da privada existente, inclusive em reinicios.
  ssh-keygen -y -f /root/.ssh/id_ed25519 > /ssh-publica/adminmed.pub.tmp
  chmod 644 /ssh-publica/adminmed.pub.tmp
  mv /ssh-publica/adminmed.pub.tmp /ssh-publica/adminmed.pub
fi
exec sleep infinity
