# Manual de execução e testes
Execute na raiz da versão final, com Docker Desktop aberto. Se houver conflito de redes, pare a V1 com `docker compose down` na pasta dela. Não apague volumes indiscriminadamente.

## Firewall
Para reproduzir o cenário anterior ao firewall, use uma instalação isolada com volume estado novo (por exemplo, cópia do projeto com nome Compose distinto e sem redes conflitantes). O modo LAB_SEM_FIREWALL=1 não ignora regras já salvas. Não exponha o laboratório à internet.
```powershell
$env:LAB_SEM_FIREWALL="1"
docker compose up -d --build
docker compose exec externo nmap -Pn -sT -p 80,443,2222,3306 172.28.10.10
docker compose exec servidor /opt/hcd/firewall.sh
Remove-Item Env:LAB_SEM_FIREWALL
docker compose exec externo nmap -Pn -sT -p 80,443,2222,3306 172.28.10.10
docker compose exec interno nmap -Pn -sT -p 80,443,2222,3306 172.28.20.10
```
Antes: 443/2222 open, 80/3306 closed. Depois WAN: filtered nas quatro. LAN: 443/2222 open, restantes filtered.

## Rede e serviços
```powershell
docker compose exec servidor ip -br addr
docker compose exec servidor ip route
docker compose exec servidor sysctl net.ipv4.ip_forward
docker compose exec servidor iptables -L -n -v
docker compose exec servidor /opt/hcd/verificar_modulos.sh
docker compose exec interno curl -k -I https://172.28.20.10
docker compose exec externo curl -k -I --connect-timeout 5 https://172.28.10.10
docker compose exec servidor sshd -T
docker compose exec servidor ls -la /home/adminmed/.ssh
docker compose exec interno ssh -i /root/.ssh/id_ed25519 -p 2222 -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -o BatchMode=yes adminmed@172.28.20.10 whoami
docker compose exec interno ssh -p 2222 -o BatchMode=yes root@172.28.20.10 whoami
```
Esperado: IPs estáticos, encaminhamento 1, INPUT/FORWARD DROP, HTTPS interno 200, externo timeout, adminmed autenticado, root recusado. A ausência de módulo na listagem não implica falha se o recurso funciona.

## GPG
```powershell
docker compose exec servidor /opt/hcd/gpg-demo.sh
docker compose exec servidor ls -lah /gpg
docker compose exec servidor ls -lah /evidencias
```
Esperado: Good signature, decifragem de B e C e token fictício. Os arquivos públicos são gravados nas pastas locais montadas. A execução de 25/11/2026 já confirmou a nova identificação. Para inspecionar a exportação: `docker compose exec servidor gpg --show-keys /evidencias/chaves-publicas.asc`.

## Integridade
```powershell
docker compose exec servidor /opt/hcd/integridade.sh verificar
docker compose exec servidor bash
```
Dentro do container de laboratório, execute:
```bash
cp /etc/passwd /tmp/passwd.original
echo '# teste controlado Hospital e Clínica de Diagnósticos' >> /etc/passwd
sleep 35
tail -n 10 /estado/integridade.log
cat /tmp/passwd.original > /etc/passwd
/opt/hcd/integridade.sh verificar
sleep 35
tail -n 5 /estado/integridade.log
exit
```
Esperado: alerta seguido de três arquivos OK e registros periódicos OK. Nunca faça a alteração em um servidor real. Não recrie a baseline para esconder divergências.
