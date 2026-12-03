---
name: qa-canonica
description: Roda a QA canônica do projeto com ruff, mypy, ty e pytest. Use antes de commitar, para garantir que linter e suíte estão verdes.
license: proprietary
metadata:
  source: AGENTS.md#qualidade-e-tdd
---

# QA canônica

## Gatilho

Antes de commitar.

## Entrada

Diretório `d='tests/ incolume/'` (ou o definido no repo).

## Pré-condições

Código e testes escritos.

## Passos

1. `ruff check --fix $d`
2. `ruff format $d`
3. `mypy $d`
4. `ty check $d`
5. `pytest -vvv $d`

## Saída

**Tudo verde** + log resumido por ferramenta.

## Falhas

Qualquer vermelho: **não é "feito"**. Corrigir e repetir.

## Não faz

- Não commita com vermelho.
- Não altera config de linter para passar.