#!/bin/bash
set -eu
# Identifica interfaces pelo IP, sem supor a ordem eth0/eth1.
wan=$(ip -o -4 addr show | awk '$4 ~ /^172\.28\.10\.10\// {print $2}')
lan=$(ip -o -4 addr show | awk '$4 ~ /^172\.28\.20\.10\// {print $2}')
ip route replace 172.28.20.0/24 dev "$lan" src 172.28.20.10
ip route replace 172.28.10.0/24 dev "$wan" src 172.28.10.10
ip route replace default via 172.28.10.1 dev "$wan"
ip route show
