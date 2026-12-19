# Plan-sprint — reestruturação estrutura do projeto (issue #4)

**Data:** 2026-12-19  
**Versão:** 0.1.0  
**Status:** planejado  
**Autor:** Ricardo **Brito** do Nascimento (Britodfbr)  
**Coautor:** Gru COO (OpenCode, nemotron-3.5-super-vl-free) <dev@incolume.com.br>  
**Issue pai:** #4  
**Sub-issue:** #70

## Objetivo

Unificar o que for comum aos builds de imagens, configurações de nginx, apache, scripts e artefatos; renomear `versions/` para `stacks/`; manter Dockerfiles unificados com alterações carregadas por variáveis; evitar duplicação.

## Estrutura-alvo

```text
.
├── AGENTS.md
├── pyproject.toml
├── uv.lock
├── version.txt
├── .env.example                  # modelo (senhas mascaradas); .env não versionado
├── compose.yml                   # base unificada na raiz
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

## Plano de sprint

Tarefas atômicas, delimitadas a um único arquivo/conjunto pequeno. Blocos independentes podem ser executados em paralelo.

### Bloco A — infraestrutura comum (paralelo, sem dependências entre si)

| Tarefa | Descrição | Dependências |
|--------|-----------|--------------|
| T-01 | Criar `docker/ojs/Dockerfile` unificado com `ARG` (OJS_VERSION, PHP_VERSION, dependências opcionais). Sem senhas hardcoded. | — |
| T-02 | Migrar `incolume_docker_ojs/nginx` → `docker/nginx` (conteúdo existente, sem alterar lógica). | — |
| T-03 | Criar `docker/apache/` com configurações comuns (vazio ou placeholders se não houver conteúdo atual). | — |
| T-04 | Criar `docker/scripts/` com scripts comuns de build/entrypoint (vazio ou placeholders). | — |
| T-05 | Criar `.env.example` a partir de `dotenv`, mascarando/removendo senhas reais. | — |
| T-06 | Renomear `versions/` → `stacks/` (mover todo o conteúdo). | — |

### Bloco B — compose por stack (depende de T-01 e T-06)

| Tarefa | Descrição | Dependências |
|--------|-----------|--------------|
| T-07 | Criar `docker/compose/<stack>.yml` para **todas** as stacks atuais: `ojs-lab`, `rjp-ojs`, `ojs-3-2-1-4`, `rjp-0-1-0` … `rjp-0-9-0`. Cada um referencia o Dockerfile base e passa `build.args`/`environment` próprios. | T-01, T-06 |
| T-08 | Atualizar `compose.yml` na raiz como base unificada (redes, volumes comuns, serviços base sem imagem fixa). | T-01, T-06 |

### Bloco C — governança e validação (depende do Bloco B)

| Tarefa | Descrição | Dependências |
|--------|-----------|--------------|
| T-09 | Atualizar `AGENTS.md`, `README.md`, `pyproject.toml` removendo referências a `versions/` e `dotenv`, apontando para `stacks/` e `.env.example`. | T-07, T-08 |
| T-10 | Validar `docker compose -f compose.yml -f docker/compose/<stack>.yml config` para **todas** as stacks atuais. | T-07, T-08 |
| T-11 | Rodar `uv run ruff check .` na raiz (verde). | T-09 |

## Critério de aceitação

- [ ] Artefato criado em `docs/analysis_artifacts/plan-sprint-0001.md`.
- [ ] Todas as 11 tarefas listadas com descrição atômica e dependências.
- [ ] Referência clara à issue #4 como pai.
- [ ] Estrutura-alvo aplicada e validada (conforme critério de cada sub-issue derivada).

## Fluxo de execução por sub-issue

Cada tarefa T-01 a T-11 será executada como sub-issue própria, com:

1. Branch: `<tipo>/<issue>-<slug>` a partir de `develop`.
2. Worktree: `./wt/<issue>-<slug>`.
3. Implementação atômica.
4. QA: `uv run ruff check .` e, quando aplicável, `docker compose config`.
5. Commit: Conventional Commits com rodapé `Closes #<sub-issue>`.
6. Merge `--no-ff` em `develop` (executado pelo integrador designado, não por quem implementa).

---

**Notas:** Nenhuma alteração de código foi aplicada nesta sub-issue (#70); este artefato registra apenas o plano. A execução ocorre nas sub-issues derivadas (T-01 a T-11).
