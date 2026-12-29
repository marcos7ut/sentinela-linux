# Diário de bordo — Sentinela Linux

Registro honesto dos tropeços reais da construção (noite de 28–29/12/2026), como cada um foi descoberto e corrigido. Projeto que só mostra o caminho bonito não ensina nada; é o erro lido e corrigido que vira experiência.

> *"O importante é ver o erro e ir atrás da correção."* — Marcos, depois de ler o log do pipeline e corrigir a versão da ferramenta.

## 1. O firewall perguntou em inglês — e "s" não é "sim"

**O que aconteceu:** ao ligar o firewall com `sudo ufw enable`, apareceu a pergunta `Command may disrupt existing ssh connections. Proceed with operation (y|n)?`. A resposta foi `s`, de "sim" — e o resultado foi `Aborted`. Nada quebrou; o firewall só não ligou.

**Correção:** rodar de novo e responder `y`, de *yes*. Depois, `sudo ufw status` confirmou: ativo, só a porta 22 (SSH) liberada.

**Lição:** ferramenta em inglês espera resposta em inglês. Quando algo "não funciona" sem erro, leia a última pergunta que o terminal fez.

## 2. Comando digitado na conversa, em vez do terminal

**O que aconteceu:** mais de uma vez, o comando foi digitado na conversa com o assistente em vez de no terminal da máquina. O comando não executou — porque conversa não é terminal.

**Correção:** conferir o prompt antes de apertar Enter. Se o prompt mostra `vagrant@sentinela-linux`, você está dentro da VM; se mostra `marcos@marcos7ut`, está na máquina real. Comando vai onde o prompt certo está.

**Lição:** antes de rodar, responda: *em qual máquina eu estou?* O prompt sempre conta.

## 3. Snapshot só de fora da VM

**O que aconteceu:** a tentativa de tirar snapshot foi feita de dentro da sessão SSH (inclusive uma vez com o comando digitado `agrant`, sem o `v`). Dentro da VM, o comando `vagrant` nem existe.

**Correção:** sair com `exit` e rodar `vagrant snapshot save <nome>` na máquina real, na pasta do projeto.

**Analogia:** dentro do SSH você é o motorista dentro do ônibus; o snapshot é a garagem tirando uma foto do ônibus inteiro. Quem tira a foto é quem está fora.

**Lição:** snapshot é comando do hospedeiro. E snapshot não é backup: ele mora no mesmo disco. Quem protege o código é o GitHub.

## 4. "helm: comando não encontrado" — ferramenta na máquina errada

**O que aconteceu:** o passo de instalar o Falco começou com `helm repo add ...` e retornou "comando não encontrado". O Helm tinha sido instalado dentro da VM, mas o comando foi rodado na máquina real.

**Correção:** entrar com `vagrant ssh` a partir da pasta do projeto e rodar os passos lá dentro, com o prompt `vagrant@sentinela-linux`.

**Lição:** "comando não encontrado" nem sempre é falta de instalação — pode ser só a máquina errada. Confira o prompt antes de instalar qualquer coisa.

## 5. Namespace faltando no `-n`

**O que aconteceu:** `sudo k3s kubectl get pods -n` sem o nome depois do `-n` não mostrou os pods do Falco. O mesmo tropeço já tinha acontecido com o namespace `monitoramento`.

**Correção:** completar o comando: `sudo k3s kubectl get pods -n falco`.

**Lição:** flag que pede valor (`-n`, `--namespace`) sem o valor faz o comando reclamar ou mostrar o lugar errado. Namespace é a "garagem" onde cada conjunto de pods mora: `argocd`, `monitoramento`, `falco`, `default`.

## 6. A versão da action do Trivy sem o "v" — e a leitura do log

**O que aconteceu:** o workflow "Segurança (Trivy)" disparou no primeiro push e falhou em 23 segundos, nos dois jobs. A inspeção nem chegou a rodar.

**Como foi descoberto:** abrindo a execução vermelha na aba Actions e lendo o log. A linha do erro dizia, com todas as letras:

```text
Error: Unable to resolve action `aquasecurity/trivy-action@0.28.0`, unable to find version `0.28.0`
```

**Correção:** conferir as versões reais na página oficial da ferramenta (`github.com/aquasecurity/trivy-action`, seção Releases): a tag atual é `v0.36.0`, com a letra **v** na frente. Trocar as duas ocorrências no `seguranca.yml`, commitar e observar: execução verde, os dois jobs concluídos.

**Lições:**

- Falha em poucos segundos quase nunca é o seu código: é a ferramenta que nem ligou.
- Versão de ferramenta é igual placa de ônibus: um caractere fora do lugar e ela não existe. Copie o nome exato da tag oficial, sem inventar formato.
- Ninguém decora sintaxe: profissional parte do modelo oficial, adapta os nomes, testa e corrige pelo log.
- Pipeline vermelho não é fracasso, é relatório. Quem lê o log resolve; quem chuta, gira em círculo.

## 7. O Argo CD "parado" que estava só esperando

**O que aconteceu:** depois de mudar as réplicas de 1 para 2 no GitHub, o segundo container demorou a nascer e pareceu que o GitOps não tinha funcionado.

**Explicação:** o Argo CD confere o repositório em intervalos (cerca de 3 minutos). Não era erro: era espera. O pod nasceu sozinho — `Pending` → `ContainerCreating` → `Running` — sem nenhum comando manual.

**Lição:** sistema automático tem ritmo próprio. Antes de declarar que quebrou, confira o estado (`kubectl get application -n argocd`) e dê o tempo do ciclo.

## Resumo da noite

Sete etapas, vários tropeços, nenhum deles fatal — porque cada um foi lido, entendido e corrigido, com snapshot guardando cada marco. É exatamente esse ciclo que empresa procura: não quem nunca erra, mas quem sabe ler o erro e ir atrás da correção.
