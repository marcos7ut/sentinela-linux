# gitops/

Declarações que o Argo CD aplica no cluster (etapa 3 em diante).
Regra: o que roda na plataforma está declarado aqui; nada é alterado na mão no servidor.

## Como funciona, em palavras simples

Pense no GitHub como a **tabela oficial** da viação e no Argo CD como o
**fiscal de escala**: ele lê a tabela sem parar e garante que a rua está
igual ao papel.

1. A gente declara neste repositório o que deve rodar (por exemplo, o
   `site-teste`, na pasta `apps/site-teste/`).
2. O Argo CD, rodando dentro da máquina, compara o GitHub com a plataforma.
3. Achou diferença? Ele corrige sozinho: cria o que falta, atualiza o que
   mudou e apaga o que saiu do GitHub (`prune`). Se alguém mexer na mão
   direto na plataforma, ele desfaz e volta ao que está no GitHub
   (`selfHeal`).

Ou seja: **mudou no GitHub, a plataforma obedece** — sem entrar no servidor
para aplicar nada na mão. É assim que empresa grande trabalha: isso se chama
**GitOps**.

## Estrutura

- `apps/site-teste/` — o primeiro serviço da plataforma: um site nginx de
  teste (`deployment.yaml` + `service.yaml`, porta fixa 30410).
- `argocd/` — as "ordens permanentes" para o Argo CD. Cada arquivo aqui é
  uma Application: diz qual pasta do repositório vigiar e onde aplicar.

## Como ligar o vigia (uma única vez)

Com o Argo CD já instalado na máquina, aplica-se a Application uma só vez:

```bash
sudo k3s kubectl apply -f https://raw.githubusercontent.com/marcos7ut/sentinela-linux/main/gitops/argocd/application-site-teste.yaml
```

Daí em diante, ninguém mais aplica nada na mão: para mudar o site, muda-se o
arquivo aqui no GitHub e o Argo CD sincroniza sozinho em poucos minutos.

Para conferir se está tudo sincronizado:

```bash
sudo k3s kubectl get application -n argocd
```

O esperado é `site-teste` com `SYNC STATUS: Synced` e `HEALTH STATUS: Healthy`.
