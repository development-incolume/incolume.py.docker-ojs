---
name: versionamento-uv
description: Gerencia versão semver via uv version. Use no início de ciclo (bump minor+alpha) e ao concluir cada tarefa (bump alpha). Nunca edite versão à mão.
license: proprietary
metadata:
  source: AGENTS.md#versionamento-e-changelog
---

# Versionamento com uv

## Gatilho

Início de ciclo (primeira tarefa após versão estável) e fim de cada tarefa.

## Entrada

Estado do ciclo, versão atual no manifesto.

## Pré-condições

Merge da tarefa feito, para o commit de versão.

## Passos

1. Primeira tarefa do ciclo: `uv version --bump minor --bump alpha` → `X.Y.0a1`.
2. Tarefas seguintes: `uv version --bump alpha` (`a1`→`a2`→`a3`…).
3. Commit de versão na branch de integração, **depois** do merge, com mensagem gerada: `build: <pacote> <versão>`.
4. Uma tarefa = um bump. Nunca duas implementações com a mesma versão.
5. Nunca editar versão à mão.

## Saída

Versão nova no manifesto + commit `build:` na integração.

## Falhas

- Bump manual detectado: bloquear e refazer via `uv version`.
- Duas tarefas com mesma versão: bloquear.

## Não faz

- Não escreve CHANGELOG.
- Não altera manifesto à mão.