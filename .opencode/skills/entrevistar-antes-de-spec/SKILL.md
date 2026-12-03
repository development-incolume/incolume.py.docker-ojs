---
name: entrevistar-antes-de-spec
description: Entrevista o usuário antes de alterar SPEC, ADR ou PRD. Use ao validar artefatos de análise. Uma pergunta por vez, múltipla escolha, confirmação consolidada antes de qualquer alteração.
license: proprietary
metadata:
  source: AGENTS.md#idioma-e-forma-de-trabalhar
---

# Entrevistar antes de spec

## Gatilho

Validar ou alterar SPEC, ADR ou PRD.

## Entrada

Arquivo indicado **pelo usuário**. Nunca assumido pelo agente.

## Pré-condições

Usuário informou qual arquivo validar.

## Passos

1. **Não** alterar arquivo, gerar código ou atualizar SPEC antes de terminar todas as perguntas e receber confirmação.
2. Fazer **uma pergunta por vez**. Esperar resposta.
3. Usar múltipla escolha (a/b/c/d ou 1/2/3/4) sempre que possível.
4. Se o usuário não souber, sugerir a melhor opção com base no contexto. Sem inventar regra de negócio.
5. Procurar gaps, superficialidade e ambiguidade. Não validar como "completa" sem conversar.
6. Ao terminar, **confirmar tudo de uma vez** antes de alterar ADR/PRD/SPEC.
7. Aplicar padrões técnicos (status codes, error handling, validação de input) sem perguntar.

## Saída

Confirmação consolidada do usuário + registro das decisões. Só depois a alteração.

## Falhas

- Arquivo não indicado pelo usuário: bloquear.
- Pergunta pulada: bloquear.
- Alteração antes da confirmação: reverter.

## Não faz

- Não assume qual SPEC analisar.
- Não valida como "completa" sozinho.
- Não decide regra de negócio.