# Hospital e Clínica de Diagnósticos — Grupo 1
Heitor Messias Gomes • Kaiky Leite Malaquias • Samuel Kushi de Paiva

**Versão oficial validada em 25/11/2026.** Pare o projeto anterior com `docker compose down` na pasta antiga (sem `-v`) antes de usar as mesmas sub-redes.
Laboratório de Segurança da Informação, 6º período de Sistemas de Informação. Hospital fictício. Não utilizar dados reais. Ubuntu 24.04 em containers Linux; não equivale a uma VM Ubuntu Server completa. Confirme essa escolha com o professor.

## Execução no Windows
Abra a pasta no VS Code, inicie Docker Desktop em modo Linux e execute no terminal PowerShell:

```powershell
$env:LAB_SEM_FIREWALL="1" # somente para o teste inicial isolado
docker compose up -d --build
docker compose logs servidor
docker compose exec servidor ip -br addr
docker compose exec servidor ip route
```
Não existem portas publicadas no Windows. A WAN é simulada, não a internet. Com LAB_SEM_FIREWALL=1, a primeira inicialização é propositalmente sem firewall para a comparação; por padrão, o servidor inicia protegido; não use em produção. Se houver conflito de sub-redes, ajuste todos os endereços no projeto.

## Testes e evidências (execute na ordem)
1. Antes: `docker compose exec externo nmap -Pn -sT -p 80,443,2222,3306 172.28.10.10` (443 e 2222 esperadas abertas). Capture a tela.
2. Habilite o firewall: `docker compose exec servidor /opt/hcd/firewall.sh`.
3. Repita o Nmap externo (portas esperadas filtradas). Interno: `docker compose exec interno nmap -Pn -sT -p 80,443,2222,3306 172.28.20.10` (443 e 2222 abertas, sujeito ao limite de taxa).
4. HTTPS: `docker compose exec servidor cat /estado/tls.crt` para conferir o certificado. Copie o certificado público confiável para o cliente com `docker compose cp evidencias/tls-publico.crt interno:/tmp/tls.crt`. Execute `docker compose exec interno curl --cacert /tmp/tls.crt https://172.28.20.10`.
5. SSH: a chave pública é instalada automaticamente pelo servidor após o healthcheck do cliente. Confira `docker compose exec servidor ls -la /home/adminmed/.ssh` e execute `docker compose exec interno ssh -i /root/.ssh/id_ed25519 -p 2222 -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -o BatchMode=yes adminmed@172.28.20.10 whoami`. Confira previamente a impressão digital do host. Teste root com `docker compose exec interno ssh -p 2222 -o BatchMode=yes root@172.28.20.10 whoami` (recusa esperada).
6. GPG: `docker compose exec servidor /opt/hcd/gpg-demo.sh`. Capture a assinatura válida e o token fictício decifrado. O script gera três identidades, certifica as chaves e exporta somente chaves públicas para evidencias/chaves-publicas.asc. As chaves privadas descartáveis são destruídas ao final; o exemplo não permite decifragem futura. Em produção, use senhas fortes e verificação independente de fingerprints.
7. Integridade:
```powershell
docker compose exec servidor /opt/hcd/integridade.sh verificar
docker compose exec servidor bash
# Dentro do Linux:
cp /etc/passwd /tmp/passwd.original
echo "# teste controlado" >> /etc/passwd
exit
```
Aguarde 35 segundos e execute `docker compose exec servidor cat /estado/integridade.log`. Capture o ALERTA. Restaure com `docker compose exec servidor bash -c 'cat /tmp/passwd.original > /etc/passwd; rm /tmp/passwd.original'` e verifique novamente. Não recalcule a baseline para esconder alterações.
8. Roteamento: `docker compose exec servidor ip route` mostra as duas redes conectadas e gateway WAN. FORWARD DROP impede trânsito entre redes. Para testar, use o cliente externo com rota explícita via servidor (exigiria NET_ADMIN no cliente, não concedido por padrão).

## Arquitetura
```mermaid
flowchart TD
 E[Externo 172.28.10.20] --- W[WAN 172.28.10.0/24]
 W --- S[Ubuntu / iptables / HTTPS / SSH / GPG / SHA-256]
 S --- L[LAN 172.28.20.0/24]
 L --- I[Interno 172.28.20.20]
```
Servidor: WAN .10 e LAN .10; gateway WAN .1. SSH somente cliente interno; HTTPS LAN; demais conexões novas descartadas. Não há banco real ou prontuário funcional, apenas endpoint HTTPS demonstrativo. Certificado autoassinado de laboratório.

## Encerramento
`docker compose down` preserva volume de estado. `docker compose down -v` apaga estado e baseline; use apenas para reiniciar o laboratório. Não publique chaves privadas ou credenciais. Evidências precisam ser coletadas pelo grupo. A proteção por IP e taxa é limitada; não impede todo scan ou DoS. IPv6 não foi habilitado. O Docker não permite auditar o kernel do host a partir deste laboratório.

## Organização do projeto
- config: SSH, HTTPS e Netplan de referência (VM, não aplicado no Docker).
- docker: imagens e inicialização.
- scripts: firewall, hardening, roteamento, HTTPS, auditoria e GPG.
- gpg: chaves públicas geradas durante teste; privadas descartáveis.
- evidencias: roteiro e resultados novos.
- docs: relatório técnico definitivo, PSI e ameaças.

A baseline é criada automaticamente após aplicar o firewall. Não execute iniciar novamente se já existir. Após recriar a imagem, alterações legítimas podem exigir revisão manual da baseline; não a substitua sem investigar. As interfaces são identificadas pelos IPs. Referência: https://docs.docker.com/compose/how-tos/networking/ .

Depois do teste inicial, remova a variável PowerShell com `Remove-Item Env:LAB_SEM_FIREWALL`. Não publique portas nem use dados reais.


## Evidências finais
Testes realizados em 25/11/2026: firewall WAN/LAN, HTTPS com curl -k, SSH por chave, recusa root, GPG e integridade. Consulte docs/Relatorio_Tecnico.pdf. A última captura WAN estava incompleta; há uma captura anterior completa da mesma versão. Preserve evidencias/chaves-publicas.asc gerado no seu ambiente. O teste com --cacert acima é complementar e não foi comprovado.
