---
name: ler-agents-repo
description: Lê o AGENTS.md da raiz do repositório antes de qualquer ação. Use quando for iniciar trabalho num repositório, criar branch, editar arquivo, rodar comando com mudança de estado ou commitar.
license: proprietary
metadata:
  source: AGENTS.md#ler-antes-de-agir
---

# Ler AGENTS.md do repositório

## Gatilho

Qualquer ação num repositório: branch, worktree, teste, edição de código ou documento, comando com mudança de estado, commit, PR, instalar dependência.

## Passos

1. Ler `AGENTS.md` da raiz por inteiro.
2. Registrar data/hora da leitura e hash do arquivo.
3. Se já leu no mesmo dia, comparar hash. Se mudou, reler.
4. Conflito entre hábito e regra escrita: vale a regra escrita.
5. Sem `AGENTS.md` no repositório: parar ação irreversível e perguntar antes de agir.

## Saída

Confirmação "regras lidas" com hash e data. Ou bloqueio: "sem AGENTS.md, decisão pendente".

## Não faz

- Não interpreta regra de negócio.
- Não cria AGENTS.md.
- Não assume precedência sem ler.