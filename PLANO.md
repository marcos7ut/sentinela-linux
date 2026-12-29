# Plano — Plataforma SRE pessoal com segurança em tempo real (eBPF)

**Nome sugerido do projeto:** `sentinela-linux` — Plataforma SRE pessoal com GitOps, observabilidade e segurança em tempo real com eBPF.

**Regras do projeto**

- Custo zero: só ferramentas gratuitas e de código aberto.
- Etapas pequenas: uma de cada vez, testada antes de seguir.
- Marcos entende cada peça: nenhuma etapa entra sem ele saber explicar, em palavras simples, o que ela faz e por quê.
- Desenvolvimento assistido por IA, com direção, testes e operação do Marcos — dito com honestidade no README e na entrevista.
- Nada de segredo no GitHub: senha, chave e token nunca entram no repositório.

---

## Antes de começar: conferir o computador

A plataforma roda primeiro numa máquina virtual criada por código (Etapa 0). Antes, confira se o computador do Marcos aguenta hospedar essa VM. Rode o script de verificação (somente leitura, não altera nada):

```bash
bash scripts/verificar-maquina.sh
```

O que precisamos saber do computador (o "hospedeiro"):

| Item | Mínimo | Confortável |
|---|---|---|
| Memória RAM | 8 GB no total (4 GB para a VM) | 16 GB |
| Disco livre | 30 GB | 50 GB |
| CPU | 4 núcleos (2 para a VM) | 6 núcleos ou mais |
| Virtualização | VT-x/AMD-V ativada na BIOS | — |
| Internet | para baixar a box e os pacotes | — |

Ferramentas gratuitas a instalar no computador: **Vagrant** e **VirtualBox** (ou libvirt/KVM, se já usar). Opcional: plugin `vagrant-disksize`, para o disco da VM nascer com 30 GB no VirtualBox.

---

## Etapa 0 — Máquina como código com Vagrant ✅ concluída em 28/12/2026

> **Status:** VM `sentinela-linux` criada pelo `Vagrantfile` e de pé na máquina do Marcos (Ubuntu 26.04, VirtualBox + Vagrant), Debian 12 com ~3,8 GiB de memória visível. Snapshot `etapa-0-pronta` tirado.

**Objetivo:** criar a máquina do projeto a partir de um arquivo (`Vagrantfile`), com tamanho, rede e sistema definidos em código — antes de qualquer outra etapa. Ideia do Marcos: primeiro o projeto da máquina virtual, depois os demais projetos dentro dela; validou na VM, só então leva para a máquina real.

**O que entra**

- `Vagrantfile` versionado no repositório, comentado em português simples.
- Box oficial **Debian 12** (`debian/bookworm64`), hostname `sentinela-linux`.
- **4 GB de RAM, 2 CPUs** e disco de **30 GB** (direto no libvirt; no VirtualBox, via plugin gratuito `vagrant-disksize` quando instalado).
- Rede privada com IP fixo **192.168.56.10** — só o computador do Marcos enxerga a VM; nada exposto para a internet.
- Pasta do projeto sincronizada em `/vagrant` dentro da VM.
- Provisionamento inicial seguro e idempotente: sistema atualizado, ferramentas básicas, usuário `marcos` com sudo e sem senha (acesso só por chave SSH), fuso horário de São Paulo. Nenhum segredo no arquivo.
- `.vagrant/` no `.gitignore`: a chave SSH privada da VM nunca entra no GitHub.

**O que o Marcos aprende:** o que é infraestrutura como código e reprodutibilidade — a máquina deixa de ser "instalei clicando e não lembro como" e vira um arquivo que recria o mesmo ambiente em qualquer computador, quantas vezes precisar. É o mesmo princípio do GitOps (Etapa 3), aplicado à máquina inteira.

**Comandos do dia a dia**

```bash
vagrant up                          # cria e liga a máquina
vagrant ssh                         # entra na máquina
vagrant halt                        # desliga, sem apagar
vagrant snapshot save etapa-0       # "foto" do estado atual
vagrant snapshot restore etapa-0    # volta para aquela foto
vagrant destroy                     # apaga a VM (o código fica no Git)
```

