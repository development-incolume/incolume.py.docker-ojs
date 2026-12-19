# Architecture Decision Records (ADR)

**Status:** Aceito  
**Versão:** 1.0.0  
**Data:** 2026-12-19  
**Autor:** Ricardo **Brito** do Nascimento (Britodfbr)  
**Coautor:** Gru COO (OpenCode, nemotron-3.5-super-vl-free) <dev@incolume.com.br>  
**Issue:** #4 (centralizadora/discursiva)  
**Sub-issue:** #70 (plan-sprint)

## Contexto

O repositório `incolume.py.docker-ojs` mantém múltiplas versões de imagens de container OJS em `versions/` (subprojetos Docker/OJS), além de arquivos de compose dispersos na raiz (`compose.yml`, `docker-compose.yml`, `docker-stack.yml`) e configurações de nginx em `incolume_docker_ojs/nginx`. Há duplicação de builds de imagens, configurações de nginx/apache, scripts e artefatos, sem uma fonte única de verdade para o comum.

## Decisão

Unificar o que for comum aos builds de imagens, configurações de nginx, apache, scripts e artefatos; renomear `versions/` para `stacks/`; manter Dockerfiles unificados com alterações carregadas por variáveis; evitar duplicação.

Estrutura-alvo:

```
.
├── compose.yml                   # base unificada na raiz
├── .env.example                  # modelo (senhas mascaradas); .env não versionado
├── docker/                       # comum — fonte única de verdade
│   ├── compose/                  # overrides por stack: <stack>.yml
│   ├── ojs/Dockerfile            # base unificado (ARG: OJS_VERSION, PHP_VERSION, …)
│   ├── nginx/                    # migrado de incolume_docker_ojs/nginx
│   ├── apache/
│   └── scripts/                  # scripts comuns de build/entrypoint
├── src/                          # código Python (mantido)
│   └── ojs/
├── stacks/                       # ex-versions/ — uma pasta por stack/variante
│   ├── ojs-lab/
│   ├── rjp-ojs/
│   ├── ojs-3-2-1-4/
│   └── <legados…>
├── docs/
│   └── analysis_artifacts/
└── wt/                           # worktrees locais de tarefa
```

Fluxo de build por stack:

```bash
docker compose -f compose.yml -f docker/compose/<stack>.yml up --build
```

## Consequências

Positivas:
- Fonte única de verdade para Dockerfiles, nginx, apache e scripts comuns.
- Eliminação de duplicação entre versões/stacks.
- Variações por stack via `build.args` e `.env`, sem Dockerfiles duplicados.
- Separação clara entre código Python (`src/`) e infraestrutura de container (`docker/`, `stacks/`).

Negativas / trade-offs:
- Requer migração de caminhos em `AGENTS.md`, `README.md`, `pyproject.toml` e arquivos de compose.
- Requer reescrita de referências a `versions/` e `dotenv` em documentação e scripts.
- Senhas atuais em `dotenv` versionado devem ser mascaradas e movidas para `.env.example` (não versionado).

## Critério de aceitação

- [ ] Árvore aplicada conforme estrutura-alvo.
- [ ] `docker compose -f compose.yml -f docker/compose/<stack>.yml config` válido para todas as stacks atuais.
- [ ] `uv run ruff check .` verde na raiz.
- [ ] Nenhuma referência quebrada a `versions/` ou `dotenv` em `AGENTS.md`, `README.md`, `pyproject.toml` e compose.
- [ ] Nenhum segredo versionado.

## Rastreabilidade

- Issue centralizadora: #4
- Plan-sprint: `docs/analysis_artifacts/plan-sprint-0001.md` (sub-issue #70)
