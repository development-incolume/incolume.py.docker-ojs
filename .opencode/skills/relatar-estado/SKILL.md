---
name: relatar-estado
description: Relata estado real da tarefa com evidência. Use ao concluir ou pausar, declarando feito, rascunho, aguardando ou bloqueado com prova que sustenta.
license: proprietary
metadata:
  source: AGENTS.md#idioma-e-forma-de-trabalhar
---

# Relatar estado

## Gatilho

Ao concluir ou pausar tarefa.

## Entrada

O que mudou, onde está, identificadores (issue, commit, versão), evidência de teste.

## Passos

1. Declarar estado real: **feito**, **rascunho**, **aguardando** ou **bloqueado**.
2. Anexar evidência que sustenta o estado (log de teste, id de commit, versão).
3. Dizer o que **não** foi verificado.
4. Dizer qual arquivo temporário foi criado.

## Saída

Relatório curto com estado + evidência + pendências.

## Falhas

- Estado sem evidência: tratar como rascunho.
- "Feito" sem QA verde: inválido.

## Não faz

- Não inventa número, prazo, fonte, nome ou comando.
- Dado ausente é pendência explícita.