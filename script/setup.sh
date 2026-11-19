#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  exit 1
fi

apt update && apt upgrade -y
apt install -y openssh-server nginx iptables nmap

if ! grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf; then
  echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
fi
sysctl -p
