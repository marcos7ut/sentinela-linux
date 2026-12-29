# Checklist — Etapa 1: Base Linux endurecida

Marcar só depois de testar de verdade. Esta etapa roda dentro da VM da Etapa 0.

## Antes
- [ ] Etapa 0 concluída (`docs/checklist-etapa-0.md`) e VM no ar com `vagrant up`
- [ ] Snapshot tirado: `vagrant snapshot save antes-etapa-1`
- [ ] Rodar `bash scripts/verificar-maquina.sh` dentro da VM e guardar a saída
- [ ] Confirmar distribuição, kernel, memória e disco suficientes

## Usuário e acesso
- [ ] Usuário comum `marcos` confirmado para o dia a dia (criado no provisionamento da Etapa 0; não usar root direto)
- [ ] `sudo` funcionando para esse usuário
- [ ] Chave SSH conferida (gerada pelo Vagrant; a chave privada fica só no computador do Marcos, fora do repositório)
- [ ] Login SSH com chave funcionando
- [ ] Login SSH com senha recusado (testado)
- [ ] Login direto como root por SSH recusado (testado)

## Rede e firewall
- [ ] Firewall ligado (UFW ou firewalld)
- [ ] Só portas necessárias liberadas (SSH e, depois, as do projeto)
- [ ] `sudo ufw status` conferido e anotado

## Atualização e proteção
- [ ] Sistema atualizado (`apt update` + `apt upgrade` ou equivalente)
- [ ] Atualizações de segurança automáticas ligadas
- [ ] fail2ban instalado e ativo para SSH
- [ ] Relógio sincronizado (NTP) conferido

## Prova final
- [ ] Reiniciar a máquina
- [ ] Depois do reinício: SSH com chave entra, senha continua recusada, firewall continua ligado
- [ ] Marcos explica, com as próprias palavras: usuário comum × root, chave SSH, firewall, fail2ban
- [ ] Diário de bordo atualizado em `docs/decisoes.md`
