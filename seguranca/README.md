# seguranca/

Segurança do Sentinela Linux em duas camadas:

- **Etapa 5 — Falco/eBPF (dentro da máquina):** o vigia que enxerga
  comportamento suspeito em tempo real, no coração do Linux.
- **Etapa 6 — Trivy no GitHub Actions (antes de entrar):** a inspeção
  automática do repositório, descrita abaixo.

## Etapa 6 — Inspeção antes de sair da garagem

Na viação, nenhum ônibus sai sem a inspeção: freio, luz, pneu,
extintor. Se algo está vencido ou quebrado, o ônibus não entra na
linha. O Trivy faz o mesmo papel aqui: antes de qualquer mudança
virar parte da plataforma, ele inspeciona e aponta o que está
perigoso.

O workflow [`.github/workflows/seguranca.yml`](../.github/workflows/seguranca.yml)
roda sozinho, de graça, na infraestrutura do GitHub:

- **Quando:** a cada envio para a `main`, a cada proposta de mudança
  (pull request) e toda segunda-feira de madrugada — porque
  vulnerabilidade nova aparece mesmo sem a gente mexer em nada,
  igual peça que vence com o ônibus parado na garagem.
- **O que ele procura, em duas inspeções:**
  1. **Vulnerabilidades do repositório** (`trivy fs`): dependências e
     arquivos com falhas conhecidas de severidade alta ou crítica.
  2. **Configuração dos manifestos** (`trivy config` em `gitops/`):
     receita de container perigosa, como rodar como root ou sem
     limite de memória — o equivalente a sair sem cinto e sem freio.
- **Permissões mínimas:** o workflow só lê o repositório
  (`contents: read`); ele não escreve nem apaga nada.

### Onde ver o resultado

Na aba **Actions** do repositório:
<https://github.com/marcos7ut/sentinela-linux/actions>

Cada execução chamada **"Segurança (Trivy)"** mostra as duas
inspeções; abrindo uma delas, o relatório do Trivy lista o que foi
encontrado, com severidade e a correção sugerida.

### Por que o pipeline ainda não reprova

Por enquanto o workflow só **avisa** (`exit-code: "0"`): primeiro a
gente aprende a ler o relatório e limpa o que aparecer. Depois
endurecemos para `exit-code: "1"` — aí a inspeção vira porteira de
verdade: achou problema grave, a mudança não entra, igual ônibus
reprovado na inspeção não sai da garagem.
