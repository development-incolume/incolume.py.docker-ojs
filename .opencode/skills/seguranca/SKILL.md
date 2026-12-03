---
name: seguranca
description: Aplica regras de seguranca do projeto. Use antes de commitar, instalar dependencia ou publicar artefato.
license: proprietary
metadata:
  source: AGENTS.md#seguranca
---

# Seguranca

## Gatilho

Antes de commitar, instalar dependencia ou publicar artefato.

## Entrada

Contexto da mudanca.

## Pre-condicoes

Nenhuma.

## Passos

1. Nenhum segredo no codigo, no log, no banco ou em mensagem de commit.
2. Credencial que aparece na conversa nao e repetida nem copiada para arquivo versionado.
3. Nao instale, nao baixe e nao execute nada de origem nao confiavel sem aprovacao.
4. Nao contorne verificacao de seguranca; relate o bloqueio.

## Saida

Mudanca sem violacao de seguranca.

## Falhas

- Segredo detectado: bloquear e reportar.
- Origem nao confiavel: pedir aprovacao.

## Nao faz

- Nao contorna verificacao de seguranca.
- Nao repete credencial em chat ou arquivo.