**Como testar**

- `vagrant up` sobe a máquina sem erro e `vagrant ssh` entra nela.
- Dentro da VM: `hostname` mostra `sentinela-linux`, `free -h` mostra ~4 GB, `nproc` mostra 2, `df -h /` mostra o disco, e `ip a` mostra o IP 192.168.56.10.
- `bash scripts/verificar-maquina.sh` dentro da VM confirma kernel, memória e disco.
- Tirar um snapshot, fazer uma bagunça de teste, restaurar e ver voltar.
- `vagrant destroy` seguido de `vagrant up` recria a mesma máquina do zero — a prova da reprodutibilidade.

**Critério de pronto:** checklist da etapa 0 (`docs/checklist-etapa-0.md`) todo marcado, snapshot `etapa-0-pronta` tirado, e Marcos explicando com as próprias palavras por que máquina como código é melhor que instalar na mão.

**Da VM para a máquina real:** cada etapa seguinte é validada primeiro na VM. Quando a plataforma estiver completa e entendida, o mesmo caminho é repetido na máquina Linux real, seguindo os mesmos checklists — com dois ajustes de segurança: sudo volta a pedir senha forte e o SSH é endurecido para a rede de verdade. O `Vagrantfile` continua no repositório como laboratório descartável e documentação viva do ambiente.

---

## Etapa 1 — Base Linux endurecida ✅ concluída em 28/12/2026

> **Status:** sistema atualizado, firewall UFW ativo liberando só SSH, fail2ban rodando, atualizações automáticas de segurança ligadas e SSH aceitando só chave (sem senha, sem root) — testado entrando por uma segunda janela antes de fechar a primeira. Snapshot `etapa-1-blindada` tirado.

**Objetivo:** deixar o Linux da VM seguro do jeito que empresa faz, antes de instalar qualquer serviço. Snapshot antes de começar: `vagrant snapshot save antes-etapa-1`.

**O que entra**

- Usuário comum para o dia a dia; root só via `sudo`.
- SSH somente com chave (sem senha), porta padrão mantida no início para não complicar.
- Firewall ligado (UFW ou firewalld), liberando só o necessário.
- Atualizações de segurança automáticas.
- fail2ban para bloquear tentativa repetida de invasão no SSH.
- Relógio sincronizado (NTP) e hostname organizado.

**O que o Marcos aprende:** diferença entre usuário comum e root, como funciona chave SSH, o que um firewall faz, por que atualização automática importa.

**Como testar**

- Entrar por SSH com a chave, de outro terminal.
- Tentar entrar com senha: tem que recusar.
- `sudo ufw status` mostrando só as portas liberadas.
- Reiniciar a máquina e confirmar que tudo volta sozinho.

**Critério de pronto:** checklist da etapa 1 (`docs/checklist-etapa-1.md`) todo marcado e testado depois de reiniciar.

---

## Etapa 2 — Containers e k3s ✅ concluída em 29/12/2026

> **Status:** k3s instalado e nó `sentinela-linux` em `Ready` (control-plane). Serviço de exemplo `site-teste` (nginx) rodando como Pod, exposto por NodePort e acessível pelo navegador do hospedeiro, com a porta liberada de propósito no firewall. Autorrecuperação testada: Pod apagado na mão e recriado sozinho pela plataforma.

**Objetivo:** rodar serviços em containers, do jeito moderno, com Kubernetes leve.

**O que entra**

- k3s instalado (Kubernetes enxuto, gratuito, feito para máquina pequena).
- Um serviço de exemplo publicado (página simples) rodando como Pod.
- Comandos básicos: ver pods, logs, reiniciar serviço.

**O que o Marcos aprende:** o que é container, o que é Pod, por que Kubernetes existe (manter serviço no ar sozinho), diferença entre "rodar na mão" e "declarar o que deve rodar".

**Como testar**

- Apagar o Pod de propósito e ver o k3s recriar sozinho.
- Ver os logs do serviço pelo `kubectl`.

