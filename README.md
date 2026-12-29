# Sentinela Linux

**Plataforma SRE pessoal com GitOps, observabilidade e segurança em tempo real com eBPF — construída e operada só com ferramentas gratuitas.**

> **Etapas 0 a 6 concluídas e provadas na prática** (28–29/12/2026): máquina como código, base blindada, Kubernetes com autorrecuperação, GitOps sincronizando do GitHub, painéis vivos, Falco/eBPF alertando comportamento suspeito real e varredura Trivy verde no pipeline. Cada etapa só entrou depois de testada e entendida.

## O problema

Empresas modernas não administram servidor clicando em tela nem alterando arquivo na mão. Elas declaram como a plataforma deve ser, guardam essa declaração no Git, e ferramentas automáticas mantêm tudo rodando, observam a saúde do sistema e alertam quando algo sai do normal — inclusive comportamento suspeito de segurança, detectado em tempo real dentro do próprio Linux.

Este projeto reproduz esse modelo em escala pessoal, para aprender fazendo: uma mini plataforma de empresa, rodando em máquina própria, sem custo mensal.

## Arquitetura

```mermaid
flowchart TD
    VAGRANT[Vagrantfile<br/>máquina como código] -->|vagrant up| VM[VM Debian 12<br/>4 GB RAM · 2 CPUs<br/>IP privado 192.168.56.10]
    VM --- BASE
    DEV[Marcos] -->|commit| GH[GitHub<br/>fonte da verdade]
    GH -->|sincroniza| ARGO[Argo CD<br/>GitOps]
    ARGO --> K3S[k3s<br/>Kubernetes leve]
    K3S --> APP[Serviços em containers]
    K3S --> PROM[Prometheus<br/>métricas]
    PROM --> GRAF[Grafana<br/>painéis e alertas]
    FALCO[Falco + eBPF<br/>segurança em tempo real] -->|observa o kernel| K3S
    GH -->|a cada push| CI[GitHub Actions<br/>Trivy]
    BASE[Linux endurecido<br/>SSH por chave, firewall,<br/>atualização automática] --- K3S
```

Em texto simples:

0. **Máquina como código:** o `Vagrantfile` descreve a máquina virtual do projeto (Debian 12, 4 GB de RAM, 2 CPUs, IP privado fixo). Um `vagrant up` recria o mesmo ambiente em qualquer computador. Tudo é validado primeiro na VM; só depois vai para a máquina real.
1. **Base:** Linux endurecido — usuário comum, SSH só com chave, firewall, atualizações de segurança automáticas e fail2ban.
2. **Execução:** k3s (Kubernetes leve) mantém os serviços em containers no ar e recria o que cair.
3. **GitOps:** Argo CD lê este repositório e aplica automaticamente o que estiver declarado aqui. Nada é alterado na mão no servidor.
4. **Observabilidade:** Prometheus coleta métricas e o Grafana mostra painéis e dispara alertas.
5. **Segurança em tempo real:** Falco, usando eBPF, observa o kernel e alerta comportamento suspeito (por exemplo, container tentando ler arquivo de senhas).
6. **Pipeline seguro:** GitHub Actions varre cada mudança com Trivy (vulnerabilidades conhecidas e configuração perigosa dos manifestos) a cada mudança.

## Tecnologias

| Área | Ferramenta | Para quê |
|---|---|---|
| Máquina como código | Vagrant + VirtualBox | recriar a VM do projeto com um comando |
| Sistema | Debian 12 | base Linux da VM (e, depois, da máquina real) |
| Orquestração | k3s | Kubernetes leve para máquina pequena |
| GitOps | Argo CD | aplicar o que está no Git, automaticamente |
| Métricas | Prometheus | coletar saúde do sistema e dos serviços |
| Painéis | Grafana | visualizar e alertar |
| Segurança runtime | Falco + eBPF | detectar comportamento suspeito em tempo real |
| CI/CD seguro | GitHub Actions + Trivy | varrer vulnerabilidade e configuração a cada push |

Todas gratuitas e de código aberto. Custo mensal: **zero**.

## Prova visual

![Dashboard do Grafana do Sentinela Linux](docs/grafana-dashboard.svg)

*Painel do Grafana ao vivo na VM do projeto (dashboard Kubernetes / Compute Resources / Cluster): CPU em 11,5%, memória em 80,2% e os namespaces `argocd`, `falco` e `monitoramento` sob observação do Prometheus. O painel roda só na rede privada do laboratório; esta imagem é o registro dele funcionando.*

