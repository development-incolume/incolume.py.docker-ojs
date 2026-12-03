---
name: fluxo-pr-vs-merge-local
description: Decide entre PR e merge local conforme o destino. Use ao entregar branch, para garantir PR só para main/master e merge local para branch de integração.
license: proprietary
metadata:
  source: AGENTS.md#git-e-entrega
---

# PR vs merge local

## Gatilho

Decisão de como entregar uma branch.

## Entrada

Branch de destino.

## Passos

1. Destino `main`/`master`: abrir **PR** com testes verdes e revisão aprovada.
2. Destino = branch de integração: fazer **merge local**, testes verdes, QA aplicado. Nunca abrir PR para branch de integração.
3. Verificar que quem implementou não mergeia o próprio trabalho. O merge é do COO/CTO (integrador), que não implementa.

## Saída

Decisão registrada: PR aberto ou merge local executado. Executor correto identificado.

## Falhas

- PR aberto para branch de integração: bloquear e reverter para merge local.
- Auto-merge: bloquear.

## Não faz

- Não decide escopo.
- Não substitui revisão.