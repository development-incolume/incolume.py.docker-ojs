---
name: tdd-ciclo
description: Aplica ciclo vermelho-verde-refatorar antes de implementar. Use antes de escrever qualquer linha de código, para garantir teste que falha pelo motivo correto.
license: proprietary
metadata:
  source: AGENTS.md#qualidade-e-tdd
---

# Ciclo TDD

## Gatilho

Antes de escrever qualquer linha de implementação.

## Entrada

Critério de aceite.

## Pré-condições

AC definido (skill `abrir-e-fechar-issue`).

## Passos

1. **Vermelho**: escrever teste que falha pelo motivo correto.
2. **Verde**: mínimo de implementação para passar.
3. **Refatorar**: manter suíte verde.
4. Nunca alterar teste para a implementação passar. Correção de teste é commit separado com justificativa.
5. Remover ou enfraquecer asserção exige aprovação explícita.

## Saída

Suíte verde + evidência do ciclo: teste que falhou antes, passou depois.

## Falhas

- Teste não falha pelo motivo correto: reescrever.
- Asserção enfraquecida sem aprovação: bloquear.

## Não faz

- Não pula o vermelho.
- Não inventa AC.