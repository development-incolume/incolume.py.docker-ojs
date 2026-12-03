---
name: aprovar-dependencia
description: Pede aprovação explícita por biblioteca antes de instalar. Use antes de uv add, pip install ou equivalente. Sem aprovação, registre issue futura em vez de instalar.
license: proprietary
metadata:
  source: AGENTS.md#dependencias
---

# Aprovar dependência

## Gatilho

Antes de `uv add`, `pip install` ou equivalente.

## Entrada

Nome da biblioteca, motivo, issue.

## Pré-condições

Issue aberta.

## Passos

1. Pedir aprovação explícita **por biblioteca**.
2. Registrar aprovação na issue, PR ou conversa.
3. Só então instalar.
4. Sem aprovação: registrar como issue futura. **Não instalar.**

## Saída

Aprovação registrada + instalação feita. Ou issue futura aberta.

## Falhas

- Instalação sem aprovação: bloquear e remover.
- Aprovação genérica ("pode instalar o que precisar"): tratar como não aprovada.

## Não faz

- Não instala "para destravar".
- Não aprova em lote.