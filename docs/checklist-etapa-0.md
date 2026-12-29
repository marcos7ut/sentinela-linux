# Checklist — Etapa 0: Máquina como código com Vagrant

Marcar só depois de testar de verdade.

## Antes, no computador
- [ ] Vagrant instalado (`vagrant --version` responde)
- [ ] VirtualBox (ou libvirt/KVM) instalado
- [ ] Virtualização VT-x/AMD-V ativada (se o `vagrant up` reclamar, é aqui)
- [ ] Espaço livre em disco conferido (30 GB ou mais)
- [ ] Opcional: plugin de disco instalado (`vagrant plugin install vagrant-disksize`)

## Subir a máquina
- [ ] Na pasta do projeto: `vagrant up` terminou sem erro
- [ ] `vagrant ssh` entrou na máquina
- [ ] `hostname` mostra `sentinela-linux`
- [ ] `free -h` mostra cerca de 4 GB de RAM
- [ ] `nproc` mostra 2 CPUs
- [ ] `df -h /` mostra o disco (30 GB com plugin/libvirt; conferir o valor real)
- [ ] `ip a` mostra o IP privado 192.168.56.10
- [ ] Pasta do projeto visível em `/vagrant` dentro da VM
- [ ] Usuário `marcos` existe e `sudo -n true` funciona para ele
- [ ] `bash scripts/verificar-maquina.sh` rodado dentro da VM e saída guardada

## Provar que é reprodutível
- [ ] `vagrant snapshot save etapa-0-pronta` tirado
- [ ] Bagunça de teste feita e desfeita com `vagrant snapshot restore etapa-0-pronta`
- [ ] `vagrant halt` desliga e `vagrant up` religa sem perder nada
- [ ] (Opcional, o teste de verdade) `vagrant destroy` + `vagrant up` recria a mesma máquina do zero

## Prova final
- [ ] Marcos explica, com as próprias palavras: o que é máquina como código, para que serve o snapshot e por que validar na VM antes da máquina real
- [ ] Diário de bordo atualizado em `docs/decisoes.md`