**Critério de pronto:** serviço de exemplo no ar, recriado automaticamente após ser apagado, e Marcos explicando o que aconteceu.

---

## Etapa 3 — GitOps com Argo CD ✅ concluída em 29/12/2026

> **Status:** Argo CD instalado no k3s e Application do `site-teste` em `Synced`/`Healthy`, apontando para este repositório (`gitops/apps/site-teste`). Prova feita: mudar `replicas` de 1 para 2 no GitHub fez o segundo container nascer sozinho em poucos minutos, sem nenhum comando manual no cluster. Snapshot `etapa-3-gitops` tirado.

**Objetivo:** o GitHub vira a fonte da verdade — mudou no repositório, a plataforma se atualiza sozinha.

**O que entra**

- Argo CD instalado no k3s.
- Repositório `sentinela-linux` conectado ao Argo CD.
- Serviço de exemplo descrito em arquivos YAML dentro do repositório.
- Mudança de teste: alterar uma réplica ou texto no GitHub e ver aplicar sozinho.

**O que o Marcos aprende:** o que é GitOps, por que empresa não altera servidor na mão, como voltar atrás (reverter o commit).

**Como testar**

- Fazer uma mudança no repositório e acompanhar o Argo CD sincronizar.
- Reverter a mudança e ver voltar ao estado anterior.

**Critério de pronto:** nenhuma alteração manual no cluster; tudo que roda veio do Git.

---

## Etapa 4 — Observabilidade: Prometheus e Grafana ✅ concluída em 29/12/2026

> **Status:** stack `kube-prometheus-stack` instalada via Helm no namespace `monitoramento` (Prometheus, Grafana, Alertmanager e exporters em `Running`). Grafana acessível pelo navegador do hospedeiro em `http://192.168.56.10:30300`, com painéis vivos de CPU, memória e rede da plataforma inteira. Snapshot `etapa-4-paineis` tirado.

**Objetivo:** enxergar a saúde da plataforma em painéis, com alertas.

**O que entra**

- Prometheus coletando métricas (CPU, memória, disco, serviços).
- Grafana com painéis prontos e um painel próprio do projeto.
- Um alerta simples: serviço fora do ar ou disco quase cheio.
- Conceito de SLO em linguagem simples: "o serviço deve estar no ar 99% do tempo".

**O que o Marcos aprende:** métrica × log × alerta, o que é observabilidade, por que painel bonito não basta sem alerta.

**Como testar**

- Derrubar o serviço de exemplo e ver o alerta disparar.
- Gerar carga leve e ver o gráfico mexer.

**Critério de pronto:** painel mostrando a plataforma inteira e alerta funcionando de verdade, testado derrubando serviço.

---

## Etapa 5 — Segurança em tempo real com Falco (eBPF) ✅ concluída em 29/12/2026

> **Status:** Falco instalado via Helm em modo `modern_ebpf`, pod em `Running`. Teste controlado (`kubectl exec` abrindo shell no `site-teste` e lendo `/etc/shadow`) gerou alertas reais no log: shell dentro de container e leitura de arquivo sensível, com container, pod e horário. Snapshot `etapa-5-ebpf` tirado.

**Objetivo:** um vigia dentro do Linux que percebe comportamento suspeito na hora — a peça mais rara e valorizada do projeto.

**O que entra**

- Falco instalado, usando eBPF para observar chamadas do sistema.
- Regras padrão ligadas (leitura de arquivo de senha, shell dentro de container, conexão estranha).
- Uma regra própria, escrita e explicada pelo Marcos.
- Alertas do Falco aparecendo em log e, se der, no Grafana.

**O que o Marcos aprende:** o que é eBPF em palavras simples (programinhas seguros que rodam dentro do kernel para observar sem travar o sistema), diferença entre antivírus comum e detecção em tempo real, como ler um alerta.

**Como testar**

- Simular comportamento suspeito controlado (ler `/etc/shadow` dentro de um container de teste) e ver o alerta.
- Confirmar que uso normal não gera alerta falso o tempo todo.

