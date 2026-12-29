# Arquitetura — Sentinela Linux

## Visão geral

Uma mini plataforma de empresa em escala pessoal: máquina virtual descrita em código, Linux endurecido na base, Kubernetes leve executando serviços, Git como fonte da verdade, observabilidade com painéis e alertas, e detecção de comportamento suspeito em tempo real com eBPF.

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
    GH -->|a cada push| CI[GitHub Actions<br/>Trivy + gitleaks]
    BASE[Linux endurecido] --- K3S
```

## Camadas

### 0. Máquina como código — Vagrant
O `Vagrantfile`, na raiz do repositório, descreve a máquina virtual do projeto: box oficial Debian 12, hostname `sentinela-linux`, 4 GB de RAM, 2 CPUs, disco de 30 GB (libvirt direto; VirtualBox via plugin gratuito `vagrant-disksize`), rede privada com IP fixo 192.168.56.10 e a pasta do projeto sincronizada em `/vagrant`. O provisionamento inicial é idempotente e sem segredos: sistema atualizado, ferramentas básicas e usuário `marcos` com sudo e acesso só por chave SSH.

É a porta de entrada do projeto e o laboratório seguro: cada etapa é validada na VM, com snapshot antes de mexer, e só depois repetida na máquina real. A chave SSH privada da VM fica fora do Git (`.vagrant/` no `.gitignore`).

### 1. Base — Linux endurecido
Usuário comum no dia a dia, `sudo` para administração, SSH somente com chave, firewall liberando só o necessário, atualizações de segurança automáticas e fail2ban contra tentativas repetidas de invasão.

### 2. Execução — k3s
Kubernetes enxuto, feito para máquina pequena. Mantém os serviços declarados rodando e recria automaticamente o que cair.

### 3. GitOps — Argo CD
Lê este repositório e aplica no cluster o que estiver declarado. Alteração em produção = commit no Git. Voltar atrás = reverter o commit. Nada é alterado na mão no servidor.

### 4. Observabilidade — Prometheus e Grafana
Prometheus coleta métricas de máquina e serviços; Grafana apresenta painéis e dispara alertas (serviço fora do ar, disco enchendo). Conceito de SLO: meta simples de disponibilidade que o alerta protege.

### 5. Segurança em tempo real — Falco com eBPF
eBPF permite rodar programinhas seguros dentro do kernel para observar o sistema sem travá-lo. O Falco usa isso para perceber comportamento suspeito na hora: container lendo arquivo de senhas, shell aberto onde não devia, conexão estranha.

### 6. Pipeline seguro — GitHub Actions, Trivy e gitleaks
A cada push, o pipeline varre imagens e arquivos em busca de vulnerabilidades conhecidas (Trivy) e segredos vazados (gitleaks). Mudança reprovada não entra.

## Princípios

- **Custo zero:** só ferramentas gratuitas e de código aberto.
- **Declarativo:** o estado desejado mora no Git, não na memória de quem instalou — da máquina (Vagrantfile) aos serviços (GitOps).
- **VM primeiro, máquina real depois:** validar no laboratório descartável, com snapshot, antes de tocar no sistema de verdade.
- **Testado antes de avançar:** cada etapa tem teste prático e critério de pronto (ver PLANO.md).
- **Sem segredo no repositório:** chaves e senhas ficam fora do Git, sempre.
- **Entendido, não só instalado:** cada peça só entra quando o responsável sabe explicar o que ela faz.
