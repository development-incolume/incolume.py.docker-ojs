---
name: merge-no-ff-com-rebase
description: Integra branch de tarefa com rebase antes do merge --no-ff. Use ao concluir tarefa, com testes verdes e QA aplicado, para levar a branch à branch de integração sem fast-forward nem squash.
license: proprietary
metadata:
  source: AGENTS.md#git-e-entrega
---

# Merge com rebase e --no-ff

## Gatilho

Branch pronta, testes verdes, QA canônica verde, hora de integrar.

## Entrada

Branch da tarefa, branch de integração.

## Pré-condições

Testes verdes. QA canônica verde. Revisão quando aplicável.

## Passos

1. `git rebase` da branch sobre o **HEAD atual** da branch de integração.
2. Resolver conflito **na branch, durante o rebase**. Nunca no commit de merge.
3. Merge `--no-ff`. Nunca fast-forward, nunca squash.
4. Remover worktree. Rodar `git worktree prune`.

## Saída

Commit de merge explícito na branch de integração + worktree removido.

## Falhas

- Conflito não resolvível: bloqueado.
- Branch desatualizada: refazer rebase.

## Não faz

- Não faz squash.
- Não mergeia branch desatualizada.
- Não é executada por quem implementou. O merge é do COO/CTO.