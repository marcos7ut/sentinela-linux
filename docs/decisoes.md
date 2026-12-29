# Decisões do projeto

Registro simples: o que foi decidido, por quê, e o que foi descartado. Serve para entrevista e para não repetir discussão.

## 001 — Nome: Sentinela Linux
Nome curto, em português, que comunica a ideia central: um vigia da plataforma. Repositório sugerido: `sentinela-linux`.

## 002 — Custo zero como regra
Só ferramentas gratuitas e de código aberto, rodando em máquina própria ou VM. Sem nuvem paga nesta fase: o objetivo é aprender a plataforma, não administrar fatura.

## 003 — k3s em vez de Kubernetes completo
Kubernetes completo pede máquina maior e instalação mais pesada. O k3s entrega os mesmos conceitos (Pod, serviço, declaração) em versão leve, ideal para máquina pessoal e VM.

## 004 — GitOps desde cedo (Argo CD)
Em vez de instalar tudo na mão e documentar depois, o repositório é a fonte da verdade desde a etapa 3. É o modelo que empresas usam e o que recrutador de SRE/plataforma procura.

## 005 — Falco com eBPF como peça central de segurança
Detecção em tempo real dentro do kernel é a tecnologia mais atual da área e ainda rara em perfil júnior no Brasil. O Falco é gratuito, maduro e tem regras prontas para começar.

## 006 — VM primeiro, máquina real depois (decidido pelo Marcos)
Começar numa máquina virtual gratuita permite snapshot antes de cada etapa, errar sem medo e repetir a instalação do zero para aprender. Depois de validar tudo na VM, repetir na máquina real — com sudo pedindo senha forte e SSH endurecido para a rede de verdade.

## 007 — Honestidade sobre IA
O projeto é construído com desenvolvimento assistido por IA, com direção, execução, testes e operação do Marcos. Isso fica escrito no README. O diferencial é entender cada peça e saber explicar — não fingir que escreveu tudo na mão.

## 008 — Máquina como código com Vagrant (ideia do Marcos, Etapa 0)
A máquina do projeto nasce de um `Vagrantfile` versionado: Debian 12, 4 GB de RAM, 2 CPUs, IP privado fixo 192.168.56.10, pasta do projeto sincronizada e provisionamento inicial idempotente, sem segredos. A máquina vira o primeiro "projeto" — antes dos demais — e ensina infraestrutura como código e reprodutibilidade logo na entrada. Sudo sem senha só dentro da VM de laboratório (rede privada, acesso só por chave SSH), igual ao usuário padrão do Vagrant; na máquina real, senha forte.

## Diário de bordo

> Registrar aqui, com data: o que quebrou, como foi descoberto, como foi resolvido. É material de entrevista e prova de operação real.

- 2026-12-28 — Projeto aprovado e plano preparado.
- 2026-12-28 — Ideia do Marcos incorporada: máquina específica do projeto criada com Vagrant (memória, CPU e rede definidos em código), validada na VM e só depois levada à máquina real. Virou a Etapa 0, antes das demais. Próximo passo: conferir o computador, instalar Vagrant + VirtualBox e rodar o primeiro `vagrant up`.
