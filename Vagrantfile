# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Sentinela Linux — Etapa 0: máquina como código com Vagrant
# ============================================================
# Este arquivo descreve a máquina virtual do projeto. Com um comando
# (vagrant up), qualquer pessoa recria a MESMA máquina: mesmo sistema,
# mesma memória, mesmo processador, mesma rede. Isso é "infraestrutura
# como código": a máquina deixa de ser um clique manual e vira um
# arquivo versionado no Git, igual ao resto da plataforma.
#
# Regras de segurança deste arquivo:
# - Nenhuma senha, chave ou token aqui dentro. Nunca.
# - A rede é privada (só o seu computador enxerga a VM).
# - O acesso é por SSH com chave gerada pelo próprio Vagrant.
#
# Comandos do dia a dia (rodar na pasta do projeto):
#   vagrant up        -> cria e liga a máquina
#   vagrant ssh       -> entra na máquina
#   vagrant halt      -> desliga a máquina (sem apagar)
#   vagrant snapshot save nome   -> tira uma "foto" do estado atual
#   vagrant snapshot restore nome -> volta para aquela foto
#   vagrant destroy   -> apaga a máquina (o código continua no Git)

Vagrant.configure("2") do |config|
  # ------------------------------------------------------------------
  # Sistema operacional: Debian 12 (Bookworm), box oficial do Debian.
  # ------------------------------------------------------------------
  config.vm.box = "debian/bookworm64"

  # Nome da máquina dentro da rede e no terminal.
  config.vm.hostname = "sentinela-linux"

  # ------------------------------------------------------------------
  # Rede privada com IP fixo: só o computador do Marcos acessa a VM.
  # IP escolhido: 192.168.56.10 (faixa padrão de rede privada do
  # VirtualBox). É por esse IP que, nas etapas seguintes, os painéis
  # (Grafana, Argo CD) serão acessados pelo navegador.
  # Nada é exposto para a internet.
  # ------------------------------------------------------------------
  config.vm.network "private_network", ip: "192.168.56.10"

  # ------------------------------------------------------------------
  # Pasta do projeto compartilhada com a VM em /vagrant.
  # O que for editado no computador aparece na VM e vice-versa.
  # Atenção: segredos não devem ficar nesta pasta, porque ela é
  # sincronizada e versionada. Chave e senha moram fora do projeto.
  # ------------------------------------------------------------------
  config.vm.synced_folder ".", "/vagrant"

  # Chave SSH própria para esta máquina (o Vagrant gera e guarda fora
  # do repositório, na pasta .vagrant/, que está no .gitignore).
  config.ssh.insert_key = true

  # ------------------------------------------------------------------
  # Tamanho da máquina: 4 GB de RAM e 2 CPUs.
  # É o mínimo confortável para k3s + Prometheus/Grafana + Falco.
  # Se o computador tiver folga, pode subir para 6144 MB depois —
  # mudando aqui, no código, e rodando "vagrant reload".
  # ------------------------------------------------------------------
  config.vm.provider "virtualbox" do |vb|
    vb.name = "sentinela-linux"
    vb.memory = 4096
    vb.cpus = 2
    vb.gui = false
  end

  # Alternativa para quem usa libvirt/KVM no Linux em vez de VirtualBox.
  # Aqui o disco já nasce com 30 GB.
  config.vm.provider "libvirt" do |lv|
    lv.memory = 4096
    lv.cpus = 2
    lv.machine_virtual_size = 30
  end

  # Disco no VirtualBox: a box do Debian vem com disco pequeno.
  # Se o plugin gratuito vagrant-disksize estiver instalado
  # (vagrant plugin install vagrant-disksize), o disco cresce para
  # 30 GB automaticamente. Sem o plugin, a máquina sobe do mesmo
  # jeito — só fica com o disco padrão da box, e a gente confere o
  # espaço na Etapa 0 antes de seguir.
  if Vagrant.has_plugin?("vagrant-disksize")
    config.disksize.size = "30GB"
  end

  # ------------------------------------------------------------------
  # Provisionamento inicial: roda na primeira vez que a máquina sobe
  # (e de novo com "vagrant provision"). É idempotente: rodar duas
  # vezes dá o mesmo resultado, sem quebrar nada.
  #
  # O que ele faz — só o básico, o endurecimento é a Etapa 1:
  # 1. Atualiza a lista de pacotes e o sistema.
  # 2. Instala ferramentas básicas de trabalho.
  # 3. Cria o usuário "marcos" (com sudo, sem senha definida) para
  #    o dia a dia não ser feito como root nem como usuário vagrant.
  # 4. Ajusta fuso horário e nome da máquina.
  # ------------------------------------------------------------------
  config.vm.provision "shell", inline: <<-SHELL
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    echo "==> Atualizando o sistema..."
    apt-get update -qq
    apt-get upgrade -y -qq

    echo "==> Instalando ferramentas básicas..."
    apt-get install -y -qq \
      ca-certificates curl wget git vim htop jq unzip gnupg \
      ufw fail2ban unattended-upgrades

    echo "==> Criando o usuário marcos (se ainda não existir)..."
    if ! id -u marcos >/dev/null 2>&1; then
      useradd --create-home --shell /bin/bash marcos
    fi
    usermod --append --groups sudo marcos
    # Sem senha: o acesso é só por chave SSH (Etapa 1 confirma isso).
    passwd --lock marcos >/dev/null
    # Como não há senha, o sudo nesta VM de laboratório é liberado
    # sem senha para o usuário marcos — igual ao usuário vagrant.
    # Isso só vale aqui dentro: rede privada, acesso só por chave.
    # Na máquina real (depois de validar tudo na VM), o sudo volta
    # a pedir senha forte. Ver docs/decisoes.md.
    echo "marcos ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/marcos
    chmod 440 /etc/sudoers.d/marcos
    visudo --check --file=/etc/sudoers.d/marcos >/dev/null

    # Copia a chave pública já autorizada para o usuário vagrant,
    # para o Marcos conseguir entrar também como "marcos" por SSH.
    # A chave privada nunca entra na VM nem no repositório.
    install -d -m 700 -o marcos -g marcos /home/marcos/.ssh
    if [ -f /home/vagrant/.ssh/authorized_keys ]; then
      install -m 600 -o marcos -g marcos \
        /home/vagrant/.ssh/authorized_keys /home/marcos/.ssh/authorized_keys
    fi

    echo "==> Ajustando fuso horário e nome da máquina..."
    timedatectl set-timezone America/Sao_Paulo || true
    hostnamectl set-hostname sentinela-linux || true

    echo "==> Máquina pronta. Próximo passo: Etapa 1 (base endurecida)."
  SHELL
end
