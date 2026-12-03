---
name: gerar-changelog
description: Gera CHANGELOG.md via incolume.py.changelog a partir das anotações de tag. Use ao taguear versão, nunca escrevendo changelog à mão.
license: proprietary
metadata:
  source: AGENTS.md#versionamento-e-changelog
---

# Gerar changelog

## Gatilho

Ao taguear versão.

## Entrada

Tags com anotações (`git tag -n`).

## Pré-condições

Tags anotadas existentes.

## Passos

1. Executar `incolume.py.changelog` (ferramenta designada).
2. Gerar `CHANGELOG.md` a partir das anotações das tags.
3. Nunca escrever à mão.

## Saída

`CHANGELOG.md` gerado + commit correspondente.

## Falhas

- Tag sem anotação: bloquear e anotar.
- Edição manual detectada: bloquear.

## Não faz

- Não inventa entrada.
- Não edita à mão.