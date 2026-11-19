# Segurança da Informação - Trabalho Final 2026
**Grupo 1 - Hospital e Clínica de Diagnósticos**

Curso: Bacharelado em Sistemas de Informação - 6º período
Disciplina: Segurança da Informação

## Integrantes
- Heitor Messias Gomes
- Kaiky Leite Malaquias
- Samuel Kushi de Paiva

## 1. Descrição do cenário

Um hospital e clínica de diagnósticos contratou nossa equipe de consultoria após um incidente cibernético. A empresa guarda **dados de saúde de pacientes** (prontuários, laudos e exames), considerados dados sensíveis pela LGPD. A infraestrutura local precisa ser reformulada para garantir:

- **Confidencialidade:** só pessoas autorizadas (médicos, enfermeiros, recepção) acessam o prontuário.
- **Integridade:** os dados do prontuário não podem ser alterados indevidamente.
- **Disponibilidade:** o sistema deve estar no ar, pois o atendimento depende dele.
- **Rastreabilidade:** saber quem acessou ou alterou o quê, e quando.

**Serviço principal:** servidor **Ubuntu Server** com o **prontuário eletrônico via web segura (HTTPS)**, protegido por firewall Iptables e hardening do sistema.

### Serviços e portas

| Serviço | Porta | Uso |
|---|---|---|
| SSH (porta alterada) | 2222/TCP | Administração remota |
| HTTPS | 443/TCP | Acesso ao prontuário eletrônico |
| HTTP | 80/TCP | Apenas redirecionar para HTTPS |
| DNS | 53/UDP | Resolução de nomes |

Todo o restante será bloqueado no firewall.

## 2. Topologia da rede

```
   Internet / Rede externa
            |
         [Roteador]  192.168.0.1
            |
      WAN: 192.168.0.10/24  (enp0s3)
   +---------------------------+
   |   SERVIDOR UBUNTU SERVER  |
   |   Prontuário (HTTPS)      |
   |   Iptables + SSH          |
   +---------------------------+
      LAN: 192.168.10.1/24  (enp0s8)
            |
         [Switch]
        /         \
 PC Recepção     PC Médico
192.168.10.10   192.168.10.11
```

**Laboratório:**
- VM 1: Ubuntu Server 24.04 LTS com 2 placas de rede (WAN em Bridge, LAN em Rede Interna).
- VM 2: Cliente (Ubuntu Desktop ou Kali) na Rede Interna, usado para testes e Nmap.

## 3. Estrutura do repositório

```
.
├── README.md
├── docs/
│   └── servidor.md      # passo a passo da configuração do servidor
├── config/
│   └── netplan.yaml           # Netplan (IP estático e rota)
├── scripts/
│   └── setup.sh      # instalação de pacotes e ip_forward
└── evidencias/                # capturas de tela e logs
```

## 4. Como configurar e executar

1. Instale o Ubuntu Server 24.04 LTS com 2 interfaces de rede.
2. Confira o nome das interfaces com `ip a` e ajuste `config/netplan.yaml` se necessário.
3. Copie o arquivo Netplan:
   ```bash
   sudo cp config/netplan.yaml /etc/netplan/00-installer-config.yaml
   sudo chmod 600 /etc/netplan/00-installer-config.yaml
   sudo netplan apply
   ```
4. Execute o script de preparação:
   ```bash
   sudo bash scripts/setup.sh
   ```
5. Valide (veja `docs/servidor.md`).

## 5. Status do trabalho

- [x] Cenário e topologia
- [x] Servidor Linux (IP estático, rota, ip_forward)
- [ ] Firewall Iptables (`firewall.sh`)
- [ ] Hardening SSH e sistema operacional
- [ ] Chaves GPG
- [ ] Script de integridade SHA-256
- [ ] Relatório de ameaças e PSI
