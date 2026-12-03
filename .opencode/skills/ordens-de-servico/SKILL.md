---
name: ordens-de-servico
description: Abre ordem de servico no nome de Development Incolume. Use ao registrar nova OS em projetos MINIONS.
license: proprietary
metadata:
  source: AGENTS.md#ordens-de-servico
---

# Ordens de servico (OS)

## Gatilho

Ao abrir nova OS nos projetos MINIONS.

## Entrada

Projeto, descricao da demanda.

## Pre-condicoes

Issue aberta (skill `abrir-e-fechar-issue`).

## Passos

1. Abrir OS no nome de **Development Incolume <dev@incolume.com.br>**, em todos os projetos.
2. Revisao de texto por **Ingedore** sempre que possivel.

## Saida

OS registrada no nome correto.

## Falhas

- OS aberta em nome errado: corrigir antes de prosseguir.

## Nao faz

- Nao abre OS em nome de outro agente ou pessoa.
