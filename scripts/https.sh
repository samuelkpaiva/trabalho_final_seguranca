#!/bin/bash
set -eu
if [ ! -f /estado/tls.key ]; then
  openssl req -x509 -newkey rsa:3072 -nodes -days 30 -subj '/CN=hcd.lab' -addext 'subjectAltName=IP:172.28.20.10' -keyout /estado/tls.key -out /estado/tls.crt
fi
chmod 600 /estado/tls.key
cp /estado/tls.crt /evidencias/tls-publico.crt
rm -f /etc/nginx/sites-enabled/default
install -m 644 /opt/config/nginx.conf /etc/nginx/conf.d/hcd.conf
nginx -t
nginx
