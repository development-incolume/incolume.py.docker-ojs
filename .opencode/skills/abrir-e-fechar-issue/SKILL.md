---
name: abrir-e-fechar-issue
description: Abre issue antes do trabalho e fecha via rodapé de commit. Use no início de qualquer tarefa e ao concluir com commit. Garante rastreabilidade issue-branch-commit.
license: proprietary
metadata:
  source: AGENTS.md#issue-e-rastreabilidade
---

# Abrir e fechar issue

## Gatilho

Início de qualquer tarefa; fim de tarefa que conclui issue.

## Passos

1. Verificar se já existe issue para a tarefa. Se não, abrir uma issue = uma tarefa.
2. Registrar critério de aceite (AC) na issue.
3. No commit que conclui, incluir rodapé `Closes #<id>`. Obrigatório mesmo em `docs:`, `chore:`, `refactor:`.
4. Sub-issue usa `Refs: #<id>`. Um commit fecha no máximo uma issue.
5. Nunca fechar issue à mão.

## Saída

Id da issue aberta. Confirmação de que o commit carrega `Closes #<id>`.

## Falhas

- Tarefa sem issue: bloqueado até abrir.
- Commit sem rodapé: issue fica aberta. Corrigir em commit seguinte, não em amend silencioso.

## Não faz

- Não agrupa tarefas numa issue só.
- Não fecha issue sem commit com rodapé.