**Critério de pronto:** alerta real disparado em teste controlado, com Marcos sabendo explicar o que o Falco viu.

---

## Etapa 6 — Pipeline seguro: Trivy no GitHub Actions ✅ concluída em 29/12/2026

> **Status:** workflow "Segurança (Trivy)" ativo a cada push na `main`, pull request e semanalmente, com dois jobs verdes: varredura de vulnerabilidades do repositório e de configuração dos manifestos em `gitops/`. A primeira execução falhou por versão da action escrita sem o "v" (`0.28.0`); corrigido para `v0.36.0` a partir da leitura do log e das Releases oficiais. Verde nesta fase significa "inspeção rodou até o fim" (`exit-code: 0`); endurecer para reprovar em achado grave é passo futuro.

**Objetivo:** cada mudança no repositório é verificada automaticamente antes de entrar — DevSecOps na prática.

**O que entra**

- GitHub Actions rodando a cada push.
- Trivy varrendo imagens e arquivos em busca de vulnerabilidades conhecidas.
- Verificação de segredo vazado no código (gitleaks) — item futuro; a varredura ativa hoje é a do Trivy.
- Selo de status no README mostrando pipeline verde.

**O que o Marcos aprende:** o que é CI/CD, o que é vulnerabilidade conhecida (CVE), por que varrer antes de publicar.

**Como testar**

- Subir uma imagem antiga com vulnerabilidade conhecida de propósito, numa branch de teste, e ver o pipeline barrar.
- Corrigir e ver passar.

**Critério de pronto:** pipeline verde no repositório público, com varredura de vulnerabilidade e de segredos ativa.

---

## Etapa 7 — Documentação, vídeo e vitrine ✅ documentação concluída em 29/12/2026

> **Status:** README e este plano atualizados com o que foi provado em cada etapa; diário de bordo criado em `docs/diario-de-bordo.md` com os tropeços reais e correções. Restam o vídeo de demonstração (roteiro pronto no guia de estudo pessoal) e a publicação no LinkedIn.

**Objetivo:** transformar o projeto em prova visível para recrutador.

**O que entra**

- README completo, com desenho da arquitetura e decisões explicadas.
- Diário de bordo: o que quebrou, como foi descoberto, como foi resolvido.
- Vídeo de demonstração de até 2 minutos: painel, alerta, Falco pegando comportamento suspeito, mudança no GitHub aplicando sozinha.
- Post no LinkedIn e destaque no perfil, no mesmo caminho do vídeo do Itarobá.
- Roteiro de entrevista do projeto: explicar em 2 minutos e responder perguntas difíceis.

**O que o Marcos aprende:** como apresentar projeto técnico para quem não é técnico e para quem é.

**Como testar:** mostrar o vídeo para alguém de fora e a pessoa entender o que o projeto faz.

**Critério de pronto:** repositório público organizado, vídeo publicado e Marcos treinado para explicar.

---

## Ordem e ritmo sugeridos

Uma etapa por vez, sem pressa de empilhar ferramenta. Cada etapa termina com teste feito e explicação do Marcos com as próprias palavras — é isso que vira resposta de entrevista. Se uma etapa travar, a gente volta um passo, entende e segue; snapshot da VM antes de cada etapa grande.

---

## Próximos passos (depois da Etapa 7)

1. **Vídeo de demonstração** de até 2 minutos: `vagrant up`, painéis do Grafana, mudança de réplicas no GitHub aplicando sozinha via Argo CD e alerta do Falco em teste controlado. Publicar no LinkedIn e destacar no perfil.
2. **Levar para a máquina real:** repetir na máquina Linux real o caminho validado na VM, seguindo os mesmos checklists, com sudo pedindo senha forte, senha do Grafana trocada e SSH endurecido para a rede de verdade. O `Vagrantfile` continua como laboratório descartável.
3. **Endurecer o pipeline:** quando os achados do Trivy estiverem sob controle, trocar `exit-code: 0` para reprovar em vulnerabilidade grave e adicionar varredura de segredos.
