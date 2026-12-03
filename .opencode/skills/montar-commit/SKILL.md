---
name: montar-commit
description: Monta commit no padrão Conventional Commits com autor, coautores e rodapé Closes. Use ao commitar, após QA verde e issue aberta.
license: proprietary
metadata:
  source: AGENTS.md#commits
---

# Montar commit

## Gatilho

Ao commitar.

## Entrada

Tipo, escopo, descrição, AC, issue, agente executor.

## Pré-condições

QA verde (skill `qa-canonica`). Issue existente (skill `abrir-e-fechar-issue`).

## Passos

1. Formato:

   ```
   <tipo>(<escopo>): <descrição>
   
   <AC>
   
   Ref #<issue>
   Closes #<issue>

   Co-authored-by: <nome do agente> <dev@incolume.com.br>
   Co-authored-by: OpenBot <335604065+openbotgit[bot]@users.noreply.github.com>
   ```

2. Descrição minúscula, imperativa, sem ponto final.
3. Tipo em `feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert`.
4. Quebra de compatibilidade: `!` e/ou `BREAKING CHANGE:`.
5. resetado no worktree.
6. Coautor = agente executor e respectivo email na ausência: `<dev@incolume.com.br>`.
7. Se agente OpenBot: adicionar `Co-authored-by: OpenBot <335604065+openbotgit[bot]@users.noreply.github.com>`.
8. Todos os `Co-authored-by` ficam no **rodapé** do commit: após uma linha em branco, no final da mensagem, um por linha. Nunca colados ao corpo.
9. Um critério de aceite por commit atômico. Não misturar assuntos.

## Saída

Commit criado com autor, coautores e rodapé corretos.

## Falhas

- Rodapé ausente: issue fica aberta.
- Assunto misturado: dividir.
- Identidade global tocada: bloquear.

## Não faz

- Não faz amend de commit já publicado sem aprovação.
- Não altera config global.