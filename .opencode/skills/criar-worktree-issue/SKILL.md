---
name: criar-worktree-issue
description: Cria branch e worktree a partir da branch de integração para uma issue. Use quando a issue estiver pronta para implementação e for preciso isolar o trabalho em ./wt/<#issue>-<slug>.
license: proprietary
metadata:
  source: AGENTS.md#git-e-entrega
---

# Criar worktree por issue

## Gatilho

Issue aberta e pronta para implementação.

## Entrada

`#issue`, slug, branch de integração do projeto (geralmente `dev`).

## Pré-condições

Issue existente (skill `abrir-e-fechar-issue`). Branch de integração identificado no AGENTS.md do repo.

## Passos

1. Derivar branch da branch de integração.
2. Criar worktree em `./wt/<#issue>-<slug>`.
3. Resetar identidade **local do worktree** para Brito (`Britodfbr <brito@incolume.com.br>`). Não tocar config global nem clone principal.
4. Confirmar AC e nome da branch.

## Saída

Caminho do worktree + nome da branch + identidade local configurada.

## Falhas

- Worktree já existe: reutilizar ou bloquear.
- Branch de integração ambíguo: perguntar.

## Não faz

- Não commita.
- Não altera config global do git.