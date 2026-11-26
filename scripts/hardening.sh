#!/bin/bash
set -eu
# Não aplicar chmod recursivo em /etc: serviços precisam de permissões próprias.
chmod 700 /estado
chmod 755 /etc
chmod 750 /var/log
chmod 640 /etc/shadow
install -d -m 700 -o adminmed -g adminmed /home/adminmed/.ssh
# O Compose aguarda o cliente interno publicar a chave.
# Falha explicitamente se a chave estiver ausente ou invalida.
ssh-keygen -l -f /ssh-publica/adminmed.pub >/dev/null
install -m 600 -o adminmed -g adminmed /ssh-publica/adminmed.pub /home/adminmed/.ssh/authorized_keys
install -m 600 /opt/config/sshd_config /etc/ssh/sshd_config
ssh-keygen -A
/usr/sbin/sshd -t
# A imagem instala somente pacotes necessários e atualiza no build.
