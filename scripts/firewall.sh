#!/bin/bash
set -eu
umask 077
# Aplicação atômica: não deixa uma janela entre limpar e criar regras.
iptables-restore <<'RULES'
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate INVALID -j DROP
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp --tcp-flags ALL NONE -j DROP
-A INPUT -p tcp --tcp-flags ALL ALL -j DROP
-A INPUT -p tcp --tcp-flags SYN,FIN SYN,FIN -j DROP
-A INPUT -p tcp --tcp-flags SYN,RST SYN,RST -j DROP
-A INPUT -s 172.28.20.20 -d 172.28.20.10 -p tcp --dport 2222 --syn -m conntrack --ctstate NEW -m hashlimit --hashlimit-upto 3/min --hashlimit-burst 3 --hashlimit-mode srcip --hashlimit-name sshmed -j ACCEPT
-A INPUT -s 172.28.20.0/24 -d 172.28.20.10 -p tcp --dport 443 --syn -m conntrack --ctstate NEW -m hashlimit --hashlimit-upto 20/sec --hashlimit-burst 30 --hashlimit-mode srcip --hashlimit-name webmed -j ACCEPT
-A INPUT -p icmp --icmp-type echo-request -s 172.28.20.0/24 -m limit --limit 2/sec -j ACCEPT
-A INPUT -m limit --limit 5/min -j LOG --log-prefix "HCD DROP "
COMMIT
RULES
# Salva a política sem contadores; não substituir referência se existir.
iptables-save > /estado/firewall.rules
if [ ! -e /estado/baseline.sha256 ]; then
  /opt/hcd/integridade.sh iniciar
fi
iptables -L -n -v