▶️ [Assista à demonstração (1 min)](https://www.linkedin.com/feed/update/urn:li:activity:7543760925300981760/) — entrada na máquina por SSH, painel do Grafana e GitOps ao vivo: as réplicas mudam de 2 para 3 no GitHub e o terceiro pod nasce sozinho.

## Como rodar

> Em construção, etapa por etapa. A porta de entrada já funciona: a máquina do projeto sobe com um comando.

Pré-requisitos no computador: [Vagrant](https://www.vagrantup.com) e [VirtualBox](https://www.virtualbox.org) (gratuitos), 8 GB de RAM no total e 30 GB de disco livre. Opcional: plugin `vagrant-disksize` para o disco da VM nascer com 30 GB.

```bash
vagrant up     # cria e liga a VM sentinela-linux (Debian 12, 4 GB, 2 CPUs)
vagrant ssh    # entra na máquina
vagrant halt   # desliga sem apagar
```

A VM fica em rede privada, no IP fixo `192.168.56.10`, com a pasta do projeto sincronizada em `/vagrant`. Detalhes e comandos de snapshot: [PLANO.md](PLANO.md), Etapa 0.

Verificação da máquina (somente leitura, não altera nada):

```bash
bash scripts/verificar-maquina.sh
```

## Roadmap

- [x] Etapa 0 — Máquina como código com Vagrant *(concluída em 28/12/2026: VM `sentinela-linux` de pé, Debian 12, 4 GB, snapshot `etapa-0-pronta`)*
- [x] Etapa 1 — Base Linux endurecida *(concluída em 28/12/2026: firewall ativo só com SSH, fail2ban, atualizações automáticas e SSH só com chave, testado em segunda janela; snapshot `etapa-1-blindada`)*
- [x] Etapa 2 — Containers e k3s *(concluída em 29/12/2026: nó `Ready`, serviço `site-teste` (nginx) no ar e autorrecuperação testada apagando o Pod)*
- [x] Etapa 3 — GitOps com Argo CD *(concluída em 29/12/2026: Application `Synced`/`Healthy`; mudar as réplicas do `site-teste` de 1 para 2 no GitHub fez o segundo container nascer sozinho, sem nenhum comando manual; snapshot `etapa-3-gitops`)*
- [x] Etapa 4 — Observabilidade com Prometheus e Grafana *(concluída em 29/12/2026: stack instalada via Helm, painéis vivos de CPU/memória/rede acessíveis em `http://192.168.56.10:30300`; snapshot `etapa-4-paineis`)*
- [x] Etapa 5 — Segurança em tempo real com Falco (eBPF) *(concluída em 29/12/2026: Falco em modo `modern_ebpf`; teste controlado gerou alertas reais de shell dentro de container e leitura do arquivo de senhas `/etc/shadow`; snapshot `etapa-5-ebpf`)*
- [x] Etapa 6 — Pipeline seguro com Trivy no GitHub Actions *(concluída em 29/12/2026: workflow "Segurança (Trivy)" verde nos dois jobs — vulnerabilidades do repositório e configuração dos manifestos — depois de corrigir a versão da action para `v0.36.0` a partir da leitura do log)*
- [x] Etapa 7 — Documentação *(concluída em 29/12/2026: README/PLANO atualizados com o que foi provado em cada etapa e [diário de bordo](docs/diario-de-bordo.md) com os tropeços reais e correções)*
- [ ] Vídeo de demonstração e vitrine *(próximo passo: gravar até 2 minutos mostrando `vagrant up`, Grafana, GitOps mudando réplicas e Falco alertando; publicar no LinkedIn)*
- [ ] Levar para a máquina real *(depois do vídeo: repetir o caminho validado na VM no Linux real, com sudo pedindo senha forte e SSH endurecido para a rede de verdade)*

Detalhes de cada etapa, testes e critérios de pronto: [PLANO.md](PLANO.md).
Arquitetura e decisões: [docs/arquitetura.md](docs/arquitetura.md) e [docs/decisoes.md](docs/decisoes.md).
Tropeços reais, leitura de log e correções: [docs/diario-de-bordo.md](docs/diario-de-bordo.md).

## Sobre a construção deste projeto

Este projeto é construído com **desenvolvimento assistido por IA**, sob minha direção técnica. Eu defino o objetivo de cada etapa, executo a instalação na minha máquina, testo o resultado, corrijo o que quebra e só avanço quando sei explicar, com as minhas palavras, o que cada peça faz e por quê. A documentação registra as decisões e os problemas encontrados no caminho.

Sou tecnólogo em Análise e Desenvolvimento de Sistemas (UNICID, 2025), com formação em Engenharia de Redes e Sistemas Linux (100 h) e DevSecOps (50 h). Este projeto é onde aplico essa formação em uma plataforma de verdade, operada por mim.

## Licença

Uso pessoal e educacional.